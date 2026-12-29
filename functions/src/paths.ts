export const userPath = (uid: string) => `users/${uid}`;
export const userPrivatePath = (uid: string) => `users/${uid}/private/data`;
/** Trailing slash: must not match another uid that starts with this one. */
export const avatarPrefix = (uid: string) => `avatars/${uid}/`;
export const usernamePath = (username: string) => `usernames/${username}`;
export const challengePath = (challengeId: string) => `challenges/${challengeId}`;
export const participantPath = (challengeId: string, uid: string) =>
  `challengeParticipants/${challengeId}_${uid}`;
/** Same shape as participants: one invite per person and challenge (BR-11). */
export const invitePath = (challengeId: string, uid: string) => `challengeInvites/${challengeId}_${uid}`;
export const inviteCodePath = (code: string) => `inviteCodes/${code}`;
export const categoryPath = (slug: string) => `challengeCategories/${slug}`;
/** Sorted, like the app and the rules do it (docs/04 §3.14). */
export const friendshipPath = (a: string, b: string) => `friendships/${a < b ? `${a}_${b}` : `${b}_${a}`}`;
/** One check-in per player and day (BR-03). */
export const checkInIdOf = (challengeId: string, uid: string, dayKey: string) => `${challengeId}_${uid}_${dayKey}`;
/** What `checkInIdOf` ends with. */
export const dayKeyOfCheckIn = (checkInId: string) => checkInId.slice(-"yyyyMMdd".length);
/** Challenge IDs are letters and digits only. */
const CHECK_IN_ID = /^([A-Za-z0-9]+)_(.+)_[0-9]{8}$/;
/** `null` if it is no such ID. */
export const uidOfCheckIn = (checkInId: string): string | null => CHECK_IN_ID.exec(checkInId)?.[2] ?? null;
export const checkInPath = (checkInId: string) => `dailyCheckIns/${checkInId}`;
/** One penalty per missed day or rejection, under the ID of the check-in. */
export const penaltyPath = (checkInId: string) => `penalties/${checkInId}`;
export const globalStreakPath = (uid: string) => `streaks/global_${uid}`;
export const userBadgePath = (userBadgeId: string) => `userBadges/${userBadgeId}`;
export const commentPath = (commentId: string) => `comments/${commentId}`;
export const reportPath = (reportId: string) => `reports/${reportId}`;
export const moderationActionPath = (actionId: string) => `moderationActions/${actionId}`;
export const notificationPath = (notificationId: string) => `notifications/${notificationId}`;
export const reviewPath = (reviewId: string) => `checkInReviews/${reviewId}`;
export const proofMediaPath = (mediaId: string) => `proofMedia/${mediaId}`;
/** Trailing slash, as in `avatarPrefix`. */
export const proofPrefix = (challengeId: string, uid: string) => `proofs/${challengeId}/${uid}/`;
export const penaltyPrefix = (challengeId: string, uid: string) => `penalties/${challengeId}/${uid}/`;
export const penaltyFilePath = (challengeId: string, uid: string, penaltyId: string, mediaId: string) =>
  `${penaltyPrefix(challengeId, uid)}${penaltyId}/${mediaId}.jpg`;
export const proofFilePath = (challengeId: string, uid: string, checkInId: string, mediaId: string) =>
  `${proofPrefix(challengeId, uid)}${checkInId}/${mediaId}.jpg`;
/** The folder of one check-in; `null` if it is no such ID. */
export const checkInFilesPrefix = (checkInId: string): string | null => {
  const [, challengeId, uid] = CHECK_IN_ID.exec(checkInId) ?? [];
  return uid === undefined ? null : `${proofPrefix(challengeId, uid)}${checkInId}/`;
};
