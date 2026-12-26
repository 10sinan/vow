import { Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { ANONYMOUS, isBlockedBetween, requireAuth, requireCaller, snapshotOf, UserSnapshot } from "../data/accounts";
import { Challenge, inTransaction, isOpen, loadChallenge, requireAnswerable, saveMembership } from "../data/challengeStore";
import { ChallengeError } from "../domain/challengeError";
import { normalizeInviteCode } from "../domain/inviteCode";
import { awaitsModerator, isMember, joinByCode, Role } from "../domain/membership";
import { inviteCodePath, userPath } from "../paths";
import { challengeCallable, challengeHandler, idFrom, inputOf, termsVersionFrom } from "./challengeCallable";

/** A code that does not exist, was given back or is malformed: always the same error. */
async function challengeByCode(tx: Transaction, db: Firestore, input: unknown): Promise<Challenge> {
  const code = normalizeInviteCode(input);
  const entry = code && (await tx.get(db.doc(inviteCodePath(code))));
  const challenge = entry && entry.exists ? await loadChallenge(tx, db, entry.get("challengeId")) : null;
  if (!challenge || challenge.inviteCode !== code) throw new ChallengeError("invalid-code");
  return challenge;
}

/** BR-13, BR-14. A block looks like a wrong code; so does a challenge that closed. */
async function requireJoinable(tx: Transaction, db: Firestore, c: Challenge, uid: string, now: number) {
  if (!isOpen(c, now) || (await isBlockedBetween(tx, db, uid, c.membership.ownerId))) {
    throw new ChallengeError("invalid-code");
  }
}

export const joinByCodeHandler = challengeHandler(async (db, auth, data, now) => {
  const uid = requireAuth(auth);
  const termsVersion = termsVersionFrom(data);

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await challengeByCode(tx, db, inputOf(data).code);
    const details = { challengeId: challenge.id };
    // Comes first: the answer to a successful call may have been lost.
    if (isMember(challenge.membership, uid)) throw new ChallengeError("already-member", details);
    await requireJoinable(tx, db, challenge, uid, now);
    if (awaitsModerator(challenge.membership, uid)) throw new ChallengeError("use-moderator-invite", details);
    await saveMembership(tx, db, challenge, joinByCode(challenge.membership, uid, termsVersion));
    return details;
  });
});

export interface ChallengePreview {
  challengeId: string;
  [field: string]: unknown;
  owner: UserSnapshot;
  moderator: UserSnapshot;
  isMember: boolean;
  /** The caller's open invite. */
  inviteRole: Role | null;
}

/** US-05: what somebody may see before joining. No member IDs, no code. */
export const previewHandler = challengeHandler(async (db, auth, data, now): Promise<ChallengePreview> => {
  const uid = requireAuth(auth);
  const input = inputOf(data);
  const byCode = input.code !== undefined;
  const challengeId = byCode ? "" : idFrom(data, "challengeId");

  return db.runTransaction(
    async (tx) => {
      await requireCaller(tx, db, uid);
      const challenge = byCode ? await challengeByCode(tx, db, input.code) : await loadChallenge(tx, db, challengeId);
      if (!challenge) throw new ChallengeError("invite-not-found");
      const m = challenge.membership;
      const member = isMember(m, uid);
      const invite = m.invites.get(uid);
      const inviteRole = invite?.status === "pending" ? invite.role : null;
      if (byCode && !member) {
        await requireJoinable(tx, db, challenge, uid, now);
        // Asked to moderate after all: the app goes on to that invite.
        if (m.participants.get(uid)?.status === "removed" && !awaitsModerator(m, uid)) {
          throw new ChallengeError("removed-from-challenge");
        }
      }
      if (!byCode && !member) {
        if (!invite) throw new ChallengeError("invite-not-found");
        requireAnswerable(challenge, uid, now);
        if (!inviteRole || (await isBlockedBetween(tx, db, uid, m.ownerId))) {
          throw new ChallengeError("invite-not-found");
        }
      }

      const [owner, moderator] = await tx.getAll(db.doc(userPath(m.ownerId)), db.doc(userPath(m.moderatorId)));
      const field = (name: string) => challenge.data.get(name) ?? null;
      // Timestamps do not survive the callable protocol.
      const ms = (name: string) => (challenge.data.get(name) as Timestamp).toMillis();
      return {
        challengeId: challenge.id,
        title: field("title"),
        description: field("description"),
        categorySnapshot: field("categorySnapshot"),
        rules: field("rules"),
        startMs: ms("startDate"),
        endMs: ms("endDate"),
        timezone: field("timezone"),
        frequency: field("frequency"),
        checkInWindow: field("checkInWindow"),
        proofRequirements: field("proofRequirements"),
        penaltyRule: field("penaltyRule"),
        maxParticipants: m.maxParticipants,
        participantCount: field("participantCount"),
        allowModeratorAsPlayer: m.allowModeratorAsPlayer,
        moderatorAccepted: m.moderatorAccepted,
        termsVersion: m.termsVersion,
        owner: owner.exists ? snapshotOf(owner) : ANONYMOUS,
        moderator: moderator.exists ? snapshotOf(moderator) : ANONYMOUS,
        isMember: member,
        inviteRole,
      };
    },
    { readOnly: true },
  );
});

export const joinChallengeByCode = challengeCallable(joinByCodeHandler);
export const previewChallenge = challengeCallable(previewHandler);
