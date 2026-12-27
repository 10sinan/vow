// Runs dailyChallengeTick as if it were the given time. The emulator does not
// run scheduled functions, and the earliest start is tomorrow anyway. Starts
// challenges, settles check-ins and rejections whose time is up by then, closes
// the days that are over and ends finished challenges. A day closes 5 minutes
// after it is over, so use 00:10 of the next day in the challenge's time zone.
//
//   FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run tick -- --at 2027-01-10T21:00:00Z
import { parseArgs } from "node:util";
import { initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { runTick } from "../lib/scheduled/dailyChallengeTick.js";

const { values } = parseArgs({ options: { at: { type: "string" } } });
if (!process.env.FIRESTORE_EMULATOR_HOST) {
  console.error("Set FIRESTORE_EMULATOR_HOST: this script only works with the emulator.");
  process.exit(1);
}
const now = Date.parse(values.at ?? "");
if (Number.isNaN(now)) {
  console.error("Usage: npm run tick -- --at <ISO time>, e.g. 2027-01-10T21:00:00Z");
  process.exit(1);
}
initializeApp({ projectId: "demo-vow" });
console.log(new Date(now).toISOString(), JSON.stringify(await runTick(getFirestore(), now)));
