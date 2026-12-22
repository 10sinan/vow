import { initializeApp } from "firebase-admin/app";

// Pure logic lives in src/domain; triggers, callables and scheduled jobs
// are exported here.
initializeApp();

export { completeProfile } from "./callable/completeProfile";
export { onUserCreate } from "./triggers/onUserCreate";
export { onUserDelete } from "./triggers/onUserDelete";
