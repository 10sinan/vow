// Starts a published challenge today instead of on its first day, so that
// check-ins can be tried out without waiting. Keeps the number of days. Only
// for the emulator: there is no option to reach a real project.
//
//   FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run start-now -- --challenge <id>
//
// Without --challenge it lists the challenges that wait for their start.
import { parseArgs } from "node:util";
import { initializeApp } from "firebase-admin/app";
import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { inTransaction, loadChallenge } from "../lib/data/challengeStore.js";
import { addDays, dayCount, dayKeyOf, startOfDay } from "../lib/domain/calendar.js";
import { daysOf } from "../lib/domain/challengeSettings.js";
import { memberIdsOf, startBlocker } from "../lib/domain/membership.js";
import { startOrCancel } from "../lib/scheduled/dailyChallengeTick.js";

const fail = (message) => {
  console.error(message);
  process.exit(1);
};

const { values } = parseArgs({ options: { challenge: { type: "string" } } });
if (!process.env.FIRESTORE_EMULATOR_HOST) {
  fail("Set FIRESTORE_EMULATOR_HOST: this script only works with the emulator.");
}
initializeApp({ projectId: "demo-vow" });
const db = getFirestore();

const id = values.challenge;
if (!id) {
  const waiting = await db.collection("challenges").where("status", "==", "pending").get();
  waiting.docs.forEach((d) => console.log(`${d.id}  ${d.get("title")}`));
  fail(waiting.empty ? "No published challenge is waiting." : "Usage: npm run start-now -- --challenge <id>");
}

const now = Date.now();
const problem = await inTransaction(db, async (tx) => {
  const challenge = await loadChallenge(tx, db, id);
  if (challenge?.status !== "pending") return `not a published challenge: ${challenge?.status ?? "missing"}`;
  // The scheduler would cancel it for good.
  const m = challenge.membership;
  const users = await tx.getAll(...[m.moderatorId, ...memberIdsOf(m)].map((uid) => db.doc(`users/${uid}`)));
  const active = new Set(users.filter((u) => u.get("status") === "active").map((u) => u.id));
  const blocker = startBlocker(m, (uid) => active.has(uid));
  if (blocker) return `cannot start yet: ${blocker}`;

  const timezone = challenge.data.get("timezone");
  const { firstDay, lastDay } = daysOf(challenge.startMs, challenge.endMs, timezone);
  const today = dayKeyOf(now, timezone);
  tx.update(challenge.data.ref, {
    startDate: Timestamp.fromMillis(startOfDay(today, timezone)),
    endDate: Timestamp.fromMillis(startOfDay(addDays(today, dayCount(firstDay, lastDay)), timezone)),
  });
  return null;
});
if (problem) fail(problem);
console.log(`${id}: ${await startOrCancel(db, id, now)}`);
