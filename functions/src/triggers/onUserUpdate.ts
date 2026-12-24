import { DocumentReference, FieldValue, Firestore, getFirestore } from "firebase-admin/firestore";
import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { snapshotOf } from "../data/accounts";
import { inTransaction } from "../data/challengeStore";
import { userPath } from "../paths";

/** Records updated in one transaction. */
const PAGE_SIZE = 100;

/**
 * BR-19: copies the current profile to all participant records of the user.
 * Reads the profile in the same transaction instead of taking it from the
 * event, so a late event cannot bring an old name back, nor undo the
 * anonymization of a deleted account.
 */
export async function refreshUserSnapshots(db: Firestore, uid: string, pageSize = PAGE_SIZE): Promise<void> {
  const records = await db.collection("challengeParticipants").where("userId", "==", uid).select().get();
  const refs: DocumentReference[] = records.docs.map((d) => d.ref);
  for (let i = 0; i < refs.length; i += pageSize) {
    await inTransaction(db, async (tx) => {
      const user = await tx.get(db.doc(userPath(uid)));
      if (!user.exists) return;
      const userSnapshot = snapshotOf(user);
      for (const record of await tx.getAll(...refs.slice(i, i + pageSize))) {
        if (record.exists) tx.update(record.ref, { userSnapshot, updatedAt: FieldValue.serverTimestamp() });
      }
    });
  }
}

export const onUserUpdate = onDocumentUpdated(
  { document: "users/{uid}", region: REGION, retry: true },
  async (event) => {
    if (!event.data) return;
    const [before, after] = [snapshotOf(event.data.before), snapshotOf(event.data.after)];
    if (JSON.stringify(before) === JSON.stringify(after)) return;
    await refreshUserSnapshots(getFirestore(), event.params.uid);
  },
);
