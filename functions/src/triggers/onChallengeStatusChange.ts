import { FieldValue, Firestore, getFirestore } from "firebase-admin/firestore";
import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { inTransaction } from "../data/challengeStore";
import { inviteCodePath } from "../paths";

/**
 * BR-18: once a challenge is no longer pending, its open invites expire and
 * the code is free again. Safe to run twice, and next to onUserDelete, which
 * may be deleting the same invites.
 */
export async function closeInvites(db: Firestore, challengeId: string, inviteCode: string | null): Promise<void> {
  await inTransaction(db, async (tx) => {
    const codeRef = inviteCode ? db.doc(inviteCodePath(inviteCode)) : null;
    const code = codeRef && (await tx.get(codeRef));
    const open = await tx.get(
      db.collection("challengeInvites").where("challengeId", "==", challengeId).where("status", "==", "pending"),
    );
    for (const invite of open.docs) {
      tx.update(invite.ref, { status: "expired", updatedAt: FieldValue.serverTimestamp() });
    }
    // The code may already belong to another challenge.
    if (codeRef && code?.get("challengeId") === challengeId) tx.delete(codeRef);
  });
}

export const onChallengeStatusChange = onDocumentUpdated(
  { document: "challenges/{challengeId}", region: REGION, retry: true },
  async (event) => {
    const before = event.data?.before;
    if (before?.get("status") !== "pending" || event.data?.after.get("status") === "pending") return;
    await closeInvites(getFirestore(), event.params.challengeId, before.get("inviteCode") ?? null);
  },
);
