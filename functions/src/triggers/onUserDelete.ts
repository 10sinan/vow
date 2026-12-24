import { Firestore, getFirestore } from "firebase-admin/firestore";
import { getStorage, Storage } from "firebase-admin/storage";
import * as functionsV1 from "firebase-functions/v1";
import { REGION } from "../config";
import { deleteInvites, detachFromChallenges } from "../data/accountCleanup";
import { avatarPrefix, userPath, userPrivatePath, usernamePath } from "../paths";

type Bucket = ReturnType<Storage["bucket"]>;

/** Firestore batches hold at most 500 writes. */
const BATCH_SIZE = 500;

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
}

/** Removes every friendship, request and block the user is part of. */
export async function deleteFriendships(
  db: Firestore,
  uid: string,
  batchSize = BATCH_SIZE,
): Promise<number> {
  const query = db.collection("friendships").where("userIds", "array-contains", uid).limit(batchSize);
  let deleted = 0;
  for (;;) {
    const page = await query.get();
    if (page.empty) return deleted;
    const batch = db.batch();
    page.docs.forEach((doc) => batch.delete(doc.ref));
    await batch.commit();
    deleted += page.size;
  }
}

/** Takes a factory: without a configured bucket the lookup itself throws. */
export async function deleteAvatar(bucket: () => Bucket, uid: string): Promise<void> {
  await bucket().deleteFiles({ prefix: avatarPrefix(uid) });
}

/**
 * Everything onUserDelete does (modules/profile-friends BR-12, modules/
 * challenges BR-20). The user document goes first: friend requests, avatar
 * uploads and every challenge callable need it, so nothing new can appear while
 * the rest is being removed. A failing step does not stop
 * the others, but the function still fails so that it shows up in the logs.
 */
export async function deleteUserData(db: Firestore, bucket: () => Bucket, uid: string): Promise<void> {
  const errors: unknown[] = [];
  const attempt = (step: Promise<unknown>) =>
    step.catch((error: unknown) => {
      errors.push(error);
    });
  await attempt(deleteUserDocuments(db, uid));
  await Promise.all([
    attempt(deleteFriendships(db, uid)),
    attempt(deleteAvatar(bucket, uid)),
    // One after the other: both touch the invites of the same challenges.
    attempt(detachFromChallenges(db, uid)).then(() => attempt(deleteInvites(db, uid))),
  ]);
  // TODO(prompt-06): dailyCheckIns, proofMedia.
  // TODO(prompt-09): notifications.
  if (errors.length > 0) throw new AggregateError(errors, `cleanup failed: ${errors.map(String).join("; ")}`);
}

export const onUserDelete = functionsV1
  .region(REGION)
  .auth.user()
  .onDelete(async (user) => {
    await deleteUserData(getFirestore(), () => getStorage().bucket(), user.uid);
  });
