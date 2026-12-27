/** Penalty proof and the verdict on it (modules/leaderboard-penalties §8.4). */
import { DocumentSnapshot, Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { requireAuth, requireCaller } from "../data/accounts";
import { inTransaction } from "../data/challengeStore";
import { createPhotos, loadCheckInChallenge, requireUnusedPhotos } from "../data/checkInStore";
import { findPhotos } from "../data/proofFiles";
import { loadPlayer, settle } from "../data/standingStore";
import { CheckInError } from "../domain/checkInError";
import { Penalty, requirePenaltyAction } from "../domain/penalty";
import { penaltyFilePath, penaltyPath } from "../paths";
import { idFrom, inputOf } from "./challengeCallable";
import { checkInCallable, checkInHandler, photosFrom, reasonFrom } from "./checkInCallable";

type StoredPenalty = Penalty & { challengeId: string; proofMediaIds: string[]; resolvedBy: string | null };

function penaltyOf(doc: DocumentSnapshot): StoredPenalty {
  if (!doc.exists) throw new CheckInError("penalty-not-found");
  return {
    challengeId: doc.get("challengeId"),
    userId: doc.get("userId"),
    type: doc.get("type"),
    status: doc.get("status"),
    proofMediaIds: doc.get("proofMediaIds") ?? [],
    resolvedBy: doc.get("resolvedBy") ?? null,
  };
}

const getPenalty = async (tx: Transaction, db: Firestore, penaltyId: string): Promise<StoredPenalty> =>
  penaltyOf(await tx.get(db.doc(penaltyPath(penaltyId))));

/** BR-23: the settings of the check-ins, such as "camera only", do not apply. */
export const submitPenaltyProofHandler = checkInHandler(async ({ db, bucket }, auth, data, now) => {
  const uid = requireAuth(auth);
  const penaltyId = idFrom(data, "penaltyId");
  const { mediaIds, added } = photosFrom(data, { keep: false });

  // The paths need the challenge, which is only in the penalty.
  const challengeId = (await db.doc(penaltyPath(penaltyId)).get()).get("challengeId") as string | undefined;
  const files =
    challengeId === undefined
      ? new Map()
      : await findPhotos(
          bucket,
          new Map(mediaIds.map((id) => [id, penaltyFilePath(challengeId, uid, penaltyId, id)])),
        );

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const penalty = await getPenalty(tx, db, penaltyId);
    // The answer to a successful call may have been lost.
    const isRepeat =
      penalty.userId === uid &&
      penalty.proofMediaIds.length === mediaIds.length &&
      penalty.proofMediaIds.every((id, i) => id === mediaIds[i]);
    if (isRepeat) return {};
    const { challenge, me } = await loadCheckInChallenge(tx, db, penalty.challengeId, uid);
    requirePenaltyAction("submit_proof", penalty, challenge, { ...me, isAdmin: false });
    await requireUnusedPhotos(tx, db, added, files);

    const target = { challengeId: penalty.challengeId, userId: uid, penaltyId, purpose: "penalty_proof" as const };
    createPhotos(tx, db, target, added, files, now);
    tx.update(db.doc(penaltyPath(penaltyId)), {
      status: "proof_submitted",
      proofMediaIds: mediaIds,
      updatedAt: Timestamp.fromMillis(now),
    });
    return {};
  });
});

function decisionFrom(data: unknown): "complete" | "waive" {
  const value = inputOf(data).decision;
  if (value !== "complete" && value !== "waive") throw new CheckInError("invalid-content", { field: "decision" });
  return value;
}

/** BR-21, BR-22. */
export const resolvePenaltyHandler = checkInHandler(async ({ db }, auth, data, now) => {
  const uid = requireAuth(auth);
  const isAdmin = auth?.token.role === "admin";
  const penaltyId = idFrom(data, "penaltyId");
  const decision = decisionFrom(data);
  const reason = decision === "waive" ? reasonFrom(data, true) : null;
  const status = decision === "waive" ? "waived" : "completed";

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const penalty = await getPenalty(tx, db, penaltyId);
    // The answer to a successful call may have been lost.
    if (penalty.status === status && penalty.resolvedBy === uid) return {};
    const { challenge, me } = await loadCheckInChallenge(tx, db, penalty.challengeId, uid);
    requirePenaltyAction(decision, penalty, challenge, { ...me, isAdmin });

    // A finished challenge keeps its score and counters (BR-21).
    if (decision === "waive" && challenge.status === "active") {
      const player = await loadPlayer(tx, db, penalty.challengeId, penalty.userId);
      settle(tx, db, player, { waivedPenaltyId: penaltyId }, now);
    }
    const at = Timestamp.fromMillis(now);
    tx.update(db.doc(penaltyPath(penaltyId)), {
      status,
      resolvedBy: uid,
      resolvedAt: at,
      ...(reason === null ? {} : { waiveReason: reason }),
      updatedAt: at,
    });
    return {};
  });
});

export const submitPenaltyProof = checkInCallable(submitPenaltyProofHandler);
export const resolvePenalty = checkInCallable(resolvePenaltyHandler);
