import { requireAuth, requireCaller } from "../data/accounts";
import { inTransaction } from "../data/challengeStore";
import { applyDecision, checkInOf, loadCheckInChallenge } from "../data/checkInStore";
import { loadPlayer } from "../data/standingStore";
import { MODERATOR_DECISIONS, ModeratorDecision, requireCanReview } from "../domain/checkIn";
import { CheckInError } from "../domain/checkInError";
import { checkInPath, reviewPath } from "../paths";
import { idFrom, inputOf } from "./challengeCallable";
import { checkInCallable, checkInHandler, reasonFrom, revisionFrom } from "./checkInCallable";

function decisionFrom(data: unknown): ModeratorDecision {
  const value = inputOf(data).decision;
  const decision = MODERATOR_DECISIONS.find((d) => d === value);
  if (!decision) throw new CheckInError("invalid-content", { field: "decision" });
  return decision;
}

/** BR-09…12. */
export const reviewCheckInHandler = checkInHandler(async ({ db }, auth, data, now) => {
  const uid = requireAuth(auth);
  const checkInId = idFrom(data, "checkInId");
  const revision = revisionFrom(data);
  const decision = decisionFrom(data);
  const isRejection = decision === "reject" || decision === "appeal_reject";
  const given = reasonFrom(data, isRejection);
  const reason = isRejection || decision === "request_more_proof" ? given : null;

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const doc = await tx.get(db.doc(checkInPath(checkInId)));
    if (!doc.exists) throw new CheckInError("check-in-not-found");
    const checkIn = checkInOf(doc);
    const { challenge, me } = await loadCheckInChallenge(tx, db, checkIn.challengeId, uid);
    if (checkIn.lastReviewId !== null) {
      // The answer to a successful call may have been lost. Every decision is
      // made at most once per check-in, so this cannot be a new one, not even
      // if the player has appealed since.
      const last = await tx.get(db.doc(reviewPath(checkIn.lastReviewId)));
      if (last.get("reviewerId") === uid && last.get("decision") === decision) return {};
    }
    requireCanReview(challenge, checkIn, me, decision, revision, now);
    const player = await loadPlayer(tx, db, checkIn.challengeId, checkIn.userId);
    applyDecision(tx, db, player, checkInId, { decision, reviewerId: uid, reason }, now);
    return {};
  });
});

export const reviewCheckIn = checkInCallable(reviewCheckInHandler);
