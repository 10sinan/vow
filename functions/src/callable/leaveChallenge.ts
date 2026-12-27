import { logger } from "firebase-functions/v2";
import { requireAuth, requireCaller } from "../data/accounts";
import { inTransaction, loadChallenge, loadOwned, requireOpen, saveMembership } from "../data/challengeStore";
import { deleteFilesWithoutRecord } from "../data/checkInCleanup";
import { codeOf } from "../data/proofFiles";
import { ChallengeError } from "../domain/challengeError";
import { isMember, leave, removePlayer } from "../domain/membership";
import { CheckInHandler, checkInCallable } from "./checkInCallable";
import { challengeCallable, challengeHandler, idFrom } from "./challengeCallable";

/**
 * BR-16. Allowed between the start time and the scheduler's run, too, but not
 * once the last day is over: the result is only waiting to be settled
 * (leaderboard-penalties BR-11).
 */
export const leaveChallengeHandler = challengeHandler(async (db, auth, data, now) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await loadChallenge(tx, db, challengeId);
    // Not a member (any more): leaving again is fine and reveals nothing.
    if (!challenge || !isMember(challenge.membership, uid)) return {};
    const { status } = challenge;
    const isOver = status === "active" && now >= challenge.endMs;
    if ((status !== "pending" && status !== "active") || isOver) throw new ChallengeError("challenge-not-open");
    await saveMembership(tx, db, challenge, leave(challenge.membership, uid, status));
    return {};
  });
});

export const removeParticipantHandler = challengeHandler(async (db, auth, data, now) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");
  const userId = idFrom(data, "userId");

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await loadOwned(tx, db, challengeId, uid);
    requireOpen(challenge, now);
    const membership = removePlayer(challenge.membership, userId);
    if (membership !== challenge.membership) await saveMembership(tx, db, challenge, membership);
    return {};
  });
});

/** Leaving, and then removing photos nobody would find again. */
export const leaveWithFilesHandler: CheckInHandler<object> = async ({ db, bucket }, auth, data, now) => {
  const result = await leaveChallengeHandler(db, auth, data, now);
  const challengeId = idFrom(data, "challengeId");
  try {
    await deleteFilesWithoutRecord(db, bucket, challengeId, requireAuth(auth));
  } catch (error) {
    logger.error("photos could not be deleted", { challengeId, code: codeOf(error) });
  }
  return result;
};

export const leaveChallenge = checkInCallable(leaveWithFilesHandler);
export const removeParticipant = challengeCallable(removeParticipantHandler);
