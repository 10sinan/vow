import { initializeApp } from "firebase-admin/app";

// Pure logic lives in src/domain; triggers, callables and scheduled jobs
// are exported here.
initializeApp();

export { completeProfile } from "./callable/completeProfile";
export { inviteToChallenge, respondToInvite, withdrawChallengeInvite as withdrawInvite } from "./callable/invites";
export { joinChallengeByCode, previewChallenge } from "./callable/joinChallenge";
export { leaveChallenge, removeParticipant } from "./callable/leaveChallenge";
export { publishChallenge, updateChallenge } from "./callable/publishChallenge";
export { dailyChallengeTick } from "./scheduled/dailyChallengeTick";
export { onChallengeStatusChange } from "./triggers/onChallengeStatusChange";
export { onUserCreate } from "./triggers/onUserCreate";
export { onUserDelete } from "./triggers/onUserDelete";
export { onUserUpdate } from "./triggers/onUserUpdate";
