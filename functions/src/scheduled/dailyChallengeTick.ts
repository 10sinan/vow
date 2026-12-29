import { FieldValue, Firestore, getFirestore, QueryDocumentSnapshot, Timestamp } from "firebase-admin/firestore";
import { logger } from "firebase-functions/v2";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { REGION } from "../config";
import { inTransaction, loadChallenge } from "../data/challengeStore";
import { memberIdsOf, playersOf, startBlocker } from "../domain/membership";
import { userPath } from "../paths";
import { closeDays } from "./closeDays";
import { completeChallenges } from "./completeChallenges";
import { endSuspensions } from "./endSuspensions";
import { expireCheckIns, ExpiryResult } from "./expireCheckIns";
import { finalizeRejections } from "./finalizeRejections";

const PAGE_SIZE = 100;

export interface TickResult {
  started: string[];
  cancelled: string[];
}

/** BR-17 for one challenge. Checks the status again, so running twice is safe. */
export async function startOrCancel(db: Firestore, id: string, now: number): Promise<"started" | "cancelled" | null> {
  return inTransaction(db, async (tx) => {
    const challenge = await loadChallenge(tx, db, id);
    // It may have been cancelled or moved to a later date in the meantime.
    if (challenge?.status !== "pending" || challenge.startMs > now) return null;
    const m = challenge.membership;
    const uids = [...new Set([m.moderatorId, ...memberIdsOf(m)])];
    const users = new Map((await tx.getAll(...uids.map((uid) => db.doc(userPath(uid))))).map((d) => [d.id, d]));
    const blocker = startBlocker(m, (uid) => users.get(uid)?.get("status") === "active");

    const updatedAt = FieldValue.serverTimestamp();
    if (blocker) {
      tx.update(challenge.data.ref, { status: "cancelled", cancelReason: blocker, updatedAt });
      return "cancelled";
    }
    tx.update(challenge.data.ref, { status: "active", startedAt: Timestamp.fromMillis(now), updatedAt });
    for (const uid of playersOf(m)) {
      const user = users.get(uid);
      if (user?.exists) tx.update(user.ref, { "stats.challengesJoined": FieldValue.increment(1), updatedAt });
    }
    return "started";
  });
}

/**
 * Starts or cancels every published challenge whose first day has begun. A
 * challenge that fails stays pending and is tried again next time; the others
 * go on, and the error is reported at the end.
 */
export async function runDailyChallengeTick(db: Firestore, now: number, pageSize = PAGE_SIZE): Promise<TickResult> {
  const result: TickResult = { started: [], cancelled: [] };
  const errors: unknown[] = [];
  const due = db
    .collection("challenges")
    .where("status", "==", "pending")
    .where("startDate", "<=", Timestamp.fromMillis(now))
    .orderBy("startDate")
    .limit(pageSize);
  // Continues after the last one seen: failed ones would come back forever.
  let last: QueryDocumentSnapshot | undefined;
  for (;;) {
    const page = await (last ? due.startAfter(last) : due).get();
    for (const doc of page.docs) {
      try {
        const outcome = await startOrCancel(db, doc.id, now);
        if (outcome) result[outcome].push(doc.id);
      } catch (error) {
        logger.error("challenge could not be started", { challengeId: doc.id, error });
        errors.push(error);
      }
    }
    if (page.size < pageSize) break;
    last = page.docs[page.size - 1];
  }
  if (errors.length > 0) {
    throw new AggregateError(errors, `${errors.length} challenge(s) failed: ${errors.map(String).join("; ")}`);
  }
  return result;
}

export type TickSummary = TickResult &
  ExpiryResult & { finalized: string[]; missed: string[]; completed: string[]; reinstated?: string[] };

/**
 * One after the other: each step needs what the one before settled. A failed
 * step does not stop the next one; the errors are reported at the end.
 */
export async function runTick(db: Firestore, now: number): Promise<TickSummary> {
  const steps: (() => Promise<Partial<TickSummary>>)[] = [
    // First: a challenge that starts now needs the accounts open.
    () => endSuspensions(db, now),
    () => runDailyChallengeTick(db, now),
    () => expireCheckIns(db, now),
    () => finalizeRejections(db, now),
    () => closeDays(db, now),
    () => completeChallenges(db, now),
  ];
  const result = {} as TickSummary;
  const errors: unknown[] = [];
  for (const step of steps) {
    try {
      Object.assign(result, await step());
    } catch (error) {
      errors.push(error);
    }
  }
  if (errors.length > 0) throw new AggregateError(errors, errors.map(String).join("; "));
  return result;
}

/** Every 15 minutes: some zones are half or a quarter of an hour off (D3). */
export const dailyChallengeTick = onSchedule({ schedule: "*/15 * * * *", region: REGION, timeoutSeconds: 540 }, async () => {
  const result = await runTick(getFirestore(), Date.now());
  logger.info("dailyChallengeTick", Object.fromEntries(Object.entries(result).map(([key, ids]) => [key, ids.length])));
});
