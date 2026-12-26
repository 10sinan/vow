// Backend E2E against the emulators (npm run test:e2e): sign-up →
// onUserCreate → verify link → completeProfile → taken name → delete →
// onUserDelete (documents, friendships, avatar). Then a challenge: draft through
// the real rules → publish → invite → code → start; a check-in from sending to
// the accepted appeal, automatic approval, account deletion. Talks to the
// emulators over REST only.
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const P = "demo-vow";
// `emulators:exec` sets these, except the last one.
const at = (name, port) => `http://${process.env[name] ?? `127.0.0.1:${port}`}`;
const AUTH = at("FIREBASE_AUTH_EMULATOR_HOST", 9099);
const FS = `${at("FIRESTORE_EMULATOR_HOST", 8080)}/v1/projects/${P}/databases/(default)/documents`;
// The bucket the Functions emulator uses by default.
const ST = `${at("FIREBASE_STORAGE_EMULATOR_HOST", 9199)}/v0/b/${P}.appspot.com/o`;
const FN = `${at("FUNCTIONS_EMULATOR_HOST", 5001)}/${P}/europe-west1`;
const owner = { Authorization: "Bearer owner" };
const log = (...a) => console.log("•", ...a);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let failures = 0;
const check = (cond, msg) => { console.log(cond ? "  ✓" : "  ✗", msg); if (!cond) failures++; };

async function idt(path, body, headers = {}) {
  const r = await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/${path}?key=fake`, {
    method: "POST", headers: { "content-type": "application/json", ...headers }, body: JSON.stringify(body),
  });
  return r.json();
}
async function doc(path) {
  const r = await fetch(`${FS}/${path}`, { headers: owner });
  return r.status === 200 ? r.json() : null;
}
async function waitFor(fn, label, ms = 15000) {
  const end = Date.now() + ms;
  while (Date.now() < end) { const v = await fn(); if (v) return v; await sleep(250); }
  throw new Error(`timeout: ${label}`);
}
async function call(name, idToken, data) {
  const r = await fetch(`${FN}/${name}`, {
    method: "POST",
    headers: { "content-type": "application/json", ...(idToken ? { Authorization: `Bearer ${idToken}` } : {}) },
    body: JSON.stringify({ data }),
  });
  return { status: r.status, body: await r.json() };
}
async function signUp(email) {
  const s = await idt("accounts:signUp", { email, password: "secret123", returnSecureToken: true });
  if (!s.localId) throw new Error(JSON.stringify(s));
  return s;
}
async function verify(email, idToken) {
  await idt("accounts:sendOobCode", { requestType: "VERIFY_EMAIL", idToken });
  const codes = await (await fetch(`${AUTH}/emulator/v1/projects/${P}/oobCodes`)).json();
  const link = codes.oobCodes.filter((c) => c.email === email && c.requestType === "VERIFY_EMAIL").pop().oobLink;
  await fetch(link);
  const s = await idt("accounts:signInWithPassword", { email, password: "secret123", returnSecureToken: true });
  return s.idToken;
}

log("1) sign up a@x.co");
const a = await signUp("a@x.co");
const userDoc = await waitFor(() => doc(`users/${a.localId}`), "users doc");
check(userDoc.fields.username.nullValue === null, "onUserCreate wrote users/{uid} with username null");
check(userDoc.fields.status.stringValue === "active", "status active");
const priv = await doc(`users/${a.localId}/private/data`);
check(priv?.fields.email.stringValue === "a@x.co", "private/data holds the e-mail");

log("2) completeProfile before verifying");
let r = await call("completeProfile", a.idToken, { username: "ayse", displayName: "Ayşe", timezone: "Europe/Istanbul" });
check(r.body.error?.status === "FAILED_PRECONDITION" && r.body.error?.message === "email-not-verified", `rejected: ${JSON.stringify(r.body.error)}`);

log("3) open the verification link from the emulator, sign in again");
const aToken = await verify("a@x.co", a.idToken);

log("4) completeProfile");
r = await call("completeProfile", aToken, { username: "Ayse", displayName: "Ayşe", timezone: "Europe/Istanbul" });
check(r.status === 200 && r.body.result?.username === "ayse", `ok: ${JSON.stringify(r.body)}`);
const done = await doc(`users/${a.localId}`);
check(done.fields.username.stringValue === "ayse", "username stored");
check((await doc("usernames/ayse"))?.fields.uid.stringValue === a.localId, "usernames/ayse claimed");

log("5) second call is refused");
r = await call("completeProfile", aToken, { username: "other", displayName: "x", timezone: "UTC" });
check(r.body.error?.message === "profile-already-completed", JSON.stringify(r.body.error));

log("6) another user picks the same name");
const b = await signUp("b@x.co");
await waitFor(() => doc(`users/${b.localId}`), "users doc b");
const bToken = await verify("b@x.co", b.idToken);
r = await call("completeProfile", bToken, { username: "ayse", displayName: "B", timezone: "UTC" });
check(r.body.error?.status === "ALREADY_EXISTS", JSON.stringify(r.body.error));

log("7) unauthenticated call");
r = await call("completeProfile", null, { username: "zzz", displayName: "x", timezone: "UTC" });
check(r.body.error?.status === "UNAUTHENTICATED", JSON.stringify(r.body.error));

log("8) avatar and friendship of a@x.co");
const [first, second] = [a.localId, b.localId].sort();
const friendship = `friendships/${first}_${second}`;
const str = (v) => ({ stringValue: v });
await fetch(`${FS}/${friendship}`, {
  method: "PATCH",
  headers: { ...owner, "content-type": "application/json" },
  body: JSON.stringify({ fields: { userIds: { arrayValue: { values: [str(first), str(second)] } }, status: str("accepted") } }),
});
check(!!(await doc(friendship)), "friendship seeded");
const avatarUrl = `${ST}/${encodeURIComponent(`avatars/${a.localId}/avatar.jpg`)}`;
const up = await fetch(`${ST}?name=${encodeURIComponent(`avatars/${a.localId}/avatar.jpg`)}`, {
  method: "POST",
  headers: { Authorization: `Firebase ${aToken}`, "content-type": "image/jpeg" },
  body: "jpg",
});
check(up.status === 200, `avatar uploaded through the rules: ${up.status}`);
check((await fetch(avatarUrl, { headers: owner })).status === 200, "avatar is there");

log("9) delete a@x.co → onUserDelete");
await idt("accounts:delete", { idToken: aToken });
await waitFor(async () => !(await doc(`users/${a.localId}`)), "users doc deleted");
check(!(await doc(`users/${a.localId}/private/data`)), "private/data deleted");
check(!(await doc("usernames/ayse")), "usernames/ayse released");
await waitFor(async () => !(await doc(friendship)), "friendship deleted");
await waitFor(async () => (await fetch(avatarUrl, { headers: owner })).status === 404, "avatar deleted");
check(true, "friendship and avatar deleted");

// ---- Challenge ------------------------------------------------------------
const script = (name, ...args) =>
  execFileSync(process.execPath, [fileURLToPath(new URL(name, import.meta.url)), ...args], { encoding: "utf8" });

/** A verified account with a finished profile. */
async function member(name) {
  const email = `${name}@x.co`;
  const s = await signUp(email);
  await waitFor(() => doc(`users/${s.localId}`), `users doc ${name}`);
  const token = await verify(email, s.idToken);
  const done = await call("completeProfile", token, { username: name, displayName: name, timezone: "Europe/Istanbul" });
  if (done.status !== 200) throw new Error(JSON.stringify(done.body));
  return { uid: s.localId, token };
}
const value = (v) => {
  if (v === null) return { nullValue: null };
  if (v instanceof Date) return { timestampValue: v.toISOString() };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(value) } };
  if (typeof v === "object") return { mapValue: { fields: fields(v) } };
  if (typeof v === "number") return { integerValue: String(v) };
  return typeof v === "boolean" ? { booleanValue: v } : { stringValue: v };
};
const fields = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, value(v)]));
/** Creates or changes a document as the user, with server timestamps. */
async function write(token, path, data, stamps, mask) {
  const r = await fetch(`${FS}:commit`, {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "content-type": "application/json" },
    body: JSON.stringify({
      writes: [{
        update: { name: `projects/${P}/databases/(default)/documents/${path}`, fields: fields(data) },
        ...(mask ? { updateMask: { fieldPaths: mask } } : { currentDocument: { exists: false } }),
        updateTransforms: stamps.map((fieldPath) => ({ fieldPath, setToServerValue: "REQUEST_TIME" })),
      }],
    }),
  });
  return r.status;
}
const text = async (path, field) => (await doc(path))?.fields[field]?.stringValue;

log("10) starter categories");
script("./seed-categories.mjs");
check(script("./seed-categories.mjs").includes("= other (already there)"), "seeding twice keeps what is there");

log("11) olga writes a draft through the rules and publishes it");
const [olga, pia, sam] = [await member("olga"), await member("pia"), await member("sam")];
const pair = [olga.uid, pia.uid].sort();
await fetch(`${FS}/friendships/${pair.join("_")}`, {
  method: "PATCH",
  headers: { ...owner, "content-type": "application/json" },
  body: JSON.stringify({ fields: fields({ userIds: pair, status: "accepted" }) }),
});
// Istanbul has no clock changes: a day starts at 21:00 UTC the day before.
const DAY = 86_400_000;
const start = new Date(Math.floor((Date.now() + 3 * 3_600_000) / DAY) * DAY + 2 * DAY - 3 * 3_600_000);
const draft = {
  title: "E2E duel", description: null, categoryId: "fitness",
  categorySnapshot: { name: { tr: "Spor", en: "Fitness" }, icon: "fitness_center" },
  rules: "Show it", ownerId: olga.uid, moderatorId: pia.uid, moderatorAccepted: false, allowModeratorAsPlayer: true,
  status: "draft", startDate: start, endDate: new Date(+start + 7 * DAY), timezone: "Europe/Istanbul",
  frequency: { type: "weekly", timesPerWeek: 3 }, checkInWindow: { startMinute: 300, endMinute: 1439 },
  proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
  penaltyRule: { type: "social", points: 0, socialText: "Coffee", escalation: false },
  scoring: { approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 }, maxParticipants: 5, visibility: "private",
};
const cid = "e2echallenge";
check((await write(olga.token, `challenges/${cid}`, draft, ["createdAt", "updatedAt"])) === 200, "draft accepted by the rules");
r = await call("publishChallenge", olga.token, { challengeId: cid, inviteeIds: [] });
const code = r.body.result?.inviteCode;
check(/^[A-HJ-NP-Z2-9]{6}$/.test(code), `published: ${JSON.stringify(r.body)}`);
check((await write(olga.token, `challenges/${cid}`, { title: "Changed" }, ["updatedAt"], ["title"])) === 403, "closed to the client now");

log("12) pia accepts to moderate and play, sam joins with the code");
r = await call("previewChallenge", pia.token, { challengeId: cid });
check(r.body.result?.inviteRole === "moderator" && r.body.result?.startMs === +start, "pia previews the invite");
r = await call("respondToInvite", pia.token, { challengeId: cid, accept: true, termsVersion: 1 });
check(r.status === 200, `accepted: ${JSON.stringify(r.body)}`);
r = await call("joinChallengeByCode", sam.token, { code: "ZZZZZZ", termsVersion: 1 });
check(r.body.error?.message === "invalid-code", `wrong code: ${JSON.stringify(r.body.error)}`);
r = await call("joinChallengeByCode", sam.token, { code: code.toLowerCase(), termsVersion: 1 });
check(r.body.result?.challengeId === cid, `joined: ${JSON.stringify(r.body)}`);
r = await call("joinChallengeByCode", sam.token, { code, termsVersion: 1 });
check(r.body.error?.details?.challengeId === cid, `twice: ${JSON.stringify(r.body.error)}`);
check((await doc(`challenges/${cid}`)).fields.participantCount.integerValue === "3", "3 players");

log("13) sam changes the name → onUserUpdate");
await write(sam.token, `users/${sam.uid}`, { displayName: "Samuel" }, [], ["displayName"]);
const samRecord = `challengeParticipants/${cid}_${sam.uid}`;
await waitFor(
  async () => (await doc(samRecord)).fields.userSnapshot.mapValue.fields.displayName.stringValue === "Samuel",
  "userSnapshot updated",
);
check(true, "participant record follows the profile");

log("14) the first day begins → active, code released");
check(script("./run-tick.mjs", "--at", new Date(+start - 1).toISOString()).includes('"started":[]'), "not a moment too early");
check(script("./run-tick.mjs", "--at", start.toISOString()).includes(`"started":["${cid}"]`), "started");
check((await text(`challenges/${cid}`, "status")) === "active", "status active");
await waitFor(async () => !(await doc(`inviteCodes/${code}`)), "code released");
check(true, "onChallengeStatusChange released the code");

log("15) a challenge that starts today: send, more proof, reject, appeal, accept");
const today = "e2etoday";
const [own, mod, ned] = [olga, pia, sam];
await write(own.token, `challenges/${today}`, {
  ...draft, title: "E2E today", moderatorId: mod.uid, allowModeratorAsPlayer: false,
  frequency: { type: "daily" }, checkInWindow: { startMinute: 0, endMinute: 1439 },
}, ["createdAt", "updatedAt"]);
r = await call("publishChallenge", own.token, { challengeId: today, inviteeIds: [] });
const todayCode = r.body.result?.inviteCode;
await call("respondToInvite", mod.token, { challengeId: today, accept: true, termsVersion: 1 });
let refused = "";
try { script("./start-now.mjs", "--challenge", today); } catch (error) { refused = String(error.stderr); }
check(refused.includes("not_enough_players"), "start-now does not cancel a challenge that is not ready");
await call("joinChallengeByCode", ned.token, { code: todayCode, termsVersion: 1 });
check(script("./start-now.mjs", "--challenge", today).includes("started"), "start-now starts it today");
const span = (await doc(`challenges/${today}`)).fields;
check(new Date(span.endDate.timestampValue) - new Date(span.startDate.timestampValue) === 7 * DAY, "and keeps its 7 days");

const dayKey = new Date(Date.now() + 3 * 3_600_000).toISOString().slice(0, 10).replaceAll("-", "");
const fileUrl = (path) => `${ST}/${encodeURIComponent(path)}`;
/** Uploads a photo through the rules and returns what the callables take. */
async function photo(who, name) {
  const mediaId = name.padEnd(16, "0");
  const path = `proofs/${today}/${who.uid}/${today}_${who.uid}_${dayKey}/${mediaId}.jpg`;
  const sent = await fetch(`${ST}?name=${encodeURIComponent(path)}`, {
    method: "POST", headers: { Authorization: `Firebase ${who.token}`, "content-type": "image/jpeg" }, body: "jpg",
  });
  if (sent.status !== 200) throw new Error(`upload: ${sent.status}`);
  return { path, input: { mediaId, width: 3, height: 4, source: "camera" } };
}
const checkInId = `${today}_${ned.uid}_${dayKey}`;
const revision = () => text(`dailyCheckIns/${checkInId}`, "revision");
const statusOf = (id = checkInId) => text(`dailyCheckIns/${id}`, "status");
const review = async (decision, reason) =>
  call("reviewCheckIn", mod.token, { checkInId, revision: await revision(), decision, reason });

const proof = await photo(ned, "first");
r = await call("submitCheckIn", ned.token, { challengeId: today, dayKey, note: "done", photos: [proof.input] });
check(r.body.result?.checkInId === checkInId, `sent: ${JSON.stringify(r.body)}`);
check((await write(ned.token, `dailyCheckIns/${checkInId}`, { status: "approved" }, ["updatedAt"], ["status"])) === 403, "closed to the client");
const seen = await fetch(`${fileUrl(proof.path)}?alt=media`, { headers: { Authorization: `Firebase ${mod.token}` } });
check(seen.status === 200, "the moderator sees the photo");
await review("request_more_proof");
check((await statusOf()) === "needs_more_proof", "more proof requested");
const more = await photo(ned, "more");
await call("addExtraProof", ned.token, { checkInId, photos: [more.input] });
check((await statusOf()) === "pending_review", "extra proof added");
await review("reject", "The photo is not readable");
check((await statusOf()) === "rejected", "rejected");
await call("appealCheckIn", ned.token, { checkInId, reason: "Look at the second photo" });
r = await review("reject", "The photo is not readable");
check((await statusOf()) === "appealed", "appealed, and the old rejection does not count twice");
await review("appeal_approve");
check((await statusOf()) === "approved", "appeal accepted");

log("16) nobody decides for 48 hours");
const own1 = await photo(own, "olga");
r = await call("submitCheckIn", own.token, { challengeId: today, dayKey, note: null, photos: [own1.input] });
const ownId = r.body.result?.checkInId;
const inHours = (h) => new Date(Date.now() + h * 3_600_000).toISOString();
check(script("./run-tick.mjs", "--at", inHours(47)).includes('"autoApproved":[]'), "not after 47 hours");
check(script("./run-tick.mjs", "--at", inHours(48.1)).includes(ownId), "after 48 hours");
check((await statusOf(ownId)) === "auto_approved", "approved automatically");

log("17) sam and olga delete their accounts");
await idt("accounts:delete", { idToken: sam.token });
await waitFor(async () => (await text(samRecord, "status")) === "left", "sam left");
check((await doc(samRecord)).fields.userSnapshot.mapValue.fields.displayName.stringValue === "", "record is anonymous");
await idt("accounts:delete", { idToken: olga.token });
await waitFor(async () => (await text(`challengeParticipants/${cid}_${olga.uid}`, "status")) === "left", "olga left");
check((await text(`challenges/${cid}`, "status")) === "active", "the challenge goes on");
await waitFor(async () => !(await doc(`challengeInvites/${cid}_${pia.uid}`)), "invite deleted");
check((await doc(`challenges/${cid}`)).fields.participantCount.integerValue === "1", "1 player left");

await waitFor(async () => (await fetch(fileUrl(proof.path), { headers: owner })).status === 404, "photos deleted");
await waitFor(async () => (await fetch(fileUrl(own1.path), { headers: owner })).status === 404, "photos deleted");
await waitFor(async () => !(await doc(`proofMedia/${more.input.mediaId}`)), "photo records deleted");
await waitFor(async () => (await text(`dailyCheckIns/${checkInId}`, "note")) === undefined, "note deleted");
check((await statusOf()) === "approved", "the result stays without note and photos");

console.log(failures ? `\n${failures} check(s) failed` : "\nall backend E2E checks passed");
process.exit(failures ? 1 : 0);
