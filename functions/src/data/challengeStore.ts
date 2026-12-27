import { DocumentSnapshot, FieldValue, Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { ChallengeError } from "../domain/challengeError";
import { ChallengeSettings, daysOf, isId, scheduleOf } from "../domain/challengeSettings";
import { awaitsModerator, Invite, memberIdsOf, Membership, Participant, playersOf } from "../domain/membership";
import { challengePath, invitePath, participantPath, userPath } from "../paths";
import { snapshotOf } from "./accounts";

export type ChallengeStatus = "draft" | "pending" | "active" | "completed" | "cancelled" | "frozen";

/** Joins on the last seat contend for one document, so allow a few more tries. */
const MAX_ATTEMPTS = 12;

export const inTransaction = <T>(db: Firestore, body: (tx: Transaction) => Promise<T>): Promise<T> =>
  db.runTransaction(body, { maxAttempts: MAX_ATTEMPTS });

/** The parts of `challenges/{id}` the callables work with. */
export interface Challenge {
  id: string;
  status: ChallengeStatus;
  startMs: number;
  /** Exclusive: the start of the day after the last one. */
  endMs: number;
  inviteCode: string | null;
  data: DocumentSnapshot;
  membership: Membership;
}

const millis = (value: unknown): number => (value instanceof Timestamp ? value.toMillis() : Number.NaN);

/** Published and before its start, even if the scheduler is late (BR-17). */
export const isOpen = (c: Challenge, now: number): boolean => c.status === "pending" && now < c.startMs;

export function requireOpen(c: Challenge, now: number): void {
  if (!isOpen(c, now)) throw new ChallengeError("challenge-not-open");
}

/** Started, and its last day is not over. */
export const isRunning = (c: Challenge, now: number): boolean => c.status === "active" && now < c.endMs;

/**
 * Invites are answered before the start. Only somebody who is asked to take
 * over from a deleted moderator answers later (checkins-review BR-17).
 */
export function requireAnswerable(c: Challenge, uid: string, now: number): void {
  if (!isOpen(c, now) && !(isRunning(c, now) && awaitsModerator(c.membership, uid))) {
    throw new ChallengeError("challenge-not-open");
  }
}

/**
 * The challenge with all its participants and invites; `null` if it does not
 * exist. Every membership change starts here and ends in `saveMembership`,
 * which always writes the challenge, so concurrent changes run one by one.
 */
export async function loadChallenge(tx: Transaction, db: Firestore, id: string): Promise<Challenge | null> {
  if (!isId(id)) return null;
  const data = await tx.get(db.doc(challengePath(id)));
  if (!data.exists) return null;
  const [participants, invites] = await Promise.all([
    tx.get(db.collection("challengeParticipants").where("challengeId", "==", id)),
    tx.get(db.collection("challengeInvites").where("challengeId", "==", id)),
  ]);
  return {
    id,
    status: data.get("status"),
    startMs: millis(data.get("startDate")),
    endMs: millis(data.get("endDate")),
    inviteCode: data.get("inviteCode") ?? null,
    data,
    membership: {
      ownerId: data.get("ownerId"),
      moderatorId: data.get("moderatorId"),
      moderatorAccepted: data.get("moderatorAccepted") === true,
      allowModeratorAsPlayer: data.get("allowModeratorAsPlayer") === true,
      maxParticipants: data.get("maxParticipants"),
      termsVersion: data.get("termsVersion") ?? 1,
      participants: new Map(
        participants.docs.map((d): [string, Participant] => [
          d.get("userId"),
          {
            role: d.get("role"),
            status: d.get("status"),
            acceptedTermsVersion: d.get("acceptedTermsVersion") ?? 0,
          },
        ]),
      ),
      invites: new Map(
        invites.docs.map((d): [string, Invite] => [
          d.get("inviteeId"),
          {
            role: d.get("role"),
            status: d.get("status"),
            sendCount: d.get("sendCount") ?? 1,
            declinedRoles: d.get("declinedRoles") ?? [],
          },
        ]),
      ),
    },
  };
}

/** For owner-only actions. A missing challenge looks like somebody else's. */
export async function loadOwned(tx: Transaction, db: Firestore, id: string, uid: string): Promise<Challenge> {
  const challenge = await loadChallenge(tx, db, id);
  if (challenge?.membership.ownerId !== uid) throw new ChallengeError("not-allowed");
  return challenge as Challenge;
}

/** Stored fields as `parseSettings` input. The days are missing if the dates are not whole days. */
export function rawSettingsOf(c: Challenge): Record<string, unknown> {
  const data = c.data.data() ?? {};
  const days = typeof data.timezone === "string" ? daysOf(c.startMs, millis(data.endDate), data.timezone) : null;
  return { ...data, ...days };
}

export interface CategorySnapshot {
  name: { tr: string; en: string };
  icon: string;
}

/** The settings as stored in `challenges/{id}` (docs/04 §3.3). */
export function settingsFields(s: ChallengeSettings, categorySnapshot: CategorySnapshot) {
  const { startMs, endMs } = scheduleOf(s);
  return {
    title: s.title,
    description: s.description,
    categoryId: s.categoryId,
    categorySnapshot,
    rules: s.rules,
    moderatorId: s.moderatorId,
    allowModeratorAsPlayer: s.allowModeratorAsPlayer,
    startDate: Timestamp.fromMillis(startMs),
    endDate: Timestamp.fromMillis(endMs),
    timezone: s.timezone,
    frequency: s.frequency,
    checkInWindow: s.checkInWindow,
    proofRequirements: s.proofRequirements,
    penaltyRule: s.penaltyRule,
    maxParticipants: s.maxParticipants,
  };
}

/** What an invitee sees in the list before opening the preview. */
const inviteSnapshot = (fields: Record<string, unknown>) => ({
  title: fields.title,
  categorySnapshot: fields.categorySnapshot ?? null,
  startDate: fields.startDate,
  endDate: fields.endDate,
  timezone: fields.timezone,
});

const COUNTERS = {
  score: 0,
  currentStreak: 0,
  longestStreak: 0,
  approvedCount: 0,
  rejectedCount: 0,
  missedCount: 0,
  penaltyCount: 0,
  perfectBonus: 0,
  rank: null,
  closedThrough: null,
};

/**
 * Writes the difference between the loaded membership and `after`, together
 * with `fields` of the challenge. Reads the profiles of new participants, so
 * the caller must not have written anything yet.
 */
export async function saveMembership(
  tx: Transaction,
  db: Firestore,
  c: Challenge,
  after: Membership,
  fields: Record<string, unknown> = {},
): Promise<void> {
  const before = c.membership;
  const now = FieldValue.serverTimestamp();
  const joining = [...after.participants]
    .filter(([uid, p]) => p.status === "active" && before.participants.get(uid)?.status !== "active")
    .map(([uid]) => uid);
  const profiles = new Map(
    joining.length === 0
      ? []
      : (await tx.getAll(...joining.map((uid) => db.doc(userPath(uid))))).map((d) => [d.id, snapshotOf(d)] as const),
  );

  for (const uid of before.participants.keys()) {
    if (!after.participants.has(uid)) tx.delete(db.doc(participantPath(c.id, uid)));
  }
  for (const [uid, p] of after.participants) {
    const ref = db.doc(participantPath(c.id, uid));
    const old = before.participants.get(uid);
    if (profiles.has(uid)) {
      // Also replaces the record of somebody who was removed earlier.
      tx.set(ref, {
        challengeId: c.id,
        userId: uid,
        ...p,
        joinedAt: now,
        ...COUNTERS,
        userSnapshot: profiles.get(uid),
        createdAt: now,
        updatedAt: now,
      });
    } else if (JSON.stringify(old) !== JSON.stringify(p)) {
      tx.update(ref, { ...p, updatedAt: now });
    }
  }

  const refresh = Object.keys(inviteSnapshot({})).some((key) => key in fields);
  const challengeSnapshot = inviteSnapshot({ ...c.data.data(), ...fields });
  for (const [uid, invite] of after.invites) {
    const ref = db.doc(invitePath(c.id, uid));
    const old = before.invites.get(uid);
    const changed = JSON.stringify(old) !== JSON.stringify(invite);
    if (!old) {
      tx.create(ref, {
        challengeId: c.id,
        inviterId: after.ownerId,
        inviteeId: uid,
        ...invite,
        challengeSnapshot,
        createdAt: now,
        updatedAt: now,
      });
    } else if (invite.status === "pending" && (changed || refresh)) {
      tx.update(ref, { ...invite, challengeSnapshot, updatedAt: now });
    } else if (changed) {
      tx.update(ref, { ...invite, updatedAt: now });
    }
  }

  tx.update(c.data.ref, {
    ...fields,
    moderatorId: after.moderatorId,
    moderatorAccepted: after.moderatorAccepted,
    allowModeratorAsPlayer: after.allowModeratorAsPlayer,
    termsVersion: after.termsVersion,
    participantCount: playersOf(after).length,
    memberIds: memberIdsOf(after),
    updatedAt: now,
  });
}
