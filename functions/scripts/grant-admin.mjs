// Makes an existing account an admin (modules/admin BR-04): the first one, or
// one more after the last admin has deleted their account. Afterwards admins
// make each other in the app. The person needs a verified e-mail address and a
// finished profile; their app notices the change by itself.
//
//   FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 \
//     npm run grant-admin -- --uid <uid>
//   npm run grant-admin -- --uid <uid> --project <id>     (a real project)
import { parseArgs } from "node:util";
import { initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { authClaims, grantFirstAdmin } from "../lib/data/adminRole.js";

const { values } = parseArgs({ options: { uid: { type: "string" }, project: { type: "string" } } });
const hosts = [process.env.FIRESTORE_EMULATOR_HOST, process.env.FIREBASE_AUTH_EMULATOR_HOST];
const emulators = hosts.filter(Boolean).length;
const fail = (message) => {
  console.error(message);
  process.exit(1);
};

if (!values.uid) fail("Usage: npm run grant-admin -- --uid <uid> [--project <id>]");
// With only one of them, the role would go to the emulator and the claim to a real project, or the other way round.
if (emulators === 1) fail("Set both FIRESTORE_EMULATOR_HOST and FIREBASE_AUTH_EMULATOR_HOST, or neither.");
if (emulators === 0 && !values.project) {
  fail("Set FIRESTORE_EMULATOR_HOST and FIREBASE_AUTH_EMULATOR_HOST, or name a real project with --project <id>.");
}

const projectId = values.project ?? "demo-vow";
console.log(`Target: ${projectId} (${emulators === 2 ? `emulators at ${hosts.join(", ")}` : "REAL PROJECT"})`);
initializeApp({ projectId });

const REASONS = {
  "target-not-found": "There is no such user.",
  "state-changed": "The account must be active, with a verified e-mail address and a finished profile.",
};
try {
  await grantFirstAdmin(getFirestore(), authClaims, values.uid, Date.now());
  console.log(`${values.uid} is an admin.`);
} catch (error) {
  if (!(error.code in REASONS)) throw error;
  fail(REASONS[error.code]);
}
