import { FieldPath, FieldValue, Timestamp } from "firebase-admin/firestore";
import { requireAuth, requireCaller } from "../data/accounts";
import { inTransaction } from "../data/challengeStore";
import { checkInOf, loadCheckInChallenge } from "../data/checkInStore";
import { CheckInError } from "../domain/checkInError";
import { reactionFrom, requireCanReact } from "../domain/reaction";
import { checkInPath } from "../paths";
import { idFrom, inputOf } from "./challengeCallable";
import { checkInCallable, checkInHandler } from "./checkInCallable";

/**
 * One reaction per person (modules/badges-comments BR-10…12). Writes nothing
 * else: with another `revision` the moderator's decision would be refused.
 */
export const reactToCheckInHandler = checkInHandler(async ({ db }, auth, data, now) => {
  const uid = requireAuth(auth);
  const checkInId = idFrom(data, "checkInId");
  const reaction = reactionFrom(inputOf(data).reaction);

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const doc = await tx.get(db.doc(checkInPath(checkInId)));
    if (!doc.exists) throw new CheckInError("check-in-not-found");
    const { challengeId, userId } = checkInOf(doc);
    const { challenge, me } = await loadCheckInChallenge(tx, db, challengeId, uid);
    requireCanReact(challenge, userId, me);
    const mine = new FieldPath("reactions", uid);
    if ((doc.get(mine) ?? null) === reaction) return {};
    tx.update(doc.ref, mine, reaction ?? FieldValue.delete(), "updatedAt", Timestamp.fromMillis(now));
    return {};
  });
});

export const reactToCheckIn = checkInCallable(reactToCheckInHandler);
