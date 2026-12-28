/**
 * Reactions, comment counts, badges and their cleanup against the Firestore
 * emulator: `npm run test:emulator` (modules/badges-comments). Who may write a
 * comment is up to the Security Rules, see rules-tests.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { HttpsError } from "firebase-functions/v2/https";
import definitions from "../scripts/badges.json";
import { CheckInHandler } from "./callable/checkInCallable";
import {
  addExtraProofHandler,
  appealCheckInHandler,
  deleteCheckInHandler,
  submitCheckInHandler,
  updateCheckInHandler,
} from "./callable/checkIns";
import { reactToCheckInHandler } from "./callable/reactToCheckIn";
import { reviewCheckInHandler } from "./callable/reviewCheckIn";
import { awardChallengeBadges, awardStreakBadges } from "./data/badgeStore";
import { startOfDay } from "./domain/calendar";
import { invitePath, participantPath } from "./paths";
import { completeChallenge } from "./scheduled/completeChallenges";
import { changesCount, recountComments } from "./triggers/onCommentWrite";
import { handleStatusChange } from "./triggers/onChallengeStatusChange";
import { raisesLongest } from "./triggers/onStreakWrite";
import { deleteUserData } from "./triggers/onUserDelete";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = () => getStorage().bucket();

const ZONE = "Europe/Istanbul";
const HOUR = 3_600_000;
const NOW = Date.parse("2027-01-12T09:00:00Z"); // 12:00 in Istanbul
const START = startOfDay("20270112", ZONE);
const END = startOfDay("20270115", ZONE);
const ID = "c1_ali_20270112";

const auth = (uid: string) => ({ uid, token: { email_verified: true } as never });
const call = <T>(handler: CheckInHandler<T>, uid: string, data: object, now = NOW) =>
  handler({ db, bucket }, auth(uid), data, now);
const get = async (path: string): Promise<DocumentData | undefined> => (await db.doc(path).get()).data();
const errorOf = async (p: Promise<unknown>) => {
  try {
    await p;
  } catch (error) {
    if (!(error instanceof HttpsError)) throw error;
    return error.message;
  }
  return null;
};

const user = (uid: string, change: object = {}) =>
  db.doc(`users/${uid}`).set({ uid, username: uid, displayName: `Name ${uid}`, photoUrl: null, status: "active", ...change });
const participant = (uid: string, change: object = {}, id = "c1") =>
  db.doc(participantPath(id, uid)).set({
    challengeId: id,
    userId: uid,
    role: "player",
    status: "active",
    joinedAt: Timestamp.fromMillis(START - HOUR),
    score: 0,
    longestStreak: 0,
    approvedCount: 0,
    rejectedCount: 0,
    missedCount: 0,
    perfectBonus: 0,
    rank: null,
    closedThrough: null,
    ...change,
  });
const setChallenge = (change: object = {}, id = "c1") =>
  db.doc(`challenges/${id}`).set({
    ownerId: "ali",
    moderatorId: "mod",
    moderatorAccepted: true,
    status: "active",
    startDate: Timestamp.fromMillis(START),
    startedAt: Timestamp.fromMillis(START),
    endDate: Timestamp.fromMillis(END),
    timezone: ZONE,
    frequency: { type: "daily" },
    checkInWindow: { startMinute: 300, endMinute: 1439 },
    proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
    penaltyRule: { type: "points", points: 5, escalation: false },
    scoring: { approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 },
    ...change,
  });
const patchChallenge = (change: object, id = "c1") => db.doc(`challenges/${id}`).update(change);
const setCheckIn = (id = ID, change: object = {}) =>
  db.doc(`dailyCheckIns/${id}`).set({
    challengeId: "c1",
    userId: "ali",
    dayKey: "20270112",
    note: null,
    mediaIds: [],
    status: "pending_review",
    submittedAt: Timestamp.fromMillis(NOW - HOUR),
    statusDeadline: Timestamp.fromMillis(NOW + 47 * HOUR),
    revision: "r1",
    lastReviewId: null,
    extraProofUsed: false,
    appealUsed: false,
    appealReason: null,
    ...change,
  });
const checkIn = (id = ID) => get(`dailyCheckIns/${id}`);
const comment = (id: string, authorId = "bob", change: object = {}) =>
  db.doc(`comments/${id}`).set({ challengeId: "c1", checkInId: ID, authorId, text: "Well done", status: "visible", ...change });
const statusOf = async (id: string) => (await get(`comments/${id}`))?.status;
const react = (uid: string, reaction: unknown, now = NOW) =>
  call(reactToCheckInHandler, uid, { checkInId: ID, reaction }, now);
const approve = () => call(reviewCheckInHandler, "mod", { checkInId: ID, revision: "r1", decision: "approve" });

const seedBadges = () =>
  Promise.all(definitions.map((d) => db.doc(`badges/${d.slug}`).set({ ...d, isActive: true })));
const badgesOf = async (uid: string) =>
  (await db.collection("userBadges").where("userId", "==", uid).get()).docs.map((d) => d.id).sort();

beforeEach(async () => {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: "DELETE" },
  );
  await Promise.all([
    ...["mod", "ali", "bob", "zed"].map((uid) => user(uid)),
    setChallenge(),
    ...["ali", "bob"].map((uid) => participant(uid)),
    participant("mod", { role: "moderator" }),
    setCheckIn(),
  ]);
});
afterAll(() => Promise.all(getApps().map((a) => deleteApp(a))));

describe("reactToCheckIn (BR-10…12)", () => {
  it("one per person: set, changed, taken back", async () => {
    await react("bob", "fire");
    await react("mod", "clap");
    expect((await checkIn())?.reactions).toEqual({ bob: "fire", mod: "clap" });
    await react("bob", "wow");
    expect((await checkIn())?.reactions).toEqual({ bob: "wow", mod: "clap" });
    await react("bob", null);
    expect((await checkIn())?.reactions).toEqual({ mod: "clap" });
  });

  it("changes nothing else, and nothing at all when repeated", async () => {
    const before = await checkIn();
    await react("bob", "fire");
    expect(await checkIn()).toEqual({ ...before, reactions: { bob: "fire" }, updatedAt: Timestamp.fromMillis(NOW) });
    await react("bob", "fire", NOW + 1000);
    expect((await checkIn())?.updatedAt).toEqual(Timestamp.fromMillis(NOW));
    await react("mod", null, NOW + 1000);
    expect((await checkIn())?.updatedAt).toEqual(Timestamp.fromMillis(NOW));
  });

  it("a decision about what the moderator saw before still counts", async () => {
    await react("bob", "fire");
    await approve();
    expect(await checkIn()).toMatchObject({ status: "approved", reactions: { bob: "fire" } });
  });

  it("at the same time as a decision: both are kept", async () => {
    await Promise.all([react("bob", "fire"), approve()]);
    expect(await checkIn()).toMatchObject({ status: "approved", reactions: { bob: "fire" }, pointsAwarded: 11 });
  });

  it("everybody at the same time", async () => {
    const names = Array.from({ length: 8 }, (_, i) => `p${i}`);
    await Promise.all(names.flatMap((uid) => [user(uid), participant(uid)]));
    await Promise.all(names.map((uid) => react(uid, "strong")));
    expect((await checkIn())?.reactions).toEqual(Object.fromEntries(names.map((uid) => [uid, "strong"])));
  });

  it("members only, not on one's own, not in a frozen challenge", async () => {
    await participant("zed", { status: "left" });
    expect(await errorOf(react("zed", "fire"))).toBe("not-allowed");
    expect(await errorOf(react("ali", "fire"))).toBe("not-allowed");
    expect(await errorOf(react("bob", "love"))).toBe("invalid-content");
    await user("bob", { status: "banned" });
    expect(await errorOf(react("bob", "fire"))).toBe("account-blocked");
    await user("bob");
    await patchChallenge({ status: "frozen" });
    expect(await errorOf(react("bob", "fire"))).toBe("challenge-not-active");
    await patchChallenge({ status: "completed" });
    expect(await errorOf(react("bob", "fire"))).toBeNull();
    await db.doc(`dailyCheckIns/${ID}`).delete();
    expect(await errorOf(react("bob", "fire"))).toBe("check-in-not-found");
  });
});

describe("commentCount (BR-08)", () => {
  it("counts the visible ones, however often it runs", async () => {
    const before = await checkIn();
    await Promise.all([comment("k1"), comment("k2"), comment("k3", "bob", { status: "hidden" })]);
    await comment("other", "bob", { checkInId: "c1_bob_20270112" });
    await Promise.all([recountComments(db, ID), recountComments(db, ID)]);
    const after = await checkIn();
    expect(after).toEqual({ ...before, commentCount: 2, updatedAt: expect.any(Timestamp) });
    await recountComments(db, ID);
    expect(await checkIn()).toEqual(after);
    await comment("k1", "bob", { status: "deleted" });
    await recountComments(db, ID);
    expect((await checkIn())?.commentCount).toBe(1);
  });

  it("does not bring a deleted check-in back", async () => {
    await comment("k1");
    await db.doc(`dailyCheckIns/${ID}`).delete();
    await recountComments(db, ID);
    expect(await checkIn()).toBeUndefined();
  });

  it("only a change of what is visible is worth counting", () => {
    expect(changesCount(undefined, "visible")).toBe(true);
    expect(changesCount("visible", "deleted")).toBe(true);
    expect(changesCount("visible", undefined)).toBe(true);
    expect(changesCount("visible", "visible")).toBe(false);
    expect(changesCount("deleted", undefined)).toBe(false);
  });
});

describe("a deleted check-in takes its comments along (BR-07)", () => {
  const remove = () => call(deleteCheckInHandler, "ali", { checkInId: ID, revision: "r1" });

  it("so the next one of the same day starts without", async () => {
    await Promise.all([comment("k1"), comment("k2", "bob", { status: "hidden", hiddenBy: "mod" }), react("bob", "fire")]);
    await remove();
    expect([await statusOf("k1"), await statusOf("k2")]).toEqual(["deleted", "hidden"]);
    // Still there for whoever looks into a report.
    expect((await get("comments/k1"))?.text).toBe("Well done");

    const mediaId = "again".padEnd(16, "0");
    await bucket()
      .file(`proofs/c1/ali/${ID}/${mediaId}.jpg`)
      .save(Buffer.alloc(10), { contentType: "image/jpeg", resumable: false });
    await call(submitCheckInHandler, "ali", {
      challengeId: "c1",
      dayKey: "20270112",
      note: null,
      photos: [{ mediaId, width: 3, height: 4, source: "camera" }],
    });
    await recountComments(db, ID);
    const again = await checkIn();
    expect(again?.status).toBe("pending_review");
    expect([again?.reactions, again?.commentCount ?? 0]).toEqual([undefined, 0]);
  });

  it("not when it may not be deleted", async () => {
    await comment("k1");
    await approve();
    expect(await errorOf(remove())).not.toBeNull();
    expect(await statusOf("k1")).toBe("visible");
  });
});

it("editing, extra proof and an appeal leave comments and reactions alone (BR-07)", async () => {
  const first = "first".padEnd(16, "0");
  await Promise.all([
    setCheckIn(ID, { mediaIds: [first], reactions: { bob: "fire" }, commentCount: 1 }),
    comment("k1"),
  ]);
  const kept = async (status: string) => {
    expect(await checkIn()).toMatchObject({ status, reactions: { bob: "fire" }, commentCount: 1 });
    expect(await statusOf("k1")).toBe("visible");
  };
  await call(updateCheckInHandler, "ali", {
    checkInId: ID,
    revision: "r1",
    note: "changed",
    photos: [{ mediaId: first }],
  });
  expect((await checkIn())?.note).toBe("changed");
  await kept("pending_review");

  const decide = async (decision: string) =>
    call(reviewCheckInHandler, "mod", {
      checkInId: ID,
      revision: (await checkIn())?.revision,
      decision,
      reason: "The photo is not readable",
    });
  await decide("request_more_proof");
  const mediaId = "extra".padEnd(16, "0");
  await bucket()
    .file(`proofs/c1/ali/${ID}/${mediaId}.jpg`)
    .save(Buffer.alloc(10), { contentType: "image/jpeg", resumable: false });
  await call(addExtraProofHandler, "ali", {
    checkInId: ID,
    photos: [{ mediaId, width: 3, height: 4, source: "camera" }],
  });
  expect((await checkIn())?.mediaIds).toEqual([first, mediaId]);
  await kept("pending_review");
  await decide("reject");
  await call(appealCheckInHandler, "ali", { checkInId: ID, reason: "Look at the second photo" });
  await kept("appealed");
});

describe("badges of a finished challenge (BR-13…17)", () => {
  const LAST = { closedThrough: "20270114" };
  beforeEach(async () => {
    await seedBadges();
    await db.doc(`dailyCheckIns/${ID}`).delete();
    await Promise.all([
      participant("ali", { ...LAST, score: 36, approvedCount: 3, longestStreak: 3 }),
      participant("bob", { ...LAST, score: 1, approvedCount: 1, longestStreak: 1, missedCount: 2 }),
      participant("eve", { ...LAST, missedCount: 3 }),
      participant("zed", { ...LAST, status: "left", score: 11, approvedCount: 1 }),
      user("eve"),
    ]);
  });
  const finish = async (id = "c1") => expect(await completeChallenge(db, id, END + HOUR)).toBe(true);

  it("by what each one did, once", async () => {
    await finish();
    await awardChallengeBadges(db, "c1");
    const all = async () => (await db.collection("userBadges").orderBy("__name__").get()).docs.map((d) => ({ id: d.id, ...d.data() }));
    const first = await all();
    expect(await badgesOf("ali")).toEqual(["ali_champion_c1", "ali_first-challenge", "ali_perfect-challenge_c1"]);
    expect(await badgesOf("bob")).toEqual(["bob_first-challenge"]);
    // No approval, left, and too few challenges moderated.
    for (const uid of ["eve", "zed", "mod"]) expect(await badgesOf(uid)).toEqual([]);
    expect(await get("userBadges/ali_champion_c1")).toEqual({
      userId: "ali",
      badgeId: "champion",
      challengeId: "c1",
      awardedAt: expect.any(Timestamp),
      badgeSnapshot: { name: { tr: "Şampiyon", en: "Champion" }, icon: "emoji_events", tier: "gold" },
      createdAt: expect.any(Timestamp),
      updatedAt: expect.any(Timestamp),
    });
    expect((await get("userBadges/ali_first-challenge"))?.challengeId).toBeNull();
    await Promise.all([awardChallengeBadges(db, "c1"), awardChallengeBadges(db, "c1")]);
    expect(await all()).toEqual(first);
  });

  it("champion again in the next one, the first challenge only once; both end at the same time", async () => {
    await setChallenge({}, "c2");
    await participant("ali", { ...LAST, score: 11, approvedCount: 1, missedCount: 2 }, "c2");
    await Promise.all([finish(), finish("c2")]);
    await Promise.all([awardChallengeBadges(db, "c1"), awardChallengeBadges(db, "c2")]);
    expect(await badgesOf("ali")).toEqual([
      "ali_champion_c1",
      "ali_champion_c2",
      "ali_first-challenge",
      "ali_perfect-challenge_c1",
    ]);
  });

  it("the tenth challenge moderated, but not for somebody who never accepted", async () => {
    const earlier = (n: number, change: object = {}) => setChallenge({ status: "completed", winnerIds: [], ...change }, `m${n}`);
    await Promise.all([1, 2, 3, 4, 5, 6, 7, 8].map((n) => earlier(n)));
    await earlier(9, { moderatorAccepted: false });
    await finish();
    await awardChallengeBadges(db, "c1");
    expect(await badgesOf("mod")).toEqual([]);
    await earlier(9);
    await awardChallengeBadges(db, "c1");
    expect(await badgesOf("mod")).toEqual(["mod_fair-moderator"]);
  });

  it("not before the end, not without definitions, not for a deleted account", async () => {
    await awardChallengeBadges(db, "c1");
    expect(await badgesOf("ali")).toEqual([]);
    await finish();
    await db.doc("users/ali").delete();
    await db.doc("badges/first-challenge").update({ isActive: false });
    await awardChallengeBadges(db, "c1");
    expect([await badgesOf("ali"), await badgesOf("bob")]).toEqual([[], []]);
  });

  it("the trigger closes invites and awards, neither stopping the other", async () => {
    const invite = () => db.doc(invitePath("c1", "zed")).set({ challengeId: "c1", inviteeId: "zed", role: "moderator", status: "pending" });
    const inviteStatus = async () => (await get(invitePath("c1", "zed")))?.status;
    await finish();
    const [before, after] = [{ status: "active", inviteCode: null }, { status: "completed" }];
    const broken = () => Promise.reject(new Error("broken"));

    await invite();
    await expect(handleStatusChange(db, "c1", before, after, { award: broken })).rejects.toThrow("broken");
    expect(await inviteStatus()).toBe("expired");
    await expect(handleStatusChange(db, "c1", before, after, { close: broken })).rejects.toThrow("broken");
    expect(await badgesOf("bob")).toEqual(["bob_first-challenge"]);

    await db.doc("userBadges/bob_first-challenge").delete();
    await handleStatusChange(db, "c1", { status: "frozen" }, { status: "active" });
    await handleStatusChange(db, "c1", { status: "completed" }, { status: "completed" });
    expect(await badgesOf("bob")).toEqual([]);
  });
});

describe("streak badges (BR-14)", () => {
  const streak = (longest: number) => db.doc("streaks/global_ali").set({ userId: "ali", scope: "global", current: 1, longest });

  it("by the longest streak, and they stay", async () => {
    await seedBadges();
    await streak(6);
    await awardStreakBadges(db, "ali");
    expect(await badgesOf("ali")).toEqual([]);
    await streak(9);
    await Promise.all([awardStreakBadges(db, "ali"), awardStreakBadges(db, "ali")]);
    expect(await badgesOf("ali")).toEqual(["ali_streak-7"]);
    await streak(30);
    await awardStreakBadges(db, "ali");
    expect(await badgesOf("ali")).toEqual(["ali_streak-30", "ali_streak-7"]);
  });

  it("only looks when the longest one grew", () => {
    expect([raisesLongest(undefined, 1), raisesLongest(6, 7)]).toEqual([true, true]);
    expect([raisesLongest(7, 7), raisesLongest(7, undefined), raisesLongest(undefined, undefined)]).toEqual([false, false, false]);
  });
});

describe("a deleted account (BR-19)", () => {
  it("takes its comments, reactions and badges along; those of others stay", async () => {
    const settled = "c1_mod_20270111";
    await Promise.all([
      setCheckIn(settled, { userId: "mod", status: "approved", statusDeadline: null, reactions: { bob: "fire", ali: "clap" } }),
      setCheckIn("c1_bob_20270111", { userId: "bob", status: "approved", statusDeadline: null }),
      setCheckIn("c1_bob_20270112", { userId: "bob" }),
      comment("mine"),
      comment("removed", "bob", { status: "deleted" }),
      comment("onMine", "ali", { checkInId: "c1_bob_20270111" }),
      comment("onOpen", "ali", { checkInId: "c1_bob_20270112" }),
      comment("theirs", "ali"),
      db.doc("userBadges/bob_streak-7").set({ userId: "bob", badgeId: "streak-7" }),
      db.doc("userBadges/ali_streak-7").set({ userId: "ali", badgeId: "streak-7" }),
    ]);
    await deleteUserData(db, bucket, "bob");
    expect([await get("comments/mine"), await get("comments/removed")]).toEqual([undefined, undefined]);
    expect((await checkIn(settled))?.reactions).toEqual({ ali: "clap" });
    // What was not decided yet is gone, and so are the comments on it.
    expect(await checkIn("c1_bob_20270112")).toBeUndefined();
    expect([await statusOf("onMine"), await statusOf("onOpen"), await statusOf("theirs")]).toEqual(["visible", "deleted", "visible"]);
    expect([await badgesOf("bob"), await badgesOf("ali")]).toEqual([[], ["ali_streak-7"]]);
    await expect(deleteUserData(db, bucket, "bob")).resolves.toBeUndefined();
  });

  it("a reaction sent at the same moment leaves nothing behind", async () => {
    await Promise.all([errorOf(react("bob", "fire")), deleteUserData(db, bucket, "bob")]);
    expect((await checkIn())?.reactions ?? {}).toEqual({});
  });
});
