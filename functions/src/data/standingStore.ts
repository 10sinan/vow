/**
 * The one place that writes scores, streaks and penalties
 * (modules/leaderboard-penalties §8.4). `loadPlayer` reads everything a player
 * has in a challenge, `settle` computes it all anew and writes what differs.
 * Neither touches another player, and the challenge is only read, so players
 * do not wait for each other.
 */
import { DocumentReference, DocumentSnapshot, Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { dayKeyOf } from "../domain/calendar";
import { CheckIn } from "../domain/checkIn";
import { ClosingChallenge, firstCountedDay } from "../domain/closing";
import { addApprovedDay, currentOf, EMPTY_STREAK, GlobalStreak } from "../domain/globalStreak";
import { isApproved, isFinalRejection, ScoringRules, standingOf } from "../domain/scoring";
import {
  challengePath,
  checkInIdOf,
  checkInPath,
  globalStreakPath,
  participantPath,
  penaltyPath,
  userPath,
} from "../paths";
import { checkInOf, newRevision } from "./checkInStore";

const millis = (value: unknown, fallback = Number.NaN): number =>
  value instanceof Timestamp ? value.toMillis() : fallback;

/** The times and days of `challenges/{id}`, as gap closing and scoring need them. */
export function closingChallengeOf(doc: DocumentSnapshot): ClosingChallenge {
  const startMs = millis(doc.get("startDate"));
  return {
    startMs,
    endMs: millis(doc.get("endDate")),
    startedAtMs: millis(doc.get("startedAt"), startMs),
    timezone: doc.get("timezone"),
    frequency: doc.get("frequency"),
    checkInWindow: doc.get("checkInWindow"),
  };
}

export type StoredCheckIn = CheckIn & { pointsAwarded: number | null };

interface PenaltyRule {
  type: "points" | "social" | "both";
  points: number;
  socialText?: string;
}

export interface PlayerState {
  challengeId: string;
  uid: string;
  challengeStatus: string;
  schedule: ClosingChallenge;
  rules: ScoringRules;
  penaltyRule: PenaltyRule;
  /** `null` if the person never took part. */
  record: DocumentReference | null;
  /** May still miss days and get penalties (BR-10, BR-11). */
  isActivePlayer: boolean;
  closedThrough: string | null;
  checkIns: ReadonlyMap<string, StoredCheckIn>;
  /** By ID, which is that of the check-in. */
  penalties: ReadonlyMap<string, { points: number; isWaived: boolean }>;
  streak: (GlobalStreak & { createdAt: unknown }) | null;
  hasAccount: boolean;
}

/** Reads only. To be called before the first write of the transaction. */
export async function loadPlayer(
  tx: Transaction,
  db: Firestore,
  challengeId: string,
  uid: string,
): Promise<PlayerState> {
  const [challenge, record, user, streak] = await tx.getAll(
    db.doc(challengePath(challengeId)),
    db.doc(participantPath(challengeId, uid)),
    db.doc(userPath(uid)),
    db.doc(globalStreakPath(uid)),
  );
  const [checkIns, penalties] = await Promise.all([
    tx.get(
      db
        .collection("dailyCheckIns")
        .where("challengeId", "==", challengeId)
        .where("userId", "==", uid)
        .orderBy("dayKey"),
    ),
    tx.get(db.collection("penalties").where("challengeId", "==", challengeId).where("userId", "==", uid)),
  ]);
  const schedule = closingChallengeOf(challenge);
  return {
    challengeId,
    uid,
    challengeStatus: challenge.get("status"),
    schedule,
    rules: {
      firstDay: dayKeyOf(schedule.startMs, schedule.timezone),
      firstCountedDay: firstCountedDay(schedule),
      frequency: schedule.frequency,
      scoring: challenge.get("scoring"),
    },
    penaltyRule: challenge.get("penaltyRule"),
    record: record.exists ? record.ref : null,
    isActivePlayer: record.get("status") === "active" && record.get("role") === "player",
    closedThrough: record.get("closedThrough") ?? null,
    checkIns: new Map(
      checkIns.docs.map((d) => [d.id, { ...checkInOf(d), pointsAwarded: d.get("pointsAwarded") ?? null }]),
    ),
    penalties: new Map(
      penalties.docs.map((d) => [d.id, { points: d.get("points"), isWaived: d.get("status") === "waived" }]),
    ),
    streak: streak.exists
      ? { runs: streak.get("runs") ?? [], longest: streak.get("longest") ?? 0, createdAt: streak.get("createdAt") }
      : null,
    hasAccount: user.exists,
  };
}

/** Every field `submitCheckIn` writes, so that nothing has to expect fewer (§5). */
function missedCheckIn(challengeId: string, userId: string, dayKey: string) {
  return {
    challengeId,
    userId,
    dayKey,
    note: null,
    mediaIds: [],
    status: "missed" as const,
    submittedAt: null,
    statusDeadline: null,
    revision: newRevision(),
    lastReviewId: null,
    extraProofUsed: false,
    appealUsed: false,
    appealReason: null,
  };
}
type MissedCheckIn = ReturnType<typeof missedCheckIn>;

export interface Change {
  /** Check-ins as they are after this transaction; the caller writes their status. */
  checkIns?: ReadonlyMap<string, CheckIn>;
  /** Days that get a `missed` check-in, which is written here. */
  missedDays?: readonly string[];
  closedThrough?: string;
  /** Left out of the score; the caller writes the penalty itself. */
  waivedPenaltyId?: string;
}

/**
 * Only while the challenge is active: a finished one keeps its score, its rank
 * and its counters (BR-17, BR-21).
 */
export function settle(tx: Transaction, db: Firestore, player: PlayerState, change: Change, now: number): void {
  const { challengeId, uid, penaltyRule } = player;
  const at = Timestamp.fromMillis(now);

  const checkIns = new Map(player.checkIns);
  for (const [id, checkIn] of change.checkIns ?? []) {
    checkIns.set(id, { ...checkIn, pointsAwarded: player.checkIns.get(id)?.pointsAwarded ?? null });
  }
  const missed = new Map<string, MissedCheckIn>();
  for (const dayKey of change.missedDays ?? []) {
    const id = checkInIdOf(challengeId, uid, dayKey);
    const fields = missedCheckIn(challengeId, uid, dayKey);
    missed.set(id, fields);
    checkIns.set(id, { ...fields, deadlineMs: null, pointsAwarded: null });
  }

  const penalties = new Map(player.penalties);
  const waived = change.waivedPenaltyId === undefined ? undefined : penalties.get(change.waivedPenaltyId);
  if (waived) penalties.set(change.waivedPenaltyId as string, { ...waived, isWaived: true });

  // BR-18: one for every missed day and final rejection, under the same ID.
  const points = penaltyRule.type === "social" ? 0 : penaltyRule.points;
  const isWorthWriting = !(penaltyRule.type === "points" && points === 0);
  if (player.isActivePlayer && isWorthWriting) {
    for (const [id, checkIn] of checkIns) {
      const reason = checkIn.status === "missed" ? "missed" : isFinalRejection(checkIn) ? "rejected" : null;
      if (!reason || penalties.has(id)) continue;
      penalties.set(id, { points, isWaived: false });
      tx.create(db.doc(penaltyPath(id)), {
        challengeId,
        userId: uid,
        checkInId: id,
        reason,
        type: penaltyRule.type,
        points,
        socialText: penaltyRule.type === "points" ? null : (penaltyRule.socialText ?? null),
        status: penaltyRule.type === "points" ? "applied" : "pending",
        proofMediaIds: [],
        resolvedBy: null,
        resolvedAt: null,
        waiveReason: null,
        createdAt: at,
        updatedAt: at,
      });
    }
  }

  const closedThrough = change.closedThrough ?? player.closedThrough;
  const { pointsByDay, ...standing } = standingOf(
    player.rules,
    [...checkIns.values()],
    [...penalties.values()],
    closedThrough,
  );

  for (const [id, checkIn] of checkIns) {
    const worth = pointsByDay.get(checkIn.dayKey) ?? 0;
    const fields = missed.get(id);
    if (fields) {
      tx.create(db.doc(checkInPath(id)), { ...fields, pointsAwarded: worth, createdAt: at, updatedAt: at });
      continue;
    }
    const isFinal = isApproved(checkIn.status) || checkIn.status === "missed" || isFinalRejection(checkIn);
    if (isFinal && checkIn.pointsAwarded !== worth) {
      tx.update(db.doc(checkInPath(id)), { pointsAwarded: worth, updatedAt: at });
    }
  }

  if (player.record) tx.update(player.record, { ...standing, closedThrough, updatedAt: at });

  // BR-24: only what is approved now; nothing is filled in afterwards.
  const approvedNow = [...(change.checkIns ?? [])].filter(
    ([id, c]) => isApproved(c.status) && !isApproved(player.checkIns.get(id)?.status ?? "pending_review"),
  );
  if (approvedNow.length > 0 && player.hasAccount) {
    const streak = approvedNow.reduce((s, [, c]) => addApprovedDay(s, c.dayKey), player.streak ?? EMPTY_STREAK);
    tx.set(db.doc(globalStreakPath(uid)), {
      userId: uid,
      scope: "global",
      current: currentOf(streak),
      longest: streak.longest,
      lastDayKey: streak.runs[streak.runs.length - 1].last,
      runs: streak.runs,
      createdAt: player.streak?.createdAt ?? at,
      updatedAt: at,
    });
  }
}
