import { Firestore, getFirestore } from "firebase-admin/firestore";
import * as functionsV1 from "firebase-functions/v1";
import { REGION } from "../config";
import { userPath, userPrivatePath, usernamePath } from "../paths";

/**
 * Removes the account's documents (BR-09). Idempotent. The username is
 * released only if it still points at this uid.
 */
export async function deleteUserDocuments(db: Firestore, uid: string): Promise<void> {
  const userRef = db.doc(userPath(uid));
  await db.runTransaction(async (tx) => {
    const user = await tx.get(userRef);
    const username = user.get("username") as string | null | undefined;
    const nameRef = username ? db.doc(usernamePath(username)) : null;
    const name = nameRef ? await tx.get(nameRef) : null;
    if (nameRef && name?.get("uid") === uid) tx.delete(nameRef);
    tx.delete(db.doc(userPrivatePath(uid)));
    tx.delete(userRef);
  });
  // TODO(prompt-04): friendships, avatars in Storage.
  // TODO(prompt-05): challengeParticipants / owned challenges (docs/04 §6).
  // TODO(prompt-06): dailyCheckIns, proofMedia.
  // TODO(prompt-09): notifications.
}

export const onUserDelete = functionsV1
  .region(REGION)
  .auth.user()
  .onDelete(async (user) => {
    await deleteUserDocuments(getFirestore(), user.uid);
  });
