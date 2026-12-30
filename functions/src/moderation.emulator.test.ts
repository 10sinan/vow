/**
 * What an admin does to content and accounts, against the Firestore and
 * Storage emulators: `npm run test:emulator`. Which combinations are allowed is
 * covered by domain/moderation.test.ts; this is about documents, scores and
 * transactions.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { HttpsError } from "firebase-functions/v2/https";
import { appealCheckInHandler } from "./callable/checkIns";
import { moderateHandler } from "./callable/moderate";
import { reviewCheckInHandler } from "./callable/reviewCheckIn";
import { MAX_REPORTS } from "./data/moderationStore";
import { startOfDay } from "./domain/calendar";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = () => getStorage().bucket();

const ZONE = "Europe/Istanbul";
const HOUR = 3_600_000;
const DAY = 24 * HOUR;
const START = startOfDay("20270111", ZONE);
const END = startOfDay("20270118", ZONE);
const NOW = Date.parse("2027-01-12T09:00:00Z"); // 12:00 in Istanbul
const REASON = "Insulting another member";
const ID = "c1_ali_20270111";
const at = Timestamp.fromMillis;

const auth = (uid: string) => ({
  uid,
  token: { email_verified: true, ...(["root", "ada"].includes(uid) ? { role: "admin" } : {}) } as never,
});
const get = async (path: string): Promise<DocumentData | undefined> => (await db.doc(path).get()).data();
const list = async (collection: string) =>
  (await db.collection(collection).get()).docs.map((d): DocumentData & { id: string } => ({ id: d.id, ...d.data() }));
const errorOf = async (p: Promise<unknown>) => {
  try {
    await p;
  } catch (error) {
    if (!(error instanceof HttpsError)) throw error;
    return error.message;
  }
  return null;
};

let nextAction = 0;
const moderate = (data: object, uid = "root", now = NOW) =>
  moderateHandler({ db }, auth(uid), { actionId: `act${++nextAction}`, content: "none", account: "none", ...data }, now);
const onComment = { targetType: "comment", targetId: "k1" };
const onUser = (uid = "ali") => ({ targetType: "user", targetId: uid });
const onCheckIn = { targetType: "checkin", targetId: ID, content: "remove", revision: "r1", reason: REASON };

const user = (uid: string, change: object = {}) =>
  Promise.all([
    db.doc(`users/${uid}`).set({
      uid,
      username: uid,
      displayName: `Name ${uid}`,
      photoUrl: "https://photo",
      bio: "Hi",
      status: "active",
      globalRole: "user",
      ...change,
    }),
    db.doc(`users/${uid}/private/data`).set({ email: `${uid}@x.co`, fcmTokens: [] }),
  ]);
const participant = (uid: string, role = "player") =>
  db.doc(`challengeParticipants/c1_${uid}`).set({
    challengeId: "c1",
    userId: uid,
    role,
    status: "active",
    userSnapshot: { username: uid, displayName: `Name ${uid}`, photoUrl: null },
    score: 0,
    currentStreak: 0,
    longestStreak: 0,
    approvedCount: 0,
    rejectedCount: 0,
    missedCount: 0,
    penaltyCount: 0,
    perfectBonus: 0,
    rank: null,
    closedThrough: null,
  });
const checkIn = (change: object = {}, id = ID, uid = "ali") =>
  db.doc(`dailyCheckIns/${id}`).set({
    challengeId: "c1",
    userId: uid,
    dayKey: id.slice(-8),
    note: "At the gym",
    mediaIds: ["photo1"],
    status: "pending_review",
    submittedAt: at(NOW - HOUR),
    statusDeadline: at(NOW + 47 * HOUR),
    revision: "r1",
    lastReviewId: null,
    extraProofUsed: false,
    appealUsed: false,
    appealReason: null,
    createdAt: at(NOW - 2 * HOUR),
    ...change,
  });
const comment = (change: object = {}, id = "k1") =>
  db.doc(`comments/${id}`).set({
    challengeId: "c1",
    checkInId: ID,
    authorId: "bob",
    text: "Something rude",
    status: "visible",
    createdAt: at(NOW - HOUR),
    ...change,
  });
const report = (id: string, change: object = {}) =>
  db.doc(`reports/${id}`).set({
    reporterId: "mod",
    targetType: "comment",
    targetId: "k1",
    reason: "Rude",
    status: "open",
    createdAt: at(NOW - HOUR),
    ...change,
  });
const setChallenge = (change: object = {}) => db.doc("challenges/c1").update(change);
const reviews = async () => (await list("checkInReviews")).filter((r) => r.decision === "remove");

beforeEach(async () => {
  await Promise.all([
    fetch(
      `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
      { method: "DELETE" },
    ),
    bucket().deleteFiles(),
  ]);
  await Promise.all([
    ...["ali", "bob", "mod"].map((uid) => user(uid)),
    ...["root", "ada"].map((uid) => user(uid, { globalRole: "admin" })),
    ...["ali", "bob"].map((uid) => participant(uid)),
    participant("mod", "moderator"),
    db.doc("challenges/c1").set({
      ownerId: "ali",
      moderatorId: "mod",
      moderatorAccepted: true,
      termsVersion: 1,
      status: "active",
      startDate: at(START),
      startedAt: at(START),
      endDate: at(END),
      timezone: ZONE,
      frequency: { type: "daily" },
      checkInWindow: { startMinute: 300, endMinute: 1439 },
      proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
      penaltyRule: { type: "points", points: 5, escalation: false },
      scoring: { approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 },
    }),
    checkIn(),
    db.doc("proofMedia/photo1").set({ checkInId: ID, challengeId: "c1", ownerId: "ali" }),
    comment(),
    report("r1"),
  ]);
});
afterAll(() => Promise.all(getApps().map((app) => deleteApp(app))));

describe("who (BR-01, BR-16)", () => {
  it("only admins", async () => {
    for (const uid of ["mod", "bob"]) {
      expect(await errorOf(moderate({ ...onComment, content: "remove", reason: REASON }, uid))).toBe("not-allowed");
    }
    await db.doc("users/root").update({ globalRole: "user" });
    expect(await errorOf(moderate({ ...onComment, content: "remove", reason: REASON }))).toBe("not-allowed");
    expect((await get("comments/k1"))?.status).toBe("visible");
    expect(await list("moderationActions")).toEqual([]);
  });

  it("not about themselves, nor to close the report; another admin may", async () => {
    await comment({ authorId: "root" });
    expect(await errorOf(moderate({ ...onComment, content: "remove", reason: REASON }))).toBe("not-allowed");
    expect(await errorOf(moderate({ ...onComment, reportsUntil: NOW }))).toBe("not-allowed");
    expect((await get("reports/r1"))?.status).toBe("open");
    await moderate({ ...onComment, content: "remove", reason: REASON }, "ada");
    expect((await get("comments/k1"))?.status).toBe("hidden");
  });

  it("another admin keeps the account until they lose the role", async () => {
    expect(await errorOf(moderate({ ...onUser("ada"), account: "ban", reason: REASON }))).toBe("target-is-admin");
    expect((await get("users/ada"))?.status).toBe("active");
  });
});

describe("reports (BR-06–BR-08)", () => {
  it("closes what the admin saw, with the action, and records it", async () => {
    await report("r2", { reporterId: "ali", createdAt: at(NOW) });
    await report("later", { createdAt: at(NOW + 1) });
    await report("other", { targetId: "k2" });
    await report("same-id", { targetType: "user" });
    await moderate({ actionId: "a1", ...onComment, content: "remove", account: "warn", reason: REASON, reportsUntil: NOW });

    const closed = { status: "resolved", resolvedBy: "root", actionId: "a1" };
    for (const id of ["r1", "r2"]) expect(await get(`reports/${id}`)).toMatchObject(closed);
    for (const id of ["later", "other", "same-id"]) expect((await get(`reports/${id}`))?.status).toBe("open");
    expect(await get("comments/k1")).toMatchObject({ status: "hidden", hiddenBy: "root", text: "Something rude" });
    // A warning changes nothing about the account.
    expect(await get("users/bob")).toMatchObject({ status: "active" });
    expect((await get("users/bob/private/data"))?.moderation).toBeUndefined();
    const { createdAt, updatedAt, ...action } = (await get("moderationActions/a1")) as DocumentData;
    expect([createdAt.toMillis(), updatedAt.toMillis()]).toEqual([NOW, NOW]);
    expect(action).toEqual({
      adminId: "root",
      subjectId: "bob",
      targetType: "comment",
      targetId: "k1",
      content: "remove",
      account: "warn",
      days: null,
      reason: REASON,
      reportCount: 2,
    });
  });

  it("a report later in the same millisecond was still on the screen", async () => {
    await report("r1", { createdAt: new Timestamp(Math.floor(NOW / 1000), 700_000) });
    await moderate({ ...onComment, reportsUntil: NOW });
    expect((await get("reports/r1"))?.status).toBe("dismissed");
  });

  it("without an action they were unfounded", async () => {
    await moderate({ ...onComment, reportsUntil: NOW });
    expect(await get("reports/r1")).toMatchObject({ status: "dismissed", resolvedBy: "root" });
    expect(await list("moderationActions")).toMatchObject([{ content: "none", account: "none", reason: null, reportCount: 1 }]);
  });

  it("an action from the page of the user leaves reports alone", async () => {
    await report("r1", { targetType: "user", targetId: "bob" });
    await moderate({ ...onUser("bob"), account: "warn", reason: REASON });
    expect((await get("reports/r1"))?.status).toBe("open");
  });

  it("two admins: the second one only closes, or is told", async () => {
    await moderate({ ...onComment, account: "suspend", days: 1, reason: REASON, reportsUntil: NOW });
    await moderate({ ...onComment, reportsUntil: NOW }, "ada");
    // Suspending again would be fine by itself (BR-15), but ada did not know.
    const again = { ...onComment, account: "suspend", days: 30, reason: REASON, reportsUntil: NOW };
    expect(await errorOf(moderate(again, "ada"))).toBe("state-changed");
    expect(await list("moderationActions")).toHaveLength(1);
  });

  it("two admins at the same moment: one decides", async () => {
    const decide = (uid: string, account: string) =>
      errorOf(moderate({ ...onComment, account, reason: REASON, reportsUntil: NOW }, uid));
    const results = await Promise.all([decide("root", "warn"), decide("ada", "ban")]);
    expect([...results].sort()).toEqual(["state-changed", null].sort());
    expect(await list("moderationActions")).toHaveLength(1);
  });

  it("the content is gone: it can be closed, but not acted upon", async () => {
    await db.doc("comments/k1").delete();
    const remove = { ...onComment, content: "remove", reason: REASON, reportsUntil: NOW };
    expect(await errorOf(moderate(remove))).toBe("target-not-found");
    // Nobody knows who wrote it.
    expect(await errorOf(moderate({ ...remove, content: "none", account: "warn" }))).toBe("target-not-found");
    expect((await get("reports/r1"))?.status).toBe("open");
    await moderate({ ...onComment, reportsUntil: NOW });
    expect((await get("reports/r1"))?.status).toBe("dismissed");
    expect(await list("moderationActions")).toMatchObject([{ subjectId: null }]);
  });

  it("a deleted check-in still tells whose it was (BR-08)", async () => {
    await report("r1", { targetType: "checkin", targetId: ID });
    await db.doc(`dailyCheckIns/${ID}`).delete();
    expect(await errorOf(moderate({ ...onCheckIn, reportsUntil: NOW }))).toBe("target-not-found");
    await moderate({ ...onCheckIn, content: "none", account: "warn", reportsUntil: NOW });
    expect(await list("moderationActions")).toMatchObject([{ subjectId: "ali", account: "warn" }]);
  });

  it("an account that is gone", async () => {
    await report("r1", { targetType: "user", targetId: "ghost" });
    expect(await errorOf(moderate({ ...onUser("ghost"), account: "ban", reason: REASON }))).toBe("target-not-found");
    await moderate({ ...onUser("ghost"), reportsUntil: NOW });
    expect((await get("reports/r1"))?.status).toBe("dismissed");
  });

  // Whoever reports writes the ID (docs/06 §3.3), so it may be anything.
  it.each([
    "a/b",
    "..",
    "a".repeat(200),
    "c1_ali",
    "__x__",
    // The part a check-in ID names the player with is no better.
    "c1_a/b_20270113",
    "c1_ali/private/data_20270113",
    "c1_.._20270113",
    "c1___x___20270113",
  ])("the ID %s does no harm and can be closed", async (targetId) => {
    for (const targetType of ["user", "checkin", "comment"]) {
      await report("r1", { targetType, targetId });
      expect(await errorOf(moderate({ targetType, targetId, account: "ban", reason: REASON }))).toBe("target-not-found");
      await moderate({ targetType, targetId, reportsUntil: NOW });
      expect((await get("reports/r1"))?.status).toBe("dismissed");
    }
  });

  it("closes a limited number at a time, the oldest first", async () => {
    const batch = db.batch();
    for (let i = 0; i < MAX_REPORTS; i++) {
      batch.set(db.doc(`reports/m${i}`), { targetType: "comment", targetId: "k1", status: "open", createdAt: at(NOW - DAY + i) });
    }
    await batch.commit();
    await moderate({ ...onComment, reportsUntil: NOW });
    const open = (await list("reports")).filter((r) => r.status === "open");
    expect(open.map((r) => r.id)).toEqual(["r1"]);
  });
});

it("an account is being deleted: the reason is not kept (BR-25)", async () => {
  await db.doc("users/bob").delete();
  await moderate({ ...onComment, content: "remove", reason: REASON });
  expect(await list("moderationActions")).toMatchObject([{ subjectId: "bob", content: "remove", reason: null }]);
});

describe("a repeated call (§8.4)", () => {
  it("does nothing twice", async () => {
    const call = { actionId: "a1", ...onComment, content: "remove", account: "suspend", days: 7, reason: REASON, reportsUntil: NOW };
    await moderate(call);
    await moderate(call, "root", NOW + HOUR);
    expect((await get("users/bob"))?.suspendedUntil.toMillis()).toBe(NOW + 7 * DAY);
    expect(await list("moderationActions")).toHaveLength(1);
  });

  it("something else under the same ID is refused", async () => {
    await moderate({ actionId: "a1", ...onUser(), account: "warn", reason: REASON });
    expect(await errorOf(moderate({ actionId: "a1", ...onUser(), account: "ban", reason: REASON }))).toBe("state-changed");
    expect(await errorOf(moderate({ actionId: "a1", ...onUser(), account: "warn", reason: REASON }, "ada"))).toBe("not-allowed");
  });

  it.each([[undefined], [""], ["a/b"], [5]])("the ID %s is none", async (actionId) => {
    expect(await errorOf(moderate({ actionId, ...onUser(), account: "warn", reason: REASON }))).toBe("invalid-content");
  });
});

describe("comments (BR-12)", () => {
  it("one the moderator hid comes back, without a trace of who hid it", async () => {
    await comment({ status: "hidden", hiddenBy: "mod" });
    await moderate({ ...onComment, content: "restore", reason: REASON });
    // Members read visible comments, so nobody's ID may be left (BR-10).
    expect(await get("comments/k1")).toMatchObject({ status: "visible", hiddenBy: null });
  });

  it("not under a check-in that took over the ID, nor without one", async () => {
    await comment({ status: "hidden", hiddenBy: "mod" });
    const restore = () => errorOf(moderate({ ...onComment, content: "restore", reason: REASON }));
    await checkIn({ createdAt: at(NOW) });
    expect(await restore()).toBe("state-changed");
    await db.doc(`dailyCheckIns/${ID}`).delete();
    expect(await restore()).toBe("state-changed");
    expect((await get("comments/k1"))?.status).toBe("hidden");
  });

  it("one the author deleted cannot be hidden, its author can be warned", async () => {
    await comment({ status: "deleted" });
    expect(await errorOf(moderate({ ...onComment, content: "remove", reason: REASON }))).toBe("state-changed");
    await moderate({ ...onComment, account: "warn", reason: REASON });
    expect(await list("moderationActions")).toMatchObject([{ subjectId: "bob" }]);
  });
});

describe("check-ins (BR-13)", () => {
  const EMPTY = { note: null, mediaIds: [], appealReason: null };

  it.each(["active", "frozen"])("in an %s challenge it is rejected for good", async (status) => {
    await setChallenge({ status });
    await moderate({ actionId: "a1", ...onCheckIn });
    const after = await get(`dailyCheckIns/${ID}`);
    expect(after).toMatchObject({ ...EMPTY, status: "rejected", statusDeadline: null, pointsAwarded: -5 });
    expect(after?.revision).not.toBe("r1");
    expect((await get("proofMedia/photo1"))?.removedAt.toMillis()).toBe(NOW);
    expect(await get("challengeParticipants/c1_ali")).toMatchObject({ rejectedCount: 1, penaltyCount: 1 });
    expect(await get(`penalties/${ID}`)).toMatchObject({ reason: "rejected", userId: "ali" });
    // Every member reads this one (BR-10).
    expect(await reviews()).toMatchObject([
      { id: after?.lastReviewId, reviewerId: "admin", reason: null, playerId: "ali", newStatus: "rejected" },
    ]);
    expect(JSON.stringify(await list("checkInReviews"))).not.toContain("root");
    expect(await list("moderationActions")).toMatchObject([{ id: "a1", subjectId: "ali", reason: REASON }]);
  });

  it("there is no appeal", async () => {
    await moderate(onCheckIn);
    const appeal = appealCheckInHandler({ db, bucket }, auth("ali"), { checkInId: ID, reason: REASON }, NOW + 1);
    expect(await errorOf(appeal)).toBe("deadline-passed");
  });

  it("takes back an approval, and the points", async () => {
    await reviewCheckInHandler(
      { db, bucket },
      auth("mod"),
      { checkInId: ID, revision: "r1", decision: "approve", reason: null },
      NOW,
    );
    expect((await get("challengeParticipants/c1_ali"))?.score).toBeGreaterThan(0);
    await moderate(onCheckIn, "root", NOW + 1);
    expect(await get("challengeParticipants/c1_ali")).toMatchObject({ approvedCount: 0, rejectedCount: 1 });
    expect((await get("challengeParticipants/c1_ali"))?.score).toBeLessThan(0);
    // What was earned outside the challenge stays (BR-13).
    expect((await get("streaks/global_ali"))?.longest).toBe(1);
  });

  it("the words of the appeal go, also from the log; the moderator's stay", async () => {
    await checkIn({ status: "appealed", appealUsed: true, appealReason: "Something rude", lastReviewId: ID });
    await db.doc(`checkInReviews/${ID}`).set({ checkInId: ID, decision: "reject", reason: "Not readable" });
    await db.doc("checkInReviews/appeal").set({ checkInId: ID, decision: "appeal", reason: "Something rude" });
    await moderate(onCheckIn);
    expect(await get(`dailyCheckIns/${ID}`)).toMatchObject(EMPTY);
    expect((await get("checkInReviews/appeal"))?.reason).toBeNull();
    expect((await get(`checkInReviews/${ID}`))?.reason).toBe("Not readable");
  });

  it.each(["completed", "cancelled"])("in a %s challenge only the content goes", async (status) => {
    await checkIn({ status: "approved", statusDeadline: null, pointsAwarded: 10, lastReviewId: ID });
    await db.doc("challengeParticipants/c1_ali").update({ score: 60, rank: 1, approvedCount: 1 });
    await setChallenge({ status, winnerIds: ["ali"] });
    await moderate(onCheckIn);
    expect(await get(`dailyCheckIns/${ID}`)).toMatchObject({ ...EMPTY, status: "approved", pointsAwarded: 10 });
    expect(await get("challengeParticipants/c1_ali")).toMatchObject({ score: 60, rank: 1, approvedCount: 1 });
    expect((await get("challenges/c1"))?.winnerIds).toEqual(["ali"]);
    expect(await reviews()).toEqual([]);
    expect(await list("penalties")).toEqual([]);
  });

  it("a player who has left is not penalised", async () => {
    await db.doc("challengeParticipants/c1_ali").update({ status: "left" });
    await moderate(onCheckIn);
    expect((await get(`dailyCheckIns/${ID}`))?.status).toBe("rejected");
    expect(await list("penalties")).toEqual([]);
  });

  it("only what the admin saw, once, and never a missed day", async () => {
    expect(await errorOf(moderate({ ...onCheckIn, revision: "r0" }))).toBe("content-changed");
    await moderate(onCheckIn);
    expect(await errorOf(moderate(onCheckIn, "ada"))).toBe("state-changed");
    await checkIn({ status: "missed", mediaIds: [], note: null });
    expect(await errorOf(moderate(onCheckIn))).toBe("state-changed");
  });

  it("the moderator approves at the same moment: it ends up rejected either way", async () => {
    const approve = reviewCheckInHandler(
      { db, bucket },
      auth("mod"),
      { checkInId: ID, revision: "r1", decision: "approve", reason: null },
      NOW,
    );
    const [removal, approval] = await Promise.all([errorOf(moderate(onCheckIn)), errorOf(approve)]);
    expect(removal).toBeNull();
    expect([null, "check-in-closed"]).toContain(approval);
    expect(await get(`dailyCheckIns/${ID}`)).toMatchObject({ ...EMPTY, status: "rejected", statusDeadline: null });
    expect(await get("challengeParticipants/c1_ali")).toMatchObject({ approvedCount: 0, rejectedCount: 1 });
  });
});

describe("accounts (BR-15, BR-18)", () => {
  const block = async (uid = "ali") => (await get(`users/${uid}/private/data`))?.moderation;

  it("suspends for some days and tells only the person why", async () => {
    await moderate({ ...onUser(), account: "suspend", days: 7, reason: REASON });
    const account = await get("users/ali");
    expect([account?.status, account?.suspendedUntil.toMillis()]).toEqual(["suspended", NOW + 7 * DAY]);
    expect(JSON.stringify(account)).not.toContain(REASON);
    expect(await block()).toEqual({ status: "suspended", reason: REASON, until: at(NOW + 7 * DAY), at: at(NOW) });
    expect((await get("users/ali/private/data"))?.email).toBe("ali@x.co");
  });

  it("suspending again starts over", async () => {
    await moderate({ ...onUser(), account: "suspend", days: 30, reason: REASON });
    await moderate({ ...onUser(), account: "suspend", days: 1, reason: REASON }, "root", NOW + HOUR);
    expect((await get("users/ali"))?.suspendedUntil.toMillis()).toBe(NOW + HOUR + DAY);
  });

  it("bans a suspended account for good", async () => {
    await moderate({ ...onUser(), account: "suspend", days: 7, reason: REASON });
    await moderate({ ...onUser(), account: "ban", reason: "Did it once more" });
    expect(await get("users/ali")).toMatchObject({ status: "banned", suspendedUntil: null });
    expect(await block()).toEqual({ status: "banned", reason: "Did it once more", until: null, at: at(NOW) });
  });

  it.each([
    ["suspend", { days: 7 }],
    ["ban", {}],
  ])("lifts a %s and forgets why", async (account, change) => {
    await moderate({ ...onUser(), account, reason: REASON, ...change });
    await moderate({ ...onUser(), account: "reinstate", reason: "It was a mistake" });
    expect(await get("users/ali")).toMatchObject({ status: "active", suspendedUntil: null });
    const data = await get("users/ali/private/data");
    expect(data).toMatchObject({ email: "ali@x.co", fcmTokens: [] });
    expect(data).not.toHaveProperty("moderation");
  });

  it("nothing to lift", async () => {
    expect(await errorOf(moderate({ ...onUser(), account: "reinstate", reason: REASON }))).toBe("state-changed");
  });
});

describe("profiles (BR-14)", () => {
  it("photo and bio go, the name becomes the username; also of a blocked account", async () => {
    await moderate({ ...onUser(), account: "suspend", days: 1, reason: REASON });
    await moderate({ ...onUser(), content: "remove", reason: REASON });
    expect(await get("users/ali")).toMatchObject({ photoUrl: null, bio: null, displayName: "ali", status: "suspended" });
    expect(await errorOf(moderate({ ...onUser(), content: "remove", reason: REASON }))).toBe("state-changed");
  });
});

it("one refusal, and nothing at all is written", async () => {
  await moderate({ ...onUser("bob"), account: "ban", reason: REASON });
  const both = { ...onComment, content: "remove", account: "warn", reason: REASON, reportsUntil: NOW };
  expect(await errorOf(moderate(both))).toBe("state-changed");
  expect((await get("comments/k1"))?.status).toBe("visible");
  expect((await get("reports/r1"))?.status).toBe("open");
});
