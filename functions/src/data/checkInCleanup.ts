import { FieldValue, Firestore } from "firebase-admin/firestore";
import { CheckInStatus, OPEN_STATUSES } from "../domain/checkIn";
import { participantPath, proofPrefix } from "../paths";
import { inTransaction } from "./challengeStore";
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

/** BR-18: the files, also those that were never submitted. */
export const deleteProofFiles = (bucket: BucketSource, uid: string, challengeIds: readonly string[]): Promise<void> =>
  forEach("proof files", challengeIds, (id) => bucket().deleteFiles({ prefix: proofPrefix(id, uid) }));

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

export async function deleteProofMedia(db: Firestore, uid: string, batchSize = BATCH_SIZE): Promise<void> {
  const query = db.collection("proofMedia").where("ownerId", "==", uid).limit(batchSize);
  for (;;) {
    const page = await query.get();
    if (page.empty) return;
    const batch = db.batch();
    page.docs.forEach((doc) => batch.delete(doc.ref));
    await batch.commit();
  }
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
        log.docs.forEach((entry) => tx.delete(entry.ref));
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
