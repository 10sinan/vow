import { isBlockedBetween, requireAuth, requireCaller, usableFriends } from "../data/accounts";
import { inTransaction, loadChallenge, loadOwned, requireAnswerable, requireOpen, saveMembership } from "../data/challengeStore";
import { ChallengeError, ChallengeErrorCode } from "../domain/challengeError";
import { acceptInvite, awaitsModerator, declineInvite, invitePlayer, isMember, withdrawInvite } from "../domain/membership";
import {
  acceptFrom,
  challengeCallable,
  challengeHandler,
  idFrom,
  inviteeIdsFrom,
  roleFrom,
  termsVersionFrom,
} from "./challengeCallable";

export interface InviteResult {
  userId: string;
  /** `null` when the invite is out. */
  error: ChallengeErrorCode | null;
}

/** BR-11. One person who cannot be invited does not stop the others. */
export const inviteToChallengeHandler = challengeHandler(async (db, auth, data, now) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");
  const inviteeIds = inviteeIdsFrom(data);

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await loadOwned(tx, db, challengeId, uid);
    requireOpen(challenge, now);
    const friends = await usableFriends(tx, db, uid, inviteeIds);
    let membership = challenge.membership;
    const results = inviteeIds.map((userId): InviteResult => {
      try {
        const next = invitePlayer(membership, userId);
        if (!friends.has(userId)) return { userId, error: "not-friends" };
        membership = next;
        return { userId, error: null };
      } catch (error) {
        if (error instanceof ChallengeError) return { userId, error: error.code };
        throw error;
      }
    });
    if (membership !== challenge.membership) await saveMembership(tx, db, challenge, membership);
    return { results };
  });
});

export const withdrawInviteHandler = challengeHandler(async (db, auth, data, now) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");
  const inviteeId = idFrom(data, "inviteeId");

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await loadOwned(tx, db, challengeId, uid);
    requireOpen(challenge, now);
    const membership = withdrawInvite(challenge.membership, inviteeId);
    if (membership !== challenge.membership) await saveMembership(tx, db, challenge, membership);
    return {};
  });
});

/** BR-08, BR-09, BR-14, BR-15. */
export const respondToInviteHandler = challengeHandler(async (db, auth, data, now) => {
  const uid = requireAuth(auth);
  const challengeId = idFrom(data, "challengeId");
  const accept = acceptFrom(data);
  const termsVersion = accept ? termsVersionFrom(data) : 0;
  const declined = accept ? null : roleFrom(data);

  return inTransaction(db, async (tx) => {
    await requireCaller(tx, db, uid);
    const challenge = await loadChallenge(tx, db, challengeId);
    const before = challenge?.membership;
    const invite = before?.invites.get(uid);
    if (!challenge || !before || !invite) throw new ChallengeError("invite-not-found");
    // Answers that were already given may be repeated, whatever happened since.
    if (accept && invite.status !== "pending" && isMember(before, uid)) throw new ChallengeError("already-member");
    if (declined && invite.declinedRoles.includes(declined)) return {};
    // A moderator can always say no, or the invite would stay open for good.
    if (accept || !awaitsModerator(before, uid)) requireAnswerable(challenge, uid, now);
    // They were asked something else in the meantime. A new version of the
    // terms is no reason to refuse a "no", a different role is.
    if (declined && invite.status === "pending" && invite.role !== declined) throw new ChallengeError("terms-changed");
    if (accept && (await isBlockedBetween(tx, db, uid, before.ownerId))) {
      throw new ChallengeError("invite-not-found");
    }
    const after = accept ? acceptInvite(before, uid, termsVersion) : declineInvite(before, uid);
    await saveMembership(tx, db, challenge, after);
    return {};
  });
});

export const inviteToChallenge = challengeCallable(inviteToChallengeHandler);
export const withdrawChallengeInvite = challengeCallable(withdrawInviteHandler);
export const respondToInvite = challengeCallable(respondToInviteHandler);
