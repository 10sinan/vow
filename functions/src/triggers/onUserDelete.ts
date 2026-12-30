import { Firestore, getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import * as functionsV1 from "firebase-functions/v1";
import { REGION } from "../config";
import { deleteInvites, detachFromChallenges } from "../data/accountCleanup";
import {
  challengesWithPhotos,
  deleteComments,
  deleteGlobalStreak,
  deleteNotifications,
  deleteProofFiles,
  deleteProofMedia,
  deleteReactions,
  deleteUserBadges,
  forgetCheckIns,
  forgetPenalties,
} from "../data/checkInCleanup";
import { forgetInReports } from "../data/moderationCleanup";
import { BucketSource } from "../data/proofFiles";
import { avatarPrefix, userPath, userPrivatePath, usernamePath } from "../paths";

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

export async function deleteAvatar(bucket: BucketSource, uid: string): Promise<void> {
  await bucket().deleteFiles({ prefix: avatarPrefix(uid) });
}

/**
 * Everything onUserDelete does (modules/profile-friends BR-12, modules/
 * challenges BR-20, modules/checkins-review BR-18, modules/
 * leaderboard-penalties BR-25, modules/badges-comments BR-19, modules/
 * notifications BR-09, modules/admin BR-25). The user document goes first: friend requests, uploads,
 * notifications and every callable need it, so nothing new can appear while the
 * rest is being removed. A failing step does not stop the others, but the function
 * still fails so that it shows up in the logs.
 */
export async function deleteUserData(db: Firestore, bucket: BucketSource, uid: string): Promise<void> {
  const errors: unknown[] = [];
  const attempt = (step: Promise<unknown>) =>
    step.catch((error: unknown) => {
      errors.push(error);
    });
  await attempt(deleteUserDocuments(db, uid));
  let withPhotos: string[] = [];
  await attempt(challengesWithPhotos(db, uid).then((ids) => (withPhotos = ids)));
  await Promise.all([
    attempt(deleteFriendships(db, uid)),
    attempt(deleteAvatar(bucket, uid)),
    // One after the other: both touch the invites of the same challenges.
    attempt(detachFromChallenges(db, uid)).then(() => attempt(deleteInvites(db, uid))),
    attempt(deleteProofFiles(bucket, uid, withPhotos)),
    attempt(deleteProofMedia(db, uid)),
    attempt(forgetCheckIns(db, uid)),
    attempt(forgetPenalties(db, uid)),
    attempt(deleteGlobalStreak(db, uid)),
    attempt(deleteComments(db, uid)),
    attempt(deleteReactions(db, uid)),
    attempt(deleteUserBadges(db, uid)),
    attempt(deleteNotifications(db, uid)),
    attempt(forgetInReports(db, uid)),
  ]);
  if (errors.length > 0) throw new AggregateError(errors, `cleanup failed: ${errors.map(String).join("; ")}`);
}

export const onUserDelete = functionsV1
  .region(REGION)
  .auth.user()
  .onDelete(async (user) => {
    await deleteUserData(getFirestore(), () => getStorage().bucket(), user.uid);
  });
