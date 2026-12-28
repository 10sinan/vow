import { DocumentReference, Firestore, Query, Timestamp, Transaction } from "firebase-admin/firestore";

export const visibleComments = (db: Firestore, checkInId: string): Query =>
  db.collection("comments").where("checkInId", "==", checkInId).where("status", "==", "visible");

/**
 * What has to go with a check-in. The next one of the same day gets the same
 * ID and would show them (modules/badges-comments BR-07), hence in the
 * transaction that deletes it. To be called before its first write.
 */
export const loadCommentRefs = async (tx: Transaction, db: Firestore, checkInId: string): Promise<DocumentReference[]> =>
  (await tx.get(visibleComments(db, checkInId).select())).docs.map((d) => d.ref);

/** Not deleted for real: an admin may still have to look into a report (BR-05). */
export function removeComments(tx: Transaction, refs: readonly DocumentReference[], updatedAt: Timestamp): void {
  for (const ref of refs) tx.update(ref, { status: "deleted", updatedAt });
}
