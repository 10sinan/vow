import { requireAuth, requireCaller } from "../data/accounts";
import { inTransaction, loadChallenge, loadOwned, requireOpen, saveMembership } from "../data/challengeStore";
import { ChallengeError } from "../domain/challengeError";
import { isMember, leave, removePlayer } from "../domain/membership";
import { challengeCallable, challengeHandler, idFrom } from "./challengeCallable";

/** BR-16. Allowed between the start time and the scheduler's run, too. */
export const leaveChallengeHandler = challengeHandler(async (db, auth, data) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await loadChallenge(tx, db, challengeId);
    // Not a member (any more): leaving again is fine and reveals nothing.
    if (!challenge || !isMember(challenge.membership, uid)) return {};
    const { status } = challenge;
    if (status !== "pending" && status !== "active") throw new ChallengeError("challenge-not-open");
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

export const leaveChallenge = challengeCallable(leaveChallengeHandler);
export const removeParticipant = challengeCallable(removeParticipantHandler);
