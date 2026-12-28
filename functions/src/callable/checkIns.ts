import { logger } from "firebase-functions/v2";
import { DocumentSnapshot, Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { requireAuth, requireCaller } from "../data/accounts";
import { inTransaction } from "../data/challengeStore";
import {
  applyDecision,
  checkInOf,
  createPhotos,
  loadCheckInChallenge,
  newRevision,
  requireUnusedPhotos,
  retirePhotos,
} from "../data/checkInStore";
import { loadCommentRefs, removeComments } from "../data/commentStore";
import { BucketSource, codeOf, deletePhotos, findPhotos } from "../data/proofFiles";
import { loadPlayer } from "../data/standingStore";
import { dayKeyOf, isDayKey } from "../domain/calendar";
import {
  CheckIn,
  isWeekComplete,
  NewPhoto,
  requireCanAddProof,
  requireCanAppeal,
  requireCanEdit,
  requireCanSubmit,
  requireSource,
  requireValidContent,
  REVIEW_MS,
  weekOf,
} from "../domain/checkIn";
import { CheckInError } from "../domain/checkInError";
import { checkInIdOf, checkInPath, proofFilePath } from "../paths";
import { idFrom, inputOf } from "./challengeCallable";
import { checkInCallable, checkInHandler, noteFrom, photosFrom, reasonFrom, revisionFrom } from "./checkInCallable";

const sameList = (a: readonly string[], b: readonly string[]) =>
  a.length === b.length && a.every((id, i) => id === b[i]);

async function getCheckIn(tx: Transaction, db: Firestore, checkInId: string): Promise<CheckIn> {
  const doc = await tx.get(db.doc(checkInPath(checkInId)));
  if (!doc.exists) throw new CheckInError("check-in-not-found");
  return checkInOf(doc);
}

const filesOf = (
  bucket: BucketSource,
  target: { challengeId: string; userId: string; checkInId: string },
  photos: readonly NewPhoto[],
) =>
  findPhotos(
    bucket,
    new Map(
      photos.map(({ mediaId }) => [
        mediaId,
        proofFilePath(target.challengeId, target.userId, target.checkInId, mediaId),
      ]),
    ),
  );

/** The check-in is saved by now, so a file that stays behind is no reason to fail. */
async function deleteFiles(bucket: BucketSource, checkInId: string, paths: readonly string[]): Promise<void> {
  try {
    await deletePhotos(bucket, paths);
  } catch (error) {
    logger.error("photos could not be deleted", { checkInId, code: codeOf(error) });
  }
}

/** BR-01…06. */
export const submitCheckInHandler = checkInHandler(async ({ db, bucket }, auth, data, now) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");
  const dayKey = inputOf(data).dayKey;
  if (!isDayKey(dayKey)) throw new CheckInError("invalid-content", { field: "dayKey" });
  const note = noteFrom(data);
  const { mediaIds, added } = photosFrom(data, { keep: false });
  const checkInId = checkInIdOf(challengeId, uid, dayKey);
  const target = { challengeId, userId: uid, checkInId };
  const files = await filesOf(bucket, target, added);

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const { challenge, me } = await loadCheckInChallenge(tx, db, challengeId, uid);
    const existing: DocumentSnapshot = await tx.get(db.doc(checkInPath(checkInId)));
    if (existing.exists) {
      const before = checkInOf(existing);
      // The answer to a successful call may have been lost.
      if (before.note === note && sameList(before.mediaIds, mediaIds)) return { checkInId };
    }
    requireCanSubmit(challenge, me, dayKey, now);
    if (existing.exists) throw new CheckInError("already-submitted");
    if (challenge.frequency.type === "weekly") {
      const week = weekOf(dayKeyOf(challenge.startMs, challenge.timezone), dayKey);
      const others = await tx.get(
        db
          .collection("dailyCheckIns")
          .where("challengeId", "==", challengeId)
          .where("userId", "==", uid)
          .where("dayKey", ">=", week.first)
          .where("dayKey", "<=", week.last),
      );
      if (isWeekComplete(challenge.frequency, others.docs.map((d) => d.get("status")))) {
        throw new CheckInError("week-complete");
      }
    }
    requireValidContent(challenge, { note, mediaIds, added });
    await requireUnusedPhotos(tx, db, added, files);

    createPhotos(tx, db, { ...target, purpose: "checkin" }, added, files, now);
    const at = Timestamp.fromMillis(now);
    tx.create(existing.ref, {
      challengeId,
      userId: uid,
      dayKey,
      note,
      mediaIds,
      status: "pending_review",
      submittedAt: at,
      statusDeadline: Timestamp.fromMillis(now + REVIEW_MS),
      revision: newRevision(),
      lastReviewId: null,
      extraProofUsed: false,
      appealUsed: false,
      appealReason: null,
      createdAt: at,
      updatedAt: at,
    });
    return { checkInId };
  });
});

/** BR-07: does not extend the time for the review. */
export const updateCheckInHandler = checkInHandler(async ({ db, bucket }, auth, data, now) => {
  const uid = requireAuth(auth);
  const checkInId = idFrom(data, "checkInId");
  const revision = revisionFrom(data);
  const note = noteFrom(data);
  const { mediaIds, added } = photosFrom(data, { keep: true });
  const newIds = new Set(added.map((photo) => photo.mediaId));

  // The paths need the challenge, which is only in the check-in.
  const challengeId = (await db.doc(checkInPath(checkInId)).get()).get("challengeId") as string | undefined;
  if (challengeId === undefined) {
    await inTransaction(db, (tx) => requireCaller(tx, db, uid));
    throw new CheckInError("check-in-not-found");
  }
  const files = await filesOf(bucket, { challengeId, userId: uid, checkInId }, added);

  const removed = await inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const checkIn = await getCheckIn(tx, db, checkInId);
    const { challenge, me } = await loadCheckInChallenge(tx, db, checkIn.challengeId, uid);
    if (checkIn.userId === uid && checkIn.note === note && sameList(checkIn.mediaIds, mediaIds)) return [];
    requireCanEdit(challenge, checkIn, me, revision, now);
    if (mediaIds.some((id) => !newIds.has(id) && !checkIn.mediaIds.includes(id))) {
      throw new CheckInError("invalid-content", { field: "photos" });
    }
    requireValidContent(challenge, { note, mediaIds, added });
    await requireUnusedPhotos(tx, db, added, files);

    const dropped = checkIn.mediaIds.filter((id) => !mediaIds.includes(id));
    createPhotos(tx, db, { challengeId, userId: uid, checkInId, purpose: "checkin" }, added, files, now);
    retirePhotos(tx, db, dropped, now);
    tx.update(db.doc(checkInPath(checkInId)), {
      note,
      mediaIds,
      revision: newRevision(),
      updatedAt: Timestamp.fromMillis(now),
    });
    return dropped;
  });
  await deleteFiles(bucket, checkInId, removed.map((id) => proofFilePath(challengeId, uid, checkInId, id)));
  return {};
});

/** BR-07. Deleting what is already gone is fine. */
export const deleteCheckInHandler = checkInHandler(async ({ db, bucket }, auth, data, now) => {
  const uid = requireAuth(auth);
  const checkInId = idFrom(data, "checkInId");
  const revision = revisionFrom(data);

  const paths = await inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const doc = await tx.get(db.doc(checkInPath(checkInId)));
    if (!doc.exists) return [];
    const checkIn = checkInOf(doc);
    const { challenge, me } = await loadCheckInChallenge(tx, db, checkIn.challengeId, uid);
    requireCanEdit(challenge, checkIn, me, revision, now);
    const comments = await loadCommentRefs(tx, db, checkInId);
    retirePhotos(tx, db, checkIn.mediaIds, now);
    removeComments(tx, comments, Timestamp.fromMillis(now));
    tx.delete(doc.ref);
    return checkIn.mediaIds.map((id) => proofFilePath(checkIn.challengeId, uid, checkInId, id));
  });
  await deleteFiles(bucket, checkInId, paths);
  return {};
});

/** BR-12: back to the queue with more photos and a new deadline. */
export const addExtraProofHandler = checkInHandler(async ({ db, bucket }, auth, data, now) => {
  const uid = requireAuth(auth);
  const checkInId = idFrom(data, "checkInId");
  const { mediaIds, added } = photosFrom(data, { keep: false });

  const challengeId = (await db.doc(checkInPath(checkInId)).get()).get("challengeId") as string | undefined;
  const files =
    challengeId === undefined
      ? new Map()
      : await filesOf(bucket, { challengeId, userId: uid, checkInId }, added);

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const checkIn = await getCheckIn(tx, db, checkInId);
    const { challenge, me } = await loadCheckInChallenge(tx, db, checkIn.challengeId, uid);
    const isRepeat =
      checkIn.userId === uid &&
      checkIn.extraProofUsed &&
      checkIn.status !== "needs_more_proof" &&
      sameList(checkIn.mediaIds.slice(-mediaIds.length), mediaIds);
    if (isRepeat) return {};
    requireCanAddProof(challenge, checkIn, me, now);
    requireSource(challenge, added);
    await requireUnusedPhotos(tx, db, added, files);

    const target = { challengeId: checkIn.challengeId, userId: uid, checkInId, purpose: "extra_proof" as const };
    createPhotos(tx, db, target, added, files, now);
    tx.update(db.doc(checkInPath(checkInId)), {
      mediaIds: [...checkIn.mediaIds, ...mediaIds],
      status: "pending_review",
      statusDeadline: Timestamp.fromMillis(now + REVIEW_MS),
      revision: newRevision(),
      updatedAt: Timestamp.fromMillis(now),
    });
    return {};
  });
});

/** BR-14. */
export const appealCheckInHandler = checkInHandler(async ({ db }, auth, data, now) => {
  const uid = requireAuth(auth);
  const checkInId = idFrom(data, "checkInId");
  const reason = reasonFrom(data, true);

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const checkIn = await getCheckIn(tx, db, checkInId);
    const { challenge, me } = await loadCheckInChallenge(tx, db, checkIn.challengeId, uid);
    if (checkIn.userId === uid && checkIn.appealUsed && checkIn.appealReason === reason) return {};
    requireCanAppeal(challenge, checkIn, me, now);
    const player = await loadPlayer(tx, db, checkIn.challengeId, uid);
    applyDecision(tx, db, player, checkInId, { decision: "appeal", reviewerId: uid, reason }, now);
    return {};
  });
});

export const submitCheckIn = checkInCallable(submitCheckInHandler);
export const updateCheckIn = checkInCallable(updateCheckInHandler);
export const deleteCheckIn = checkInCallable(deleteCheckInHandler);
export const addExtraProof = checkInCallable(addExtraProofHandler);
export const appealCheckIn = checkInCallable(appealCheckInHandler);
