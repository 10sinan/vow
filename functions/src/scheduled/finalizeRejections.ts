import { Firestore, Timestamp } from "firebase-admin/firestore";
import { inTransaction } from "../data/challengeStore";
import { checkInOf } from "../data/checkInStore";
import { loadPlayer, settle } from "../data/standingStore";
import { checkInPath } from "../paths";
import { forEachDocument, PAGE_SIZE } from "./pages";

/**
 * BR-07 for one rejection: `false` if there is nothing to do. Reads it again,
 * because the player may have appealed in the meantime.
 */
export async function finalizeRejection(db: Firestore, id: string, now: number): Promise<boolean> {
  return inTransaction(db, async (tx) => {
    const doc = await tx.get(db.doc(checkInPath(id)));
    if (!doc.exists) return false;
    const checkIn = checkInOf(doc);
    if (checkIn.status !== "rejected" || checkIn.deadlineMs === null || checkIn.deadlineMs > now) return false;
    const player = await loadPlayer(tx, db, checkIn.challengeId, checkIn.userId);
    if (player.challengeStatus !== "active") return false;
    tx.update(doc.ref, { statusDeadline: null, updatedAt: Timestamp.fromMillis(now) });
    settle(tx, db, player, { checkIns: new Map([[id, { ...checkIn, deadlineMs: null }]]) }, now);
    return true;
  });
}

/** Makes every rejection final whose time to appeal is over. */
export async function finalizeRejections(
  db: Firestore,
  now: number,
  pageSize = PAGE_SIZE,
): Promise<{ finalized: string[] }> {
  const finalized: string[] = [];
  // Final ones have no deadline any more, so the range leaves them out.
  const due = db
    .collection("dailyCheckIns")
    .where("status", "==", "rejected")
    .where("statusDeadline", "<=", Timestamp.fromMillis(now))
    .orderBy("statusDeadline");
  await forEachDocument(due, pageSize, { name: "rejection", idField: "checkInId" }, async ({ id }) => {
    if (await finalizeRejection(db, id, now)) finalized.push(id);
  });
  return { finalized };
}
