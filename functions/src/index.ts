import { initializeApp } from "firebase-admin/app";

// Pure logic lives in src/domain; triggers, callables and scheduled jobs
// are exported here.
initializeApp();

export { addExtraProof, appealCheckIn, deleteCheckIn, submitCheckIn, updateCheckIn } from "./callable/checkIns";
export { completeProfile } from "./callable/completeProfile";
export { inviteToChallenge, respondToInvite, withdrawChallengeInvite as withdrawInvite } from "./callable/invites";
export { joinChallengeByCode, previewChallenge } from "./callable/joinChallenge";
export { leaveChallenge, removeParticipant } from "./callable/leaveChallenge";
export { moderate } from "./callable/moderate";
export { resolvePenalty, submitPenaltyProof } from "./callable/penalties";
export { publishChallenge, updateChallenge } from "./callable/publishChallenge";
export { reactToCheckIn } from "./callable/reactToCheckIn";
export { replaceModerator } from "./callable/replaceModerator";
export { reviewCheckIn } from "./callable/reviewCheckIn";
export { setUserRole } from "./callable/setUserRole";
export { dailyChallengeTick } from "./scheduled/dailyChallengeTick";
export { onChallengeStatusChange } from "./triggers/onChallengeStatusChange";
export { onCheckInWrite } from "./triggers/onCheckInWrite";
export { onCommentWrite } from "./triggers/onCommentWrite";
export { onFriendshipWrite } from "./triggers/onFriendshipWrite";
export { onInviteWrite } from "./triggers/onInviteWrite";
export { onModerationActionCreate } from "./triggers/onModerationActionCreate";
export { onPenaltyWrite } from "./triggers/onPenaltyWrite";
export { onReportWrite } from "./triggers/onReportWrite";
export { onStreakWrite } from "./triggers/onStreakWrite";
export { onUserBadgeCreate } from "./triggers/onUserBadgeCreate";
export { onUserCreate } from "./triggers/onUserCreate";
export { onUserDelete } from "./triggers/onUserDelete";
export { onUserUpdate } from "./triggers/onUserUpdate";
