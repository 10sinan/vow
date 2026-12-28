import { randomUUID } from "node:crypto";
import {
  DocumentReference,
  DocumentSnapshot,
  Firestore,
  Timestamp,
  Transaction,
} from "firebase-admin/firestore";
import { Actor, CheckIn, CheckInChallenge, CheckInStatus, Decision, NewPhoto, outcomeOf } from "../domain/checkIn";
import { CheckInError } from "../domain/checkInError";
import {
  challengePath,
  checkInPath,
  participantPath,
  penaltyFilePath,
  proofFilePath,
  proofMediaPath,
  reviewPath,
} from "../paths";
import { ProofFile } from "./proofFiles";
import { PlayerState, settle } from "./standingStore";

const millis = (value: unknown): number | null => (value instanceof Timestamp ? value.toMillis() : null);
const timestamp = (ms: number | null) => (ms === null ? null : Timestamp.fromMillis(ms));

/** A new value on every change of the content (BR-11). */
export const newRevision = (): string => randomUUID();

export function checkInOf(doc: DocumentSnapshot): CheckIn {
  return {
    challengeId: doc.get("challengeId"),
    userId: doc.get("userId"),
    dayKey: doc.get("dayKey"),
    note: doc.get("note") ?? null,
    mediaIds: doc.get("mediaIds") ?? [],
    status: doc.get("status"),
    deadlineMs: millis(doc.get("statusDeadline")),
    revision: doc.get("revision"),
    extraProofUsed: doc.get("extraProofUsed") === true,
    appealUsed: doc.get("appealUsed") === true,
    appealReason: doc.get("appealReason") ?? null,
    lastReviewId: doc.get("lastReviewId") ?? null,
  };
}

/**
 * The challenge as far as check-ins need it. Unlike `loadChallenge` this does
 * not read every participant, so players of one challenge do not wait for each
 * other.
 */
export async function loadCheckInChallenge(
  tx: Transaction,
  db: Firestore,
  challengeId: string,
  uid: string,
): Promise<{ challenge: CheckInChallenge; me: Actor & { isMember: boolean } }> {
  const [data, record] = await tx.getAll(
    db.doc(challengePath(challengeId)),
    db.doc(participantPath(challengeId, uid)),
  );
  // A missing challenge looks like somebody else's.
  if (!data.exists) throw new CheckInError("not-allowed");
  // Also a moderator who does not play.
  const isMember = record.get("status") === "active";
  return {
    challenge: {
      status: data.get("status"),
      startMs: millis(data.get("startDate")) ?? Number.NaN,
      endMs: millis(data.get("endDate")) ?? Number.NaN,
      timezone: data.get("timezone"),
      frequency: data.get("frequency"),
      checkInWindow: data.get("checkInWindow"),
      proofRequirements: data.get("proofRequirements"),
      moderatorId: data.get("moderatorId"),
      moderatorAccepted: data.get("moderatorAccepted") === true,
    },
    me: { uid, isMember, isPlayer: isMember && record.get("role") === "player" },
  };
}

/**
 * Refuses photos that are not there or whose ID was ever used, by anybody. The
 * record of a removed photo stays, so an ID and its path serve only once and a
 * file that was checked cannot be replaced later (§5).
 */
export async function requireUnusedPhotos(
  tx: Transaction,
  db: Firestore,
  photos: readonly NewPhoto[],
  files: ReadonlyMap<string, ProofFile>,
): Promise<void> {
  if (photos.length === 0) return;
  const records = await tx.getAll(...photos.map((photo) => db.doc(proofMediaPath(photo.mediaId))));
  photos.forEach(({ mediaId }, i) => {
    if (records[i].exists || !files.has(mediaId)) throw new CheckInError("photo-missing", { mediaId });
  });
}

/** What a photo is proof of; a penalty's carries `penaltyId` instead of `checkInId` (docs/04 §3.7). */
export type PhotoTarget = { challengeId: string; userId: string } & (
  | { checkInId: string; purpose: "checkin" | "extra_proof" }
  | { penaltyId: string; purpose: "penalty_proof" }
);

export function createPhotos(
  tx: Transaction,
  db: Firestore,
  target: PhotoTarget,
  photos: readonly NewPhoto[],
  files: ReadonlyMap<string, ProofFile>,
  now: number,
): void {
  const { challengeId, userId, purpose } = target;
  for (const photo of photos) {
    const of =
      target.purpose === "penalty_proof"
        ? {
            penaltyId: target.penaltyId,
            storagePath: penaltyFilePath(challengeId, userId, target.penaltyId, photo.mediaId),
          }
        : {
            checkInId: target.checkInId,
            storagePath: proofFilePath(challengeId, userId, target.checkInId, photo.mediaId),
          };
    tx.create(db.doc(proofMediaPath(photo.mediaId)), {
      challengeId,
      ownerId: userId,
      ...of,
      type: "image",
      width: photo.width,
      height: photo.height,
      sizeBytes: files.get(photo.mediaId)?.size ?? 0,
      source: photo.source,
      capturedAt: timestamp(photo.capturedAtMs),
      purpose,
      createdAt: Timestamp.fromMillis(now),
      updatedAt: Timestamp.fromMillis(now),
    });
  }
}

/** Keeps the records, see `requireUnusedPhotos`. The files are deleted after the commit. */
export function retirePhotos(tx: Transaction, db: Firestore, mediaIds: readonly string[], now: number): void {
  const at = Timestamp.fromMillis(now);
  for (const id of mediaIds) tx.update(db.doc(proofMediaPath(id)), { removedAt: at, updatedAt: at });
}

/**
 * The only way a check-in gets another status through a decision, be it the
 * moderator's, the scheduler's or an appeal: status and log entry change
 * together (BR-15), and with them the player's score. Returns the new status.
 * `player` comes from `loadPlayer`, read before anything is written.
 */
export function applyDecision(
  tx: Transaction,
  db: Firestore,
  player: PlayerState,
  checkInId: string,
  entry: { decision: Decision; reviewerId: string; reason: string | null },
  now: number,
): CheckInStatus {
  const checkIn = player.checkIns.get(checkInId);
  if (!checkIn) throw new Error("the check-in is not among the player's");
  const { decision, reviewerId, reason } = entry;
  const { status, deadlineMs } = outcomeOf(decision, now);
  const at = Timestamp.fromMillis(now);
  // The first decision takes the ID of the check-in, so there is only one.
  const review: DocumentReference =
    checkIn.lastReviewId === null ? db.doc(reviewPath(checkInId)) : db.collection("checkInReviews").doc();
  tx.create(review, {
    checkInId,
    challengeId: checkIn.challengeId,
    playerId: checkIn.userId,
    reviewerId,
    decision,
    reason,
    previousStatus: checkIn.status,
    newStatus: status,
    createdAt: at,
    updatedAt: at,
  });
  tx.update(db.doc(checkInPath(checkInId)), {
    status,
    statusDeadline: timestamp(deadlineMs),
    // An appeal is not a decision on the check-in.
    ...(decision === "appeal" ? { appealUsed: true, appealReason: reason } : { lastReviewId: review.id }),
    ...(decision === "request_more_proof" ? { extraProofUsed: true } : {}),
    updatedAt: at,
  });
  settle(tx, db, player, { checkIns: new Map([[checkInId, { ...checkIn, status, deadlineMs }]]) }, now);
  return status;
}
