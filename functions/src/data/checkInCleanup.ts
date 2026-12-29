import { FieldPath, FieldValue, Firestore, Timestamp } from "firebase-admin/firestore";
import { CheckInStatus, OPEN_STATUSES } from "../domain/checkIn";
import { globalStreakPath, participantPath, penaltyPrefix, proofPrefix } from "../paths";
import { inTransaction } from "./challengeStore";
import { loadCommentRefs, removeComments } from "./commentStore";
import { BucketSource } from "./proofFiles";

const BATCH_SIZE = 500;

/** Runs `step` for every item; one that fails does not stop the others. */
async function forEach<T>(what: string, items: Iterable<T>, step: (item: T) => Promise<unknown>): Promise<void> {
  const errors: unknown[] = [];
  for (const item of items) {
    try {
      await step(item);
    } catch (error) {
      errors.push(error);
    }
  }
  if (errors.length > 0) throw new AggregateError(errors, `${what}: ${errors.map(String).join("; ")}`);
}

/**
 * Every challenge the user may have uploaded photos in. Has to be read before
 * the memberships are cleaned up, which deletes some of the records.
 */
export async function challengesWithPhotos(db: Firestore, uid: string): Promise<string[]> {
  const lists = await Promise.all(
    ["challengeParticipants", "dailyCheckIns"].map((name) =>
      db.collection(name).where("userId", "==", uid).select("challengeId").get(),
    ),
  );
  return [...new Set(lists.flatMap((list) => list.docs.map((d) => d.get("challengeId") as string)))];
}

/**
 * BR-18, and BR-25 of the leaderboard module: the photos of check-ins and
 * penalties, also those that were never submitted. By folder, so a penalty that
 * is written meanwhile is covered too.
 */
export const deleteProofFiles = (bucket: BucketSource, uid: string, challengeIds: readonly string[]): Promise<void> =>
  forEach(
    "proof files",
    challengeIds.flatMap((id) => [proofPrefix(id, uid), penaltyPrefix(id, uid)]),
    (prefix) => bucket().deleteFiles({ prefix }),
  );

/**
 * Whoever leaves before the start has no record any more, so deleting the
 * account would not find what they uploaded there. Nothing can have been
 * submitted: with a record, which stays from the start on, this does nothing.
 */
export async function deleteFilesWithoutRecord(
  db: Firestore,
  bucket: BucketSource,
  challengeId: string,
  uid: string,
): Promise<void> {
  if ((await db.doc(participantPath(challengeId, uid)).get()).exists) return;
  await deleteProofFiles(bucket, uid, [challengeId]);
}

/** Deletes every document that names the user in `field`, in batches. */
async function deleteOwned(db: Firestore, collection: string, field: string, uid: string, batchSize: number): Promise<void> {
  const query = db.collection(collection).where(field, "==", uid).limit(batchSize);
  for (;;) {
    const page = await query.get();
    if (page.empty) return;
    const batch = db.batch();
    page.docs.forEach((doc) => batch.delete(doc.ref));
    await batch.commit();
  }
}

export const deleteProofMedia = (db: Firestore, uid: string, batchSize = BATCH_SIZE): Promise<void> =>
  deleteOwned(db, "proofMedia", "ownerId", uid, batchSize);

/** modules/badges-comments BR-19, also those that were removed or hidden. */
export const deleteComments = (db: Firestore, uid: string, batchSize = BATCH_SIZE): Promise<void> =>
  deleteOwned(db, "comments", "authorId", uid, batchSize);

export const deleteUserBadges = (db: Firestore, uid: string, batchSize = BATCH_SIZE): Promise<void> =>
  deleteOwned(db, "userBadges", "userId", uid, batchSize);

/** modules/notifications BR-09. */
export const deleteNotifications = (db: Firestore, uid: string, batchSize = BATCH_SIZE): Promise<void> =>
  deleteOwned(db, "notifications", "userId", uid, batchSize);

/** BR-19. No new one appears: the callable needs the user document. */
export async function deleteReactions(db: Firestore, uid: string): Promise<void> {
  const mine = new FieldPath("reactions", uid);
  const checkIns = await db.collection("dailyCheckIns").where(mine, ">", "").select().get();
  await forEach("reactions", checkIns.docs, ({ ref }) =>
    inTransaction(db, async (tx) => {
      // Its player may be deleting it at this moment.
      if ((await tx.get(ref)).exists) tx.update(ref, mine, FieldValue.delete(), "updatedAt", FieldValue.serverTimestamp());
    }),
  );
}

/**
 * BR-18: what nobody has decided yet disappears together with its log; the
 * rest stays without the player's words and photos. Running it again changes
 * nothing.
 */
export async function forgetCheckIns(db: Firestore, uid: string): Promise<void> {
  const checkIns = await db.collection("dailyCheckIns").where("userId", "==", uid).select().get();
  await forEach("check-ins", checkIns.docs, ({ ref }) =>
    inTransaction(db, async (tx) => {
      const doc = await tx.get(ref);
      if (!doc.exists) return;
      if (OPEN_STATUSES.includes(doc.get("status") as CheckInStatus)) {
        const log = await tx.get(db.collection("checkInReviews").where("checkInId", "==", ref.id));
        // The comments of others go with it, as when a player deletes it.
        const comments = await loadCommentRefs(tx, db, ref.id);
        log.docs.forEach((entry) => tx.delete(entry.ref));
        removeComments(tx, comments, Timestamp.now());
        tx.delete(ref);
      } else {
        tx.update(ref, { note: null, appealReason: null, mediaIds: [], updatedAt: FieldValue.serverTimestamp() });
      }
    }),
  );
  const appeals = await db
    .collection("checkInReviews")
    .where("reviewerId", "==", uid)
    .where("decision", "==", "appeal")
    .select()
    .get();
  await forEach("appeals", appeals.docs, ({ ref }) =>
    ref.update({ reason: null, updatedAt: FieldValue.serverTimestamp() }),
  );
}

/** BR-25: the penalties stay, without the photos, whose records `deleteProofMedia` removes. */
export async function forgetPenalties(db: Firestore, uid: string): Promise<void> {
  const penalties = await db.collection("penalties").where("userId", "==", uid).select("proofMediaIds").get();
  const withPhotos = penalties.docs.filter((d) => d.get("proofMediaIds")?.length > 0);
  await forEach("penalties", withPhotos, ({ ref }) =>
    ref.update({ proofMediaIds: [], updatedAt: FieldValue.serverTimestamp() }),
  );
}

/** BR-25. No new one appears: `settle` writes none without the user document. */
export async function deleteGlobalStreak(db: Firestore, uid: string): Promise<void> {
  await db.doc(globalStreakPath(uid)).delete();
}
