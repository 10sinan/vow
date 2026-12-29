// Backend E2E against the emulators (npm run test:e2e): sign-up →
// onUserCreate → verify link → completeProfile → taken name → delete →
// onUserDelete (documents, friendships, avatar). Then a challenge: draft through
// the real rules → publish → invite → code → start; a check-in from sending to
// the accepted appeal, automatic approval, account deletion. Then points to the
// end: a missed day, the penalty and its proof, completion, winner and stats.
// On the way comments, reactions, the badges of the finished challenge and the
// notifications of all of it. In the end an admin decides about a report, a
// check-in, a profile and accounts.
// Talks to the emulators over REST only.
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

/** Waits for a notification, of the given type and with these `params`. */
async function notified(id, type, params = {}) {
  const wanted = Object.entries(params);
  await waitFor(async () => {
    const stored = (await doc(`notifications/${id}`))?.fields;
    const of = stored?.params.mapValue.fields ?? {};
    return stored?.type.stringValue === type && wanted.every(([k, v]) => JSON.stringify(of[k]) === JSON.stringify(value(v)));
  }, `notification ${id}: ${type} ${JSON.stringify(params)}`);
  check(true, `notified: ${id} ${JSON.stringify(params)}`);
}
async function notNotified(id) {
  await waitFor(async () => !(await doc(`notifications/${id}`)), `no notification ${id}`);
  check(true, `not (any more): ${id}`);
}
async function notificationsOf(who) {
  const r = await fetch(`${FS}:runQuery`, {
    method: "POST",
    headers: { ...owner, "content-type": "application/json" },
    body: JSON.stringify({ structuredQuery: {
      from: [{ collectionId: "notifications" }],
      where: { fieldFilter: { field: { fieldPath: "userId" }, op: "EQUAL", value: value(who.uid) } },
    } }),
  });
  return (await r.json()).filter((row) => row.document).map((row) => row.document.name.split("/").pop());
}

log("10) starter categories and badges");
script("./seed-categories.mjs");
check(script("./seed-categories.mjs").includes("= other (already there)"), "seeding twice keeps what is there");
script("./seed-badges.mjs");
check(script("./seed-badges.mjs").includes("= champion (already there)"), "the same for badges");

log("11) olga writes a draft through the rules and publishes it");
const [olga, pia, sam] = [await member("olga"), await member("pia"), await member("sam")];
const pair = [olga.uid, pia.uid].sort();
await fetch(`${FS}/friendships/${pair.join("_")}`, {
  method: "PATCH",
  headers: { ...owner, "content-type": "application/json" },
  body: JSON.stringify({ fields: fields({ userIds: pair, status: "accepted" }) }),
});
// sam asks olga, takes it back and asks again; olga accepts.
const request = `friendships/${[olga.uid, sam.uid].sort().join("_")}`;
const ask = () => write(sam.token, request, {
  userIds: [olga.uid, sam.uid].sort(), requesterId: sam.uid, addresseeId: olga.uid, status: "pending",
}, ["createdAt", "updatedAt"]);
const asked = `friend_request_${olga.uid}_${sam.uid}`;
check((await ask()) === 200, "asked through the rules");
await notified(asked, "friend_request");
await fetch(`${FS}/${request}`, { method: "DELETE", headers: { Authorization: `Bearer ${sam.token}` } });
await notNotified(asked);
await ask();
await notified(asked, "friend_request");
check((await write(olga.token, `notifications/${asked}`, { isRead: true }, ["updatedAt"], ["isRead"])) === 200, "read through the rules");
await write(olga.token, request, { status: "accepted" }, ["respondedAt", "updatedAt"], ["status"]);
await notNotified(asked);
await notified(`friend_accepted_${sam.uid}_${olga.uid}`, "friend_accepted");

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
await notified(`invite_${cid}_${pia.uid}`, "moderator_invite", { challengeTitle: "E2E duel" });
r = await call("previewChallenge", pia.token, { challengeId: cid });
check(r.body.result?.inviteRole === "moderator" && r.body.result?.startMs === +start, "pia previews the invite");
r = await call("respondToInvite", pia.token, { challengeId: cid, accept: true, termsVersion: 1 });
check(r.status === 200, `accepted: ${JSON.stringify(r.body)}`);
await notNotified(`invite_${cid}_${pia.uid}`);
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
for (const who of [olga, pia, sam]) await notified(`challenge_started_${cid}_${who.uid}`, "challenge_started", { challengeTitle: "E2E duel" });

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

/** Comments through the rules, as the app does. */
let comments = 0;
async function comment(who, name, challengeId, id, displayName = name) {
  const path = `comments/e2e${++comments}`;
  const status = await write(who.token, path, {
    challengeId, checkInId: id, authorId: who.uid, text: "Well done", status: "visible",
    authorSnapshot: { username: name, displayName, photoUrl: null },
  }, ["createdAt", "updatedAt"]);
  return { path, status };
}
const countOf = async (id) => Number((await doc(`dailyCheckIns/${id}`))?.fields.commentCount?.integerValue ?? 0);

const draftProof = await photo(ned, "zero");
await call("submitCheckIn", ned.token, { challengeId: today, dayKey, note: null, photos: [draftProof.input] });
const early = await comment(mod, "pia", today, checkInId);
check(early.status === 200, `commented through the rules: ${early.status}`);
await waitFor(async () => (await countOf(checkInId)) === 1, "comment counted");
r = await call("reactToCheckIn", mod.token, { checkInId, reaction: "fire" });
check(r.status === 200, `reacted: ${JSON.stringify(r.body)}`);
// Comments keep coming in until it is gone.
const racing = [];
let isGone = false;
const deleting = call("deleteCheckIn", ned.token, { checkInId, revision: await revision() }).finally(() => { isGone = true; });
while (!isGone && racing.length < 100) {
  racing.push(comment(mod, "pia", today, checkInId));
  await sleep(40);
}
r = await deleting;
racing.push(comment(mod, "pia", today, checkInId));
const fates = {};
for (const { path, status } of await Promise.all(racing)) {
  const fate = status === 200 ? await text(path, "status") : `refused ${status}`;
  fates[fate] = (fates[fate] ?? 0) + 1;
}
check(fates.deleted > 0 && fates["refused 403"] > 0 && !fates.visible, `comments sent meanwhile do not survive: ${JSON.stringify(fates)}`);
check(r.status === 200 && (await text(early.path, "status")) === "deleted", "deleting the check-in removes its comment");

const proof = await photo(ned, "first");
r = await call("submitCheckIn", ned.token, { challengeId: today, dayKey, note: "done", photos: [proof.input] });
check(r.body.result?.checkInId === checkInId, `sent: ${JSON.stringify(r.body)}`);
const fresh = (await doc(`dailyCheckIns/${checkInId}`)).fields;
check(!fresh.reactions && !fresh.commentCount, "the next one of the same day starts without comments and reactions");
check((await write(ned.token, `dailyCheckIns/${checkInId}`, { status: "approved" }, ["updatedAt"], ["status"])) === 403, "closed to the client");
const seen = await fetch(`${fileUrl(proof.path)}?alt=media`, { headers: { Authorization: `Firebase ${mod.token}` } });
check(seen.status === 200, "the moderator sees the photo");
const queued = `review_pending_${today}_${mod.uid}`;
const decided = `decision_${checkInId}`;
await notified(queued, "review_pending", { count: 1 });
await review("request_more_proof");
check((await statusOf()) === "needs_more_proof", "more proof requested");
await notNotified(queued);
await notified(decided, "more_proof_requested", { dayKey });
const more = await photo(ned, "more");
await call("addExtraProof", ned.token, { checkInId, photos: [more.input] });
check((await statusOf()) === "pending_review", "extra proof added");
await notNotified(decided);
await notified(queued, "review_pending", { count: 1 });
await review("reject", "The photo is not readable");
check((await statusOf()) === "rejected", "rejected");
await call("appealCheckIn", ned.token, { checkInId, reason: "Look at the second photo" });
r = await review("reject", "The photo is not readable");
check((await statusOf()) === "appealed", "appealed, and the old rejection does not count twice");
await review("appeal_approve");
check((await statusOf()) === "approved", "appeal accepted");
await notNotified(queued);
await notified(decided, "checkin_approved", { decision: "appeal_approve" });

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
for (const who of [sam, olga]) await waitFor(async () => (await notificationsOf(who)).length === 0, "notifications deleted");
check((await notificationsOf(pia)).length > 0, "their notifications are gone, pia's stay");
check((await doc(`challenges/${cid}`)).fields.participantCount.integerValue === "1", "1 player left");

await waitFor(async () => (await fetch(fileUrl(proof.path), { headers: owner })).status === 404, "photos deleted");
await waitFor(async () => (await fetch(fileUrl(own1.path), { headers: owner })).status === 404, "photos deleted");
await waitFor(async () => !(await doc(`proofMedia/${more.input.mediaId}`)), "photo records deleted");
await waitFor(async () => (await text(`dailyCheckIns/${checkInId}`, "note")) === undefined, "note deleted");
check((await statusOf()) === "approved", "the result stays without note and photos");

// ---- Score, penalty, completion --------------------------------------------
log("18) a duel of 3 days: an approval is worth points");
const [ada, ben, hal] = [await member("ada"), await member("ben"), await member("hal")];
const duel = "e2escore";
// A moderator is chosen among friends.
const friends = [ada.uid, hal.uid].sort();
await fetch(`${FS}/friendships/${friends.join("_")}`, {
  method: "PATCH",
  headers: { ...owner, "content-type": "application/json" },
  body: JSON.stringify({ fields: fields({ userIds: friends, status: "accepted" }) }),
});
await write(ada.token, `challenges/${duel}`, {
  ...draft, title: "E2E score", ownerId: ada.uid, moderatorId: hal.uid, allowModeratorAsPlayer: false,
  endDate: new Date(+start + 3 * DAY), frequency: { type: "daily" },
  checkInWindow: { startMinute: 0, endMinute: 1439 },
  penaltyRule: { type: "both", points: 5, socialText: "Coffee", escalation: false },
}, ["createdAt", "updatedAt"]);
r = await call("publishChallenge", ada.token, { challengeId: duel, inviteeIds: [] });
const duelCode = r.body.result?.inviteCode;
check(!!duelCode, `published: ${JSON.stringify(r.body)}`);
await call("respondToInvite", hal.token, { challengeId: duel, accept: true, termsVersion: 1 });
await call("joinChallengeByCode", ben.token, { code: duelCode, termsVersion: 1 });
check(script("./start-now.mjs", "--challenge", duel).includes("started"), "started today");

const number = async (path, field) => Number((await doc(path))?.fields[field]?.integerValue);
const recordOf = (who) => `challengeParticipants/${duel}_${who.uid}`;
const duelDoc = (await doc(`challenges/${duel}`)).fields;
const firstDay = +new Date(duelDoc.startDate.timestampValue);
/** Shortly after midnight in the challenge's time zone, `days` days after the first one began. */
const after = (days) => new Date(firstDay + days * DAY + 10 * 60_000).toISOString();
const dayOf = (offset) => new Date(firstDay + offset * DAY + 3 * 3_600_000).toISOString().slice(0, 10).replaceAll("-", "");
const idOf = (who, offset) => `${duel}_${who.uid}_${dayOf(offset)}`;

async function upload(who, path) {
  const sent = await fetch(`${ST}?name=${encodeURIComponent(path)}`, {
    method: "POST", headers: { Authorization: `Firebase ${who.token}`, "content-type": "image/jpeg" }, body: "jpg",
  });
  return sent.status;
}
for (const who of [ada, ben]) {
  const mediaId = `${who === ada ? "ada" : "ben"}day1`.padEnd(16, "0");
  await upload(who, `proofs/${duel}/${who.uid}/${idOf(who, 0)}/${mediaId}.jpg`);
  r = await call("submitCheckIn", who.token, {
    challengeId: duel, dayKey: dayOf(0), note: null, photos: [{ mediaId, width: 3, height: 4, source: "camera" }],
  });
  check(r.body.result?.checkInId === idOf(who, 0), `sent: ${JSON.stringify(r.body)}`);
  const decision = who === ada ? "approve" : "reject";
  const seenRevision = await text(`dailyCheckIns/${idOf(who, 0)}`, "revision");
  if (who === ada) {
    // What happens below the photo does not stand in the way of the decision.
    check((await comment(ben, "ben", duel, idOf(ada, 0))).status === 200, "ben comments");
    await waitFor(async () => (await countOf(idOf(ada, 0))) === 1, "ben's comment counted");
    const rude = (await comment(ben, "ben", duel, idOf(ada, 0))).path;
    await notified(`comment_${rude.split("/")[1]}`, "comment", { challengeTitle: "E2E score" });
    const hiding = await write(hal.token, rude, { status: "hidden", hiddenBy: hal.uid }, ["updatedAt"], ["status", "hiddenBy"]);
    check(hiding === 200, `hal hides a comment: ${hiding}`);
    await notNotified(`comment_${rude.split("/")[1]}`);
    r = await call("reactToCheckIn", ben.token, { checkInId: idOf(ada, 0), reaction: "clap" });
    check(r.status === 200, `ben reacts: ${JSON.stringify(r.body)}`);
    r = await call("reactToCheckIn", ada.token, { checkInId: idOf(ada, 0), reaction: "clap" });
    check(r.body.error?.message === "not-allowed", "nobody reacts to their own");
  }
  r = await call("reviewCheckIn", hal.token, {
    checkInId: idOf(who, 0), revision: seenRevision, decision, reason: "The photo is not readable",
  });
  check(r.status === 200, `${decision}: ${JSON.stringify(r.body)}`);
}
check((await number(recordOf(ada), "score")) === 11, "approved: 10 and 1 for the streak");
check((await number(recordOf(ben), "score")) === 0, "a rejection that can be appealed is worth nothing yet");
check((await number(`streaks/global_${ada.uid}`, "current")) === 1, "global streak 1");

log("19) the second day stays empty → missed, penalty");
const ticked = script("./run-tick.mjs", "--at", after(2));
check(ticked.includes(idOf(ada, 1)) && ticked.includes(idOf(ben, 0)), "day closed, rejection final");
check((await text(`dailyCheckIns/${idOf(ada, 1)}`, "status")) === "missed", "missed");
check((await text(`penalties/${idOf(ada, 1)}`, "status")) === "pending", "a penalty waits for the task");
await notified(`penalty_${idOf(ada, 1)}`, "penalty_created", { dayKey: dayOf(1), points: 5, hasTask: true });
check((await number(recordOf(ada), "score")) === 1, "ada: 11 - 5 - 5");
check((await number(recordOf(ben), "score")) === -20, "ben: a rejected and a missed day");

log("20) penalty proof → completed");
const task = idOf(ada, 1);
const taskMedia = "adatask".padEnd(16, "0");
const taskFile = `penalties/${duel}/${ada.uid}/${task}/${taskMedia}.jpg`;
check((await upload(ada, taskFile)) === 200, "uploaded through the rules");
check((await write(ada.token, `penalties/${task}`, { status: "completed" }, ["updatedAt"], ["status"])) === 403, "closed to the client");
r = await call("submitPenaltyProof", ada.token, {
  penaltyId: task, photos: [{ mediaId: taskMedia, width: 3, height: 4, source: "gallery" }],
});
check(r.status === 200 && (await text(`penalties/${task}`, "status")) === "proof_submitted", `proof: ${JSON.stringify(r.body)}`);
r = await call("resolvePenalty", ada.token, { penaltyId: task, decision: "complete" });
check(r.body.error?.message === "not-allowed", "not by oneself");
r = await call("resolvePenalty", hal.token, { penaltyId: task, decision: "complete" });
check(r.status === 200 && (await text(`penalties/${task}`, "status")) === "completed", `completed: ${JSON.stringify(r.body)}`);
check((await number(recordOf(ada), "score")) === 1, "the task gives no points back");

log("21) the last day is over → completed, winner, stats");
check(script("./run-tick.mjs", "--at", after(3)).includes(`"completed":["${duel}"]`), "completed");
const ended = (await doc(`challenges/${duel}`)).fields;
check(ended.status.stringValue === "completed", "status completed");
check(JSON.stringify(ended.winnerIds.arrayValue.values) === JSON.stringify([{ stringValue: ada.uid }]), "ada wins");
check((await number(recordOf(ada), "score")) === -9 && (await number(recordOf(ben), "score")) === -30, "-9 and -30");
check((await number(recordOf(ada), "rank")) === 1 && (await number(recordOf(ben), "rank")) === 2, "ranks 1 and 2");
const statsOf = async (who) => (await doc(`users/${who.uid}`)).fields.stats.mapValue.fields;
const stats = await statsOf(ada);
check(
  stats.challengesWon.integerValue === "1" && stats.totalScore.integerValue === "-9" && stats.totalApproved.integerValue === "1",
  `stats: ${JSON.stringify(stats)}`,
);
check((await statsOf(ben)).challengesWon.integerValue === "0", "ben has not won");
r = await call("resolvePenalty", hal.token, { penaltyId: idOf(ben, 1), decision: "waive", reason: "They were ill that day" });
check(r.status === 200 && (await number(recordOf(ben), "score")) === -30, "a late waiver changes no score");
await notified(`penalty_${idOf(ben, 1)}`, "penalty_waived", { dayKey: dayOf(1) });
for (const who of [ada, ben, hal]) await notified(`challenge_ended_${duel}_${who.uid}`, "challenge_ended");

log("22) the badges of the duel");
await waitFor(() => doc(`userBadges/${ada.uid}_champion_${duel}`), "champion awarded");
await waitFor(() => doc(`userBadges/${ada.uid}_first-challenge`), "first challenge awarded");
await notified(`badge_${ada.uid}_champion_${duel}`, "badge_awarded", { icon: "emoji_events" });
check(!(await doc(`userBadges/${ada.uid}_perfect-challenge_${duel}`)), "not perfect: a day was missed");
check(!(await doc(`userBadges/${ben.uid}_first-challenge`)), "nothing for ben, who has no approval");
check((await write(ben.token, `userBadges/${ben.uid}_champion`, { userId: ben.uid }, [])) === 403, "closed to the client");

log("23) ada and ben delete their accounts");
await idt("accounts:delete", { idToken: ben.token });
await waitFor(async () => (await countOf(idOf(ada, 0))) === 0, "ben's comment deleted and counted");
await waitFor(async () => {
  const left = (await doc(`dailyCheckIns/${idOf(ada, 0)}`)).fields.reactions?.mapValue.fields ?? {};
  return Object.keys(left).length === 0;
}, "ben's reaction deleted");
await idt("accounts:delete", { idToken: ada.token });
await waitFor(async () => (await fetch(fileUrl(taskFile), { headers: owner })).status === 404, "penalty photo deleted");
await waitFor(async () => !(await doc(`streaks/global_${ada.uid}`)), "global streak deleted");
await waitFor(async () => (await doc(`penalties/${task}`)).fields.proofMediaIds.arrayValue.values === undefined, "photo IDs cleared");
await waitFor(async () => !(await doc(`userBadges/${ada.uid}_champion_${duel}`)), "badges deleted");
for (const who of [ada, ben]) await waitFor(async () => (await notificationsOf(who)).length === 0, "notifications deleted");
check(!(await doc(`proofMedia/${taskMedia}`)), "penalty photo and streak gone, the penalty stays");

// ---- Admins ----------------------------------------------------------------
log("24) the first admin comes from the script");
const [rhea, vic, mia] = [await member("rhea"), await member("vic"), await member("mia")];
/** A claim only arrives with a new token. */
const refresh = async (who, name) => {
  const s = await idt("accounts:signInWithPassword", { email: `${name}@x.co`, password: "secret123", returnSecureToken: true });
  who.token = s.idToken;
};
let nextAction = 0;
const act = (who, data) =>
  call("moderate", who.token, { actionId: `e2eaction${++nextAction}`, content: "none", account: "none", ...data });
const readable = async (who, path) =>
  (await fetch(`${FS}/${path}`, { headers: { Authorization: `Bearer ${who.token}` } })).status === 200;
const WHY = "Insulting another member";

check(script("./grant-admin.mjs", "--uid", rhea.uid).includes("is an admin"), "granted");
r = await act(rhea, { targetType: "user", targetId: vic.uid, account: "warn", reason: WHY });
check(r.body.error?.message === "not-allowed", "not with the old token");
await refresh(rhea, "rhea");

log("25) mia reports a comment of vic; it is hidden and vic is warned");
const court = "e2ecourt";
const judges = [vic.uid, hal.uid].sort();
await fetch(`${FS}/friendships/${judges.join("_")}`, {
  method: "PATCH",
  headers: { ...owner, "content-type": "application/json" },
  body: JSON.stringify({ fields: fields({ userIds: judges, status: "accepted" }) }),
});
await write(vic.token, `challenges/${court}`, {
  ...draft, title: "E2E court", ownerId: vic.uid, moderatorId: hal.uid, allowModeratorAsPlayer: false,
  frequency: { type: "daily" }, checkInWindow: { startMinute: 0, endMinute: 1439 },
}, ["createdAt", "updatedAt"]);
r = await call("publishChallenge", vic.token, { challengeId: court, inviteeIds: [] });
const courtCode = r.body.result?.inviteCode;
await call("respondToInvite", hal.token, { challengeId: court, accept: true, termsVersion: 1 });
await call("joinChallengeByCode", mia.token, { code: courtCode, termsVersion: 1 });
check(script("./start-now.mjs", "--challenge", court).includes("started"), "started today");
const courtDay = new Date(Date.now() + 3 * 3_600_000).toISOString().slice(0, 10).replaceAll("-", "");
const miaId = `${court}_${mia.uid}_${courtDay}`;
const miaMedia = "miaday1".padEnd(16, "0");
const miaFile = `proofs/${court}/${mia.uid}/${miaId}/${miaMedia}.jpg`;
await upload(mia, miaFile);
r = await call("submitCheckIn", mia.token, {
  challengeId: court, dayKey: courtDay, note: "done", photos: [{ mediaId: miaMedia, width: 3, height: 4, source: "camera" }],
});
check(r.body.result?.checkInId === miaId, `sent: ${JSON.stringify(r.body)}`);
const insult = (await comment(vic, "vic", court, miaId)).path;
const insultId = insult.split("/")[1];
const report = await write(mia.token, "reports/e2ereport", {
  reporterId: mia.uid, targetType: "comment", targetId: insultId, reason: "Rude", status: "open", challengeId: court,
}, ["createdAt", "updatedAt"]);
check(report === 200, `reported through the rules: ${report}`);
check((await readable(rhea, "reports/e2ereport")) && !(await readable(hal, "reports/e2ereport")), "only the admin reads it");
check(await readable(rhea, `dailyCheckIns/${miaId}`), "the admin sees the check-in without being a member");
const decision = {
  targetType: "comment", targetId: insultId, content: "remove", account: "warn", reason: WHY, reportsUntil: Date.now() + 1000,
};
r = await act(hal, decision);
check(r.body.error?.message === "not-allowed", "a moderator is no admin");
r = await act(rhea, decision);
check(r.status === 200, `decided: ${JSON.stringify(r.body)}`);
check((await text(insult, "status")) === "hidden", "comment hidden");
check((await text("reports/e2ereport", "status")) === "resolved", "report closed");
await notified(`warning_e2eaction${nextAction}`, "warning", { reason: WHY });
await notified("report_e2ereport", "report_reviewed");
await notNotified(`comment_${insultId}`);

log("26) a check-in is removed, for good");
r = await act(rhea, {
  targetType: "checkin", targetId: miaId, content: "remove", reason: WHY, revision: await text(`dailyCheckIns/${miaId}`, "revision"),
});
check(r.status === 200, `removed: ${JSON.stringify(r.body)}`);
const emptied = (await doc(`dailyCheckIns/${miaId}`)).fields;
check(emptied.status.stringValue === "rejected" && emptied.note.nullValue === null, "rejected, the note is gone");
await waitFor(async () => (await fetch(fileUrl(miaFile), { headers: owner })).status === 404, "photo deleted");
await notified(`decision_${miaId}`, "checkin_rejected", { decision: "remove" });
r = await call("appealCheckIn", mia.token, { checkInId: miaId, reason: "Look at it once more" });
check(r.body.error?.message === "deadline-passed", `no appeal: ${JSON.stringify(r.body.error)}`);

log("27) a profile is cleaned, a ban ends memberships");
const vicAvatar = `avatars/${vic.uid}/avatar.jpg`;
await upload(vic, vicAvatar);
// The avatar has to be older than the decision.
await sleep(1100);
r = await act(rhea, { targetType: "user", targetId: vic.uid, content: "remove", reason: WHY });
// The name already is the username, so there is nothing to clean but the file.
check(r.body.error?.message === "state-changed", "a clean profile has nothing to remove");
await write(vic.token, `users/${vic.uid}`, { displayName: "Rude name" }, [], ["displayName"]);
r = await act(rhea, { targetType: "user", targetId: vic.uid, content: "remove", reason: WHY });
check(r.status === 200 && (await text(`users/${vic.uid}`, "displayName")) === "vic", `cleaned: ${JSON.stringify(r.body)}`);
await waitFor(async () => (await fetch(fileUrl(vicAvatar), { headers: owner })).status === 404, "avatar deleted");
const pendingId = "e2epending";
await write(vic.token, `challenges/${pendingId}`, {
  ...draft, title: "E2E pending", ownerId: vic.uid, moderatorId: hal.uid, allowModeratorAsPlayer: false,
}, ["createdAt", "updatedAt"]);
r = await call("publishChallenge", vic.token, { challengeId: pendingId, inviteeIds: [] });
await call("joinChallengeByCode", mia.token, { code: r.body.result?.inviteCode, termsVersion: 1 });
r = await act(rhea, { targetType: "user", targetId: vic.uid, account: "ban", reason: WHY });
check(r.status === 200 && (await text(`users/${vic.uid}`, "status")) === "banned", `banned: ${JSON.stringify(r.body)}`);
await waitFor(async () => (await text(`challenges/${pendingId}`, "status")) === "cancelled", "pending challenge cancelled");
await notified(`challenge_cancelled_${pendingId}_${mia.uid}`, "challenge_cancelled", { cancelReason: "moderation" });
await waitFor(async () => (await text(`challengeParticipants/${court}_${vic.uid}`, "status")) === "left", "vic has left");
await waitFor(async () => !(await doc(`challengeInvites/${pendingId}_${hal.uid}`)), "open invite gone");
r = await call("reactToCheckIn", vic.token, { checkInId: miaId, reaction: "clap" });
check(r.body.error?.message === "account-blocked", "banned: the callables are closed");
check(!(await readable(mia, "moderationActions/e2eaction1")), "members do not see the log");

log("28) a suspension ends by itself");
r = await act(rhea, { targetType: "user", targetId: mia.uid, account: "suspend", days: 1, reason: WHY });
check(r.status === 200 && (await text(`users/${mia.uid}`, "status")) === "suspended", "suspended");
check(await readable(mia, `users/${mia.uid}/private/data`), "mia can read why");
check(script("./run-tick.mjs", "--at", inHours(23)).includes('"reinstated"') === false, "not after 23 hours");
check(script("./run-tick.mjs", "--at", inHours(24.1)).includes(`"reinstated":["${mia.uid}"]`), "after 24 hours");
check((await text(`users/${mia.uid}`, "status")) === "active", "active again");

log("29) admins make each other, never themselves");
const setRole = (who, userId, role) => call("setUserRole", who.token, { userId, role, actionId: `e2eaction${++nextAction}` });
r = await setRole(rhea, rhea.uid, "user");
check(r.body.error?.message === "not-allowed", "not oneself");
r = await setRole(rhea, hal.uid, "admin");
check(r.status === 200, `granted: ${JSON.stringify(r.body)}`);
await refresh(hal, "hal");
check(await readable(hal, "reports/e2ereport"), "hal reads reports");
r = await setRole(hal, rhea.uid, "user");
check(r.status === 200 && !(await readable(rhea, "reports/e2ereport")), "rhea lost it at once, the old token does not help");

console.log(failures ? `\n${failures} check(s) failed` : "\nall backend E2E checks passed");
process.exit(failures ? 1 : 0);
