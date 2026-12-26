import { requireAuth, requireCaller, usableFriends } from "../data/accounts";
import { inTransaction, isRunning, loadOwned, saveMembership } from "../data/challengeStore";
import { ChallengeError } from "../domain/challengeError";
import { replaceModerator as withModerator } from "../domain/membership";
import { challengeCallable, challengeHandler, idFrom } from "./challengeCallable";

/** Modules/checkins-review BR-17: the running challenge lost its moderator. */
export const replaceModeratorHandler = challengeHandler(async (db, auth, data, now) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");
  const moderatorId = idFrom(data, "moderatorId");

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await loadOwned(tx, db, challengeId, uid);
    if (!isRunning(challenge, now)) throw new ChallengeError("challenge-not-open");
    const membership = withModerator(challenge.membership, moderatorId);
    const friends = await usableFriends(tx, db, uid, [moderatorId]);
    if (!friends.has(moderatorId)) throw new ChallengeError("not-friends", { userId: moderatorId });
    await saveMembership(tx, db, challenge, membership);
    return {};
  });
});

export const replaceModerator = challengeCallable(replaceModeratorHandler);
