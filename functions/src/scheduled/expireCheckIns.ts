import { Firestore, QueryDocumentSnapshot, Timestamp } from "firebase-admin/firestore";
import { logger } from "firebase-functions/v2";
import { inTransaction } from "../data/challengeStore";
import { applyDecision, checkInOf } from "../data/checkInStore";
import { loadPlayer } from "../data/standingStore";
import { CheckInStatus, EXPIRES, OPEN_STATUSES } from "../domain/checkIn";
import { checkInPath } from "../paths";

const PAGE_SIZE = 100;

/**
 * BR-13 for one check-in: `null` if there is nothing to do. Reads everything
 * again, because the moderator or the player may have been faster.
 */
export async function expireCheckIn(db: Firestore, id: string, now: number): Promise<CheckInStatus | null> {
  return inTransaction(db, async (tx) => {
    const doc = await tx.get(db.doc(checkInPath(id)));
    if (!doc.exists) return null;
    const checkIn = checkInOf(doc);
    const decision = EXPIRES[checkIn.status];
    if (!decision || checkIn.deadlineMs === null || checkIn.deadlineMs > now) return null;
    const player = await loadPlayer(tx, db, checkIn.challengeId, checkIn.userId);
    // Time does not run out in a frozen challenge (§11).
    if (player.challengeStatus !== "active") return null;
    return applyDecision(tx, db, player, id, { decision, reviewerId: "system", reason: null }, now);
  });
}

export interface ExpiryResult {
  autoApproved: string[];
  autoRejected: string[];
}

/**
 * Settles every check-in whose time is up. One that fails is tried again next
 * time; the others go on, and the error is reported at the end.
 */
export async function expireCheckIns(db: Firestore, now: number, pageSize = PAGE_SIZE): Promise<ExpiryResult> {
  const result: ExpiryResult = { autoApproved: [], autoRejected: [] };
  const errors: unknown[] = [];
  const due = db
    .collection("dailyCheckIns")
    .where("status", "in", OPEN_STATUSES)
    .where("statusDeadline", "<=", Timestamp.fromMillis(now))
    .orderBy("statusDeadline")
    .limit(pageSize);
  // Continues after the last one seen: failed and frozen ones would come back forever.
  let last: QueryDocumentSnapshot | undefined;
  for (;;) {
    const page = await (last ? due.startAfter(last) : due).get();
    for (const { id } of page.docs) {
      try {
        const status = await expireCheckIn(db, id, now);
        if (status) (status === "rejected" ? result.autoRejected : result.autoApproved).push(id);
      } catch (error) {
        logger.error("check-in could not be settled", { checkInId: id, error });
        errors.push(error);
      }
    }
    if (page.size < pageSize) break;
    last = page.docs[page.size - 1];
  }
  if (errors.length > 0) {
    throw new AggregateError(errors, `${errors.length} check-in(s) failed: ${errors.map(String).join("; ")}`);
  }
  return result;
}
