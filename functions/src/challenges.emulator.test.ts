/**
 * Challenge callables, triggers, scheduler and account cleanup against the
 * Firestore emulator: `npm run test:emulator`. The rules of who becomes what
 * are covered by domain/membership.test.ts; this is about documents,
 * permissions, transactions and time.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { HttpsError } from "firebase-functions/v2/https";
import { ChallengeHandler } from "./callable/challengeCallable";
import { inviteToChallengeHandler, respondToInviteHandler, withdrawInviteHandler } from "./callable/invites";
import { joinByCodeHandler, previewHandler } from "./callable/joinChallenge";
import { leaveChallengeHandler, removeParticipantHandler } from "./callable/leaveChallenge";
import { publishHandler, updateChallengeHandler } from "./callable/publishChallenge";
import { deleteInvites } from "./data/accountCleanup";
import { startOfDay } from "./domain/calendar";
import { friendshipPath, invitePath, participantPath } from "./paths";
import { runDailyChallengeTick, startOrCancel } from "./scheduled/dailyChallengeTick";
import { closeInvites } from "./triggers/onChallengeStatusChange";
import { deleteUserData } from "./triggers/onUserDelete";
import { refreshUserSnapshots } from "./triggers/onUserUpdate";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = () => getStorage().bucket();

const ZONE = "Europe/Istanbul";
const NOW = Date.parse("2027-01-10T12:00:00Z");
const START = startOfDay("20270111", ZONE);
const END = startOfDay("20270118", ZONE);

const auth = (uid: string, verified = true) => ({ uid, token: { email_verified: verified } as never });
const call = <T>(handler: ChallengeHandler<T>, uid: string, data: object, now = NOW) => handler(db, auth(uid), data, now);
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
  db.doc(`users/${uid}`).set({
    uid,
    username: uid,
    displayName: `Name ${uid}`,
    photoUrl: null,
    status: "active",
    stats: { challengesJoined: 0 },
    ...change,
  });
const relate = (a: string, b: string, status = "accepted") =>
  db.doc(friendshipPath(a, b)).set({ userIds: [a, b].sort(), requesterId: a, addresseeId: b, status });

/** What the app's draft repository writes. */
const draft = (change: object = {}) => ({
  title: "Morning run",
  description: "Every day",
  categoryId: "fitness",
  categorySnapshot: { name: { tr: "Spor", en: "Fitness" }, icon: "run" },
  rules: "Show the app",
  ownerId: "own",
  moderatorId: "mod",
  moderatorAccepted: false,
  allowModeratorAsPlayer: false,
  status: "draft",
  startDate: Timestamp.fromMillis(START),
  endDate: Timestamp.fromMillis(END),
  timezone: ZONE,
  frequency: { type: "daily" },
  checkInWindow: { startMinute: 300, endMinute: 1439 },
  proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
  penaltyRule: { type: "points", points: 5, escalation: false },
  scoring: { approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 },
  maxParticipants: 10,
  visibility: "private",
  createdAt: Timestamp.fromMillis(NOW),
  updatedAt: Timestamp.fromMillis(NOW),
  ...change,
});

/** The same as `updateChallenge` input. */
const settings = (change: object = {}) => ({
  title: "Morning run",
  description: "Every day",
  categoryId: "fitness",
  rules: "Show the app",
  moderatorId: "mod",
  allowModeratorAsPlayer: false,
  firstDay: "20270111",
  lastDay: "20270117",
  timezone: ZONE,
  frequency: { type: "daily" },
  checkInWindow: { startMinute: 300, endMinute: 1439 },
  proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
  penaltyRule: { type: "points", points: 5, escalation: false },
  maxParticipants: 10,
  ...change,
});

const publish = async (inviteeIds: string[] = [], change: object = {}, id = "c1", owner = "own") => {
  await db.doc(`challenges/${id}`).set(draft({ ownerId: owner, ...change }));
  return (await call(publishHandler(), owner, { challengeId: id, inviteeIds })).inviteCode;
};
const accept = (uid: string, termsVersion = 1, challengeId = "c1") =>
  call(respondToInviteHandler, uid, { challengeId, accept: true, termsVersion });
const decline = (uid: string, role = uid === "mod" ? "moderator" : "player", now = NOW) =>
  call(respondToInviteHandler, uid, { challengeId: "c1", accept: false, role }, now);
const join = (uid: string, code: string, termsVersion = 1, now = NOW) =>
  call(joinByCodeHandler, uid, { code, termsVersion }, now);

const challenge = async (id = "c1") => (await get(`challenges/${id}`)) as DocumentData;
const invite = (uid: string, id = "c1") => get(invitePath(id, uid));
const participant = (uid: string, id = "c1") => get(participantPath(id, uid));

/** The derived fields always match the records, whatever happened before. */
async function expectConsistent(id = "c1") {
  const records = (await db.collection("challengeParticipants").where("challengeId", "==", id).get()).docs.map((d) =>
    d.data(),
  );
  const active = records.filter((r) => r.status === "active");
  const c = await challenge(id);
  expect(c.memberIds).toEqual(active.map((r) => r.userId).sort());
  expect(c.participantCount).toBe(active.filter((r) => r.role === "player").length);
}

beforeEach(async () => {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: "DELETE" },
  );
  await Promise.all([
    ...["own", "mod", "ali", "bob", "eve", "zed"].map((uid) => user(uid)),
    ...["mod", "ali", "bob", "eve"].map((uid) => relate("own", uid)),
    db.doc("challengeCategories/fitness").set({ name: { tr: "Spor", en: "Fitness" }, icon: "run", isActive: true }),
    db.doc("challengeCategories/old").set({ name: { tr: "E", en: "O" }, icon: "x", isActive: false }),
    db.doc("challengeCategories/reading").set({ name: { tr: "Okuma", en: "Reading" }, icon: "book", isActive: true }),
  ]);
});
afterAll(() => Promise.all(getApps().map((a) => deleteApp(a))));

describe("every callable checks the caller", () => {
  const handlers: [string, ChallengeHandler<unknown>, object][] = [
    ["publishChallenge", publishHandler(), { challengeId: "c1", inviteeIds: [] }],
    ["updateChallenge", updateChallengeHandler, { challengeId: "c1", settings: settings({ title: "Other" }) }],
    ["inviteToChallenge", inviteToChallengeHandler, { challengeId: "c1", inviteeIds: ["ali"] }],
    ["withdrawInvite", withdrawInviteHandler, { challengeId: "c1", inviteeId: "ali" }],
    ["respondToInvite", respondToInviteHandler, { challengeId: "c1", accept: true, termsVersion: 1 }],
    ["previewChallenge", previewHandler, { challengeId: "c1" }],
    ["joinChallengeByCode", joinByCodeHandler, { code: "ABC234", termsVersion: 1 }],
    ["leaveChallenge", leaveChallengeHandler, { challengeId: "c1" }],
    ["removeParticipant", removeParticipantHandler, { challengeId: "c1", userId: "ali" }],
  ];

  it.each(handlers)("%s", async (_name, handler, data) => {
    await publish(["ali"]);
    expect(await errorOf(handler(db, undefined, data, NOW))).toBe("sign-in-required");
    expect(await errorOf(handler(db, auth("own", false), data, NOW))).toBe("email-not-verified");
    expect(await errorOf(call(handler, "ghost", data))).toBe("account-missing");
    await user("own", { username: null });
    expect(await errorOf(call(handler, "own", data))).toBe("profile-incomplete");
    for (const status of ["banned", "suspended"]) {
      await user("own", { status });
      expect(await errorOf(call(handler, "own", data))).toBe("account-blocked");
    }
  });

  it.each(handlers.filter(([name]) => name !== "joinChallengeByCode"))(
    "%s refuses IDs that are not IDs",
    async (_name, handler, data) => {
      for (const challengeId of ["a/b", "", 5, null, "x".repeat(129)]) {
        expect(await errorOf(call(handler, "own", { ...data, challengeId }))).toBe("invalid-challengeId");
      }
    },
  );

  it.each(handlers.slice(0, 4).concat(handlers.slice(8)))("%s is for the owner only", async (_name, handler, data) => {
    await publish(["ali"]);
    await accept("ali");
    for (const uid of ["ali", "mod", "zed"]) expect(await errorOf(call(handler, uid, data))).toBe("not-allowed");
    // A missing challenge looks the same.
    expect(await errorOf(call(handler, "own", { ...data, challengeId: "ghost" }))).toBe("not-allowed");
  });
});

describe("publishChallenge", () => {
  it("BR-07: writes the challenge, the owner's record, the invites and the code at once", async () => {
    const inviteCode = await publish(["ali", "bob"]);
    expect(inviteCode).toMatch(/^[A-HJ-NP-Z2-9]{6}$/);
    expect(await challenge()).toMatchObject({
      status: "pending",
      inviteCode,
      moderatorAccepted: false,
      participantCount: 1,
      memberIds: ["own"],
      termsVersion: 1,
      startDate: Timestamp.fromMillis(START),
      endDate: Timestamp.fromMillis(END),
    });
    expect(await get(`inviteCodes/${inviteCode}`)).toMatchObject({ challengeId: "c1" });
    expect(await participant("own")).toMatchObject({
      challengeId: "c1",
      userId: "own",
      role: "player",
      status: "active",
      score: 0,
      rank: null,
      acceptedTermsVersion: 1,
      userSnapshot: { username: "own", displayName: "Name own", photoUrl: null },
    });
    expect(await invite("mod")).toMatchObject({ role: "moderator", status: "pending", inviterId: "own" });
    expect(await invite("ali")).toMatchObject({
      challengeId: "c1",
      inviteeId: "ali",
      role: "player",
      status: "pending",
      sendCount: 1,
      declinedRoles: [],
      challengeSnapshot: {
        title: "Morning run",
        categorySnapshot: { name: { tr: "Spor", en: "Fitness" }, icon: "run" },
        startDate: Timestamp.fromMillis(START),
        endDate: Timestamp.fromMillis(END),
        timezone: ZONE,
      },
    });
    await expectConsistent();
  });

  it("publishing again returns the same code and changes nothing", async () => {
    const code = await publish();
    const before = await challenge();
    expect(await call(publishHandler(), "own", { challengeId: "c1", inviteeIds: ["bob"] })).toEqual({ inviteCode: code });
    expect(await challenge()).toEqual(before);
    expect(await invite("bob")).toBeUndefined();
  });

  it("writes the category itself instead of trusting the draft", async () => {
    await publish([], { categorySnapshot: { name: { tr: "X", en: "X" }, icon: "x" } });
    expect((await challenge()).categorySnapshot).toEqual({ name: { tr: "Spor", en: "Fitness" }, icon: "run" });
  });

  it.each([
    ["7 times a week", { frequency: { type: "weekly", timesPerWeek: 7 } }, "invalid-settings"],
    ["escalation", { penaltyRule: { type: "points", points: 5, escalation: true } }, "invalid-settings"],
    ["social with points", { penaltyRule: { type: "social", points: 5, socialText: "x", escalation: false } }, "invalid-settings"],
    ["2 photos", { proofRequirements: { minPhotos: 2, maxPhotos: 3, noteRequired: false, cameraOnly: false } }, "invalid-settings"],
    ["an unknown time zone", { timezone: "Mars/Base" }, "invalid-settings"],
    ["a time zone the app does not know", { timezone: "europe/istanbul" }, "invalid-settings"],
    [
      "the first century",
      { startDate: new Date("0050-02-01T00:00:00Z"), endDate: new Date("0050-02-08T00:00:00Z"), timezone: "UTC" },
      "invalid-dates",
    ],
    ["a start in the middle of a day", { startDate: Timestamp.fromMillis(START + 1) }, "invalid-dates"],
    ["a start today", { startDate: Timestamp.fromMillis(startOfDay("20270110", ZONE)) }, "invalid-dates"],
    ["2 days", { endDate: Timestamp.fromMillis(startOfDay("20270113", ZONE)) }, "invalid-dates"],
    ["a retired category", { categoryId: "old" }, "category-inactive"],
    ["a missing category", { categoryId: "ghost" }, "category-inactive"],
    ["a stranger as moderator", { moderatorId: "zed" }, "moderator-unavailable"],
    ["a missing moderator", { moderatorId: "ghost" }, "moderator-unavailable"],
  ])("refuses what the rules let through: %s", async (_label, change, error) => {
    expect(await errorOf(publish(["ali"], change))).toBe(error);
    // Nothing was written.
    expect((await challenge()).status).toBe("draft");
    for (const name of ["challengeParticipants", "challengeInvites", "inviteCodes"]) {
      expect((await db.collection(name).get()).size).toBe(0);
    }
  });

  it("D5: only friends with an active account; the error names the person", async () => {
    await db.doc("challenges/c1").set(draft());
    const attempt = (inviteeIds: unknown) => call(publishHandler(), "own", { challengeId: "c1", inviteeIds });
    await expect(attempt(["ali", "zed"])).rejects.toMatchObject({ message: "not-friends", details: { userId: "zed" } });
    await relate("own", "ali", "blocked");
    expect(await errorOf(attempt(["ali"]))).toBe("not-friends");
    await relate("own", "bob", "pending");
    expect(await errorOf(attempt(["bob"]))).toBe("not-friends");
    await user("eve", { status: "banned" });
    expect(await errorOf(attempt(["eve"]))).toBe("not-friends");
    expect(await errorOf(attempt(["mod"]))).toBe("already-member");
    expect(await errorOf(attempt("ali"))).toBe("invalid-inviteeIds");
    expect(await errorOf(attempt(Array.from({ length: 21 }, (_, i) => `u${i}`)))).toBe("invalid-inviteeIds");
    expect(await errorOf(attempt(["ali/x"]))).toBe("invalid-inviteeIds");
  });

  it("tries another code when one is taken, five times", async () => {
    await db.doc("inviteCodes/AAAAAA").set({ challengeId: "other" });
    await db.doc("challenges/c1").set(draft());
    const codes = ["AAAAAA", "AAAAAA", "BBBBBB"];
    const data = { challengeId: "c1", inviteeIds: [] };
    expect(await call(publishHandler(() => codes.shift()!), "own", data)).toEqual({ inviteCode: "BBBBBB" });
    await db.doc("challenges/c2").set(draft());
    let tries = 0;
    const taken = publishHandler(() => (tries++, "AAAAAA"));
    await expect(call(taken, "own", { ...data, challengeId: "c2" })).rejects.toThrow("no free invite code");
    expect(tries).toBe(5);
    expect(await get("inviteCodes/AAAAAA")).toEqual({ challengeId: "other" });
  });

  it("refuses a challenge that is over", async () => {
    await db.doc("challenges/c1").set(draft({ status: "cancelled" }));
    expect(await errorOf(call(publishHandler(), "own", { challengeId: "c1", inviteeIds: [] }))).toBe("challenge-not-open");
  });
});

describe("updateChallenge", () => {
  const update = (change: object, now = NOW) =>
    call(updateChallengeHandler, "own", { challengeId: "c1", settings: settings(change) }, now);

  it("BR-15: new terms for everyone but the owner; open invites show the new dates", async () => {
    await publish(["ali", "bob"]);
    await accept("ali");
    expect(await update({ lastDay: "20270120", title: "Evening run" })).toEqual({ termsVersion: 2 });
    const c = await challenge();
    expect(c).toMatchObject({ termsVersion: 2, title: "Evening run", status: "pending" });
    expect(c.endDate.toMillis()).toBe(startOfDay("20270121", ZONE));
    expect((await participant("own"))?.acceptedTermsVersion).toBe(2);
    expect((await participant("ali"))?.acceptedTermsVersion).toBe(1);
    expect((await invite("bob"))?.challengeSnapshot).toMatchObject({ title: "Evening run", endDate: c.endDate });
    // Already answered: stays as it was.
    expect((await invite("ali"))?.challengeSnapshot.title).toBe("Morning run");
  });

  it("title, description, category and seats are not terms", async () => {
    await publish();
    expect(await update({ title: "X Y Z", description: null, categoryId: "reading", maxParticipants: 5 })).toEqual({
      termsVersion: 1,
    });
    expect(await challenge()).toMatchObject({
      categorySnapshot: { name: { tr: "Okuma", en: "Reading" }, icon: "book" },
      description: null,
      maxParticipants: 5,
    });
  });

  it("without a change nothing is written", async () => {
    await publish();
    const before = await challenge();
    expect(await update({})).toEqual({ termsVersion: 1 });
    expect(await challenge()).toEqual(before);
  });

  it("the time zone keeps the days and moves the instants (BR-04)", async () => {
    await publish();
    await update({ timezone: "Europe/Berlin" });
    expect((await challenge()).startDate.toMillis()).toBe(startOfDay("20270111", "Europe/Berlin"));
  });

  it("a retired category may stay but not be chosen", async () => {
    await publish();
    await db.doc("challengeCategories/fitness").update({ isActive: false });
    expect(await errorOf(update({ rules: "Other" }))).toBeNull();
    expect(await errorOf(update({ categoryId: "old" }))).toBe("category-inactive");
  });

  it("seats cannot go below the players", async () => {
    const code = await publish();
    await join("ali", code);
    await join("bob", code);
    await expect(update({ maxParticipants: 2 })).rejects.toMatchObject({
      message: "invalid-settings",
      details: { field: "maxParticipants" },
    });
    expect(await errorOf(update({ maxParticipants: 3 }))).toBeNull();
  });

  it("§6.3: a new moderator is asked, the old one is out", async () => {
    await publish(["bob"]);
    await accept("mod");
    expect((await challenge()).memberIds).toEqual(["mod", "own"]);
    await update({ moderatorId: "bob" });
    expect(await challenge()).toMatchObject({ moderatorId: "bob", moderatorAccepted: false, memberIds: ["own"] });
    expect(await participant("mod")).toBeUndefined();
    expect(await invite("bob")).toMatchObject({ role: "moderator", status: "pending", sendCount: 2 });
    await expectConsistent();
  });

  it("a moderator must be a friend; an unavailable one who stays does not get in the way", async () => {
    await publish();
    await expect(update({ moderatorId: "zed" })).rejects.toMatchObject({
      message: "moderator-unavailable",
      details: { userId: "zed" },
    });
    await relate("own", "mod", "blocked");
    expect(await errorOf(update({ title: "Evening run" }))).toBeNull();
  });

  it("checks everything again", async () => {
    await publish();
    expect(await errorOf(update({ title: "x" }))).toBe("invalid-settings");
    expect(await errorOf(update({ firstDay: "20270110" }))).toBe("invalid-dates");
    expect(await errorOf(call(updateChallengeHandler, "own", { challengeId: "c1" }))).toBe("invalid-settings");
  });

  it("is over once the start has come, even if the scheduler is late", async () => {
    await publish();
    const later = { firstDay: "20270120", lastDay: "20270125" };
    expect(await errorOf(update(later, START))).toBe("challenge-not-open");
    expect(await errorOf(update(later, START - 1))).toBeNull();
  });

  it("an edit that leaves the dates alone is over as well, not a problem with the dates", async () => {
    await join("ali", await publish());
    await accept("mod");
    expect(await errorOf(update({ title: "Other" }, START))).toBe("challenge-not-open");
    await runDailyChallengeTick(db, START);
    expect(await errorOf(update({ title: "Other" }, START))).toBe("challenge-not-open");
  });

  it("saves every setting", async () => {
    await publish();
    const change = {
      title: "Reading",
      description: "In the evening",
      categoryId: "reading",
      rules: "Show the page",
      allowModeratorAsPlayer: true,
      timezone: "Europe/Berlin",
      frequency: { type: "weekly", timesPerWeek: 3 },
      checkInWindow: { startMinute: 60, endMinute: 120 },
      proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: true, cameraOnly: true },
      penaltyRule: { type: "both", points: 7, socialText: "Coffee", escalation: false },
      maxParticipants: 4,
    };
    await update({ ...change, moderatorId: "bob", firstDay: "20270112", lastDay: "20270118" });
    expect(await challenge()).toMatchObject({
      ...change,
      moderatorId: "bob",
      startDate: Timestamp.fromMillis(startOfDay("20270112", "Europe/Berlin")),
      endDate: Timestamp.fromMillis(startOfDay("20270119", "Europe/Berlin")),
    });
  });

  it("a draft is not edited here", async () => {
    await db.doc("challenges/c1").set(draft());
    expect(await errorOf(update({ title: "Other" }))).toBe("challenge-not-open");
  });
});

describe("inviteToChallenge, withdrawInvite", () => {
  const send = (...inviteeIds: string[]) => call(inviteToChallengeHandler, "own", { challengeId: "c1", inviteeIds });

  it("answers per person", async () => {
    await publish(["ali"]);
    await accept("ali");
    await publish([], {}, "c2");
    expect(await send("ali", "bob", "zed", "ghost", "mod")).toEqual({
      results: [
        { userId: "ali", error: "already-member" },
        { userId: "bob", error: null },
        { userId: "zed", error: "not-friends" },
        { userId: "ghost", error: "not-friends" },
        { userId: "mod", error: "already-member" },
      ],
    });
    expect((await invite("bob"))?.status).toBe("pending");
    expect(await invite("zed")).toBeUndefined();
  });

  it("several people at once", async () => {
    await publish();
    await send("ali", "bob");
    expect([(await invite("ali"))?.status, (await invite("bob"))?.status]).toEqual(["pending", "pending"]);
  });

  it("an invite sent again shows the current settings", async () => {
    await publish(["ali"]);
    await call(withdrawInviteHandler, "own", { challengeId: "c1", inviteeId: "ali" });
    await call(updateChallengeHandler, "own", { challengeId: "c1", settings: settings({ title: "Evening run" }) });
    await send("ali");
    expect((await invite("ali"))?.challengeSnapshot.title).toBe("Evening run");
  });

  it("D6: declined is declined, and three times is the limit", async () => {
    await publish(["ali", "bob"]);
    await decline("ali");
    expect(await send("ali")).toEqual({ results: [{ userId: "ali", error: "invite-declined" }] });
    const withdraw = () => call(withdrawInviteHandler, "own", { challengeId: "c1", inviteeId: "bob" });
    for (let i = 0; i < 2; i++) {
      await withdraw();
      expect(await send("bob")).toEqual({ results: [{ userId: "bob", error: null }] });
    }
    await withdraw();
    expect(await invite("bob")).toMatchObject({ status: "expired", sendCount: 3 });
    expect(await send("bob")).toEqual({ results: [{ userId: "bob", error: "invite-limit" }] });
  });

  it("the moderator invite cannot be withdrawn", async () => {
    await publish();
    expect(await errorOf(call(withdrawInviteHandler, "own", { challengeId: "c1", inviteeId: "mod" }))).toBe("invite-not-found");
  });

  it("closes with the start", async () => {
    await publish(["ali"]);
    const late = (handler: ChallengeHandler<unknown>, data: object) =>
      errorOf(call(handler, "own", { challengeId: "c1", ...data }, START));
    expect(await late(inviteToChallengeHandler, { inviteeIds: ["bob"] })).toBe("challenge-not-open");
    expect(await late(withdrawInviteHandler, { inviteeId: "ali" })).toBe("challenge-not-open");
  });
});

describe("respondToInvite", () => {
  it("a player and a moderator accept", async () => {
    await publish(["ali"]);
    await accept("ali");
    await accept("mod");
    expect(await challenge()).toMatchObject({
      participantCount: 2,
      memberIds: ["ali", "mod", "own"],
      moderatorAccepted: true,
    });
    expect((await participant("mod"))?.role).toBe("moderator");
    expect((await invite("ali"))?.status).toBe("accepted");
    expect(await errorOf(accept("ali"))).toBe("already-member");
  });

  it("declining works twice and does not start anything", async () => {
    await publish();
    await decline("mod");
    await decline("mod");
    expect(await invite("mod")).toMatchObject({ status: "declined", declinedRoles: ["moderator"] });
    expect(await challenge()).toMatchObject({ status: "pending", moderatorAccepted: false });
  });

  it("an answer must be yes or no; a decline names what it is about", async () => {
    await publish(["ali"]);
    const respond = (data: object) => errorOf(call(respondToInviteHandler, "ali", { challengeId: "c1", ...data }));
    expect(await respond({})).toBe("invalid-accept");
    expect(await respond({ accept: "true", termsVersion: 1 })).toBe("invalid-accept");
    expect(await respond({ accept: false })).toBe("invalid-role");
    expect((await invite("ali"))?.status).toBe("pending");
  });

  it("declining to play does not decline to moderate", async () => {
    const appoint = () =>
      call(updateChallengeHandler, "own", { challengeId: "c1", settings: settings({ moderatorId: "ali" }) });
    await publish(["ali"]);
    await decline("ali");
    await appoint();
    // The first answer was lost and is sent again.
    await decline("ali");
    expect(await invite("ali")).toMatchObject({ role: "moderator", status: "pending", declinedRoles: ["player"] });
    // Bob still sees the invite to play when he taps "decline".
    await call(inviteToChallengeHandler, "own", { challengeId: "c1", inviteeIds: ["bob"] });
    await call(updateChallengeHandler, "own", { challengeId: "c1", settings: settings({ moderatorId: "bob" }) });
    expect(await errorOf(decline("bob"))).toBe("terms-changed");
    expect(await invite("bob")).toMatchObject({ role: "moderator", status: "pending", declinedRoles: [] });
  });

  it("answers may be repeated after the start", async () => {
    const code = await publish(["ali", "bob"]);
    await accept("ali");
    await decline("bob");
    await join("eve", code);
    const late = { challengeId: "c1", accept: true, termsVersion: 1 };
    expect(await errorOf(call(respondToInviteHandler, "ali", late, START))).toBe("already-member");
    expect(await errorOf(decline("bob", "player", START))).toBeNull();
    expect(await errorOf(join("eve", code, 1, START))).toBe("already-member");
    for (const data of [{ code }, { challengeId: "c1" }]) {
      expect(await call(previewHandler, "eve", data, START)).toMatchObject({ isMember: true });
    }
  });

  it("old terms are refused, the new ones accepted", async () => {
    await publish(["ali"]);
    await call(updateChallengeHandler, "own", { challengeId: "c1", settings: settings({ rules: "Other" }) });
    expect(await errorOf(accept("ali", 1))).toBe("terms-changed");
    await accept("ali", 2);
    expect((await participant("ali"))?.acceptedTermsVersion).toBe(2);
    expect(await errorOf(call(respondToInviteHandler, "bob", { challengeId: "c1", accept: true }))).toBe("invalid-termsVersion");
  });

  it("BR-14: a block closes the invite, but declining is free; ending the friendship changes nothing", async () => {
    await publish(["ali", "bob"]);
    await relate("own", "ali", "blocked");
    expect(await errorOf(accept("ali"))).toBe("invite-not-found");
    await decline("ali");
    await db.doc(friendshipPath("own", "bob")).delete();
    expect(await errorOf(accept("bob"))).toBeNull();
  });

  it("without an invite, for a missing challenge, or after the start", async () => {
    await publish(["ali"]);
    expect(await errorOf(accept("zed"))).toBe("invite-not-found");
    expect(await errorOf(accept("zed", 1, "ghost"))).toBe("invite-not-found");
    const late = { challengeId: "c1", accept: true, termsVersion: 1 };
    expect(await errorOf(call(respondToInviteHandler, "ali", late, START))).toBe("challenge-not-open");
  });
});

describe("joinChallengeByCode, previewChallenge", () => {
  const preview = (uid: string, data: object, now = NOW) => call(previewHandler, uid, data, now);

  it("a stranger previews and joins", async () => {
    const code = await publish();
    const p = await preview("zed", { code: ` ${code.toLowerCase()} ` });
    expect(p).toEqual({
      challengeId: "c1",
      ...settings(),
      categoryId: undefined,
      moderatorId: undefined,
      firstDay: undefined,
      lastDay: undefined,
      categorySnapshot: { name: { tr: "Spor", en: "Fitness" }, icon: "run" },
      startMs: START,
      endMs: END,
      participantCount: 1,
      moderatorAccepted: false,
      termsVersion: 1,
      owner: { username: "own", displayName: "Name own", photoUrl: null },
      moderator: { username: "mod", displayName: "Name mod", photoUrl: null },
      isMember: false,
      inviteRole: null,
    });
    // Neither the code nor anybody's ID leaves the server.
    expect(JSON.stringify(p)).not.toContain(code);
    expect(Object.keys(p)).not.toEqual(expect.arrayContaining(["ownerId", "moderatorId", "memberIds"]));
    expect(await join("zed", code)).toEqual({ challengeId: "c1" });
    expect(await participant("zed")).toMatchObject({ role: "player", status: "active" });
    await expectConsistent();
    await expect(join("zed", code)).rejects.toMatchObject({ message: "already-member", details: { challengeId: "c1" } });
    expect((await preview("zed", { code })).isMember).toBe(true);
  });

  it("wrong, blocked and closed codes look the same", async () => {
    const code = await publish();
    await relate("own", "zed", "blocked");
    const both = async (uid: string, input: unknown, now = NOW) => [
      await errorOf(preview(uid, { code: input }, now)),
      await errorOf(call(joinByCodeHandler, uid, { code: input, termsVersion: 1 }, now)),
    ];
    const invalid = ["invalid-code", "invalid-code"];
    expect(await both("zed", code)).toEqual(invalid);
    expect(await both("ali", "ABC234")).toEqual(invalid);
    expect(await both("ali", "a/b")).toEqual(invalid);
    expect(await both("ali", 5)).toEqual(invalid);
    expect(await both("ali", code, START)).toEqual(invalid);
    await db.doc("challenges/c1").update({ status: "cancelled" });
    expect(await both("ali", code)).toEqual(invalid);
  });

  it("uses up an open player invite, so a removed player cannot return with it", async () => {
    const code = await publish(["ali"]);
    await join("ali", code);
    expect((await invite("ali"))?.status).toBe("accepted");
    await call(removeParticipantHandler, "own", { challengeId: "c1", userId: "ali" });
    expect(await errorOf(join("ali", code))).toBe("removed-from-challenge");
    expect(await errorOf(preview("ali", { code }))).toBe("removed-from-challenge");
    expect(await errorOf(accept("ali"))).toBe("invite-not-found");
    // Unless they are invited again.
    await call(inviteToChallengeHandler, "own", { challengeId: "c1", inviteeIds: ["ali"] });
    await accept("ali");
    expect((await participant("ali"))?.status).toBe("active");
  });

  it("the moderator is sent to the invite", async () => {
    const code = await publish();
    await expect(join("mod", code)).rejects.toMatchObject({
      message: "use-moderator-invite",
      details: { challengeId: "c1" },
    });
    expect((await preview("mod", { code })).inviteRole).toBe("moderator");
    await decline("mod");
    await join("mod", code);
    expect((await participant("mod"))?.role).toBe("player");
  });

  it("whoever was removed and is then asked to moderate sees that invite", async () => {
    const code = await publish();
    await join("ali", code);
    await call(removeParticipantHandler, "own", { challengeId: "c1", userId: "ali" });
    await call(updateChallengeHandler, "own", { challengeId: "c1", settings: settings({ moderatorId: "ali" }) });
    expect(await errorOf(join("ali", code))).toBe("use-moderator-invite");
    expect(await preview("ali", { code })).toMatchObject({ inviteRole: "moderator" });
  });

  it("an invitee previews without the code", async () => {
    await publish(["ali"]);
    expect(await preview("ali", { challengeId: "c1" })).toMatchObject({ inviteRole: "player", isMember: false });
    expect(await errorOf(preview("zed", { challengeId: "c1" }))).toBe("invite-not-found");
    expect(await errorOf(preview("zed", { challengeId: "ghost" }))).toBe("invite-not-found");
    expect(await errorOf(preview("ali", { challengeId: "c1" }, START))).toBe("challenge-not-open");
    await relate("own", "ali", "blocked");
    expect(await errorOf(preview("ali", { challengeId: "c1" }))).toBe("invite-not-found");
    await decline("ali");
    await relate("own", "ali");
    expect(await errorOf(preview("ali", { challengeId: "c1" }))).toBe("invite-not-found");
  });

  it("shows a deleted moderator as nobody", async () => {
    const code = await publish();
    await db.doc("users/mod").delete();
    expect((await preview("zed", { code })).moderator).toEqual({ username: null, displayName: "", photoUrl: null });
  });

  it("the last seat goes to exactly one of many", async () => {
    const code = await publish([], { maxParticipants: 2 });
    const results = await Promise.all(["ali", "bob", "eve", "zed"].map((uid) => errorOf(join(uid, code))));
    expect(results.filter((r) => r === null)).toHaveLength(1);
    expect(results.filter((r) => r === "challenge-full")).toHaveLength(3);
    expect((await challenge()).participantCount).toBe(2);
    await expectConsistent();
  });

  it("many can join at once when there is room", async () => {
    const code = await publish();
    expect(await Promise.all(["ali", "bob", "eve", "zed"].map((uid) => errorOf(join(uid, code))))).toEqual([
      null,
      null,
      null,
      null,
    ]);
    expect((await challenge()).participantCount).toBe(5);
    await expectConsistent();
  });
});

describe("leaveChallenge, removeParticipant", () => {
  const leave = (uid: string, now = NOW) => call(leaveChallengeHandler, uid, { challengeId: "c1" }, now);

  it("before the start the record is deleted, again is fine", async () => {
    const code = await publish();
    await join("ali", code);
    await leave("ali");
    expect(await participant("ali")).toBeUndefined();
    await expectConsistent();
    await leave("ali");
    await leave("zed");
    expect(await errorOf(call(leaveChallengeHandler, "zed", { challengeId: "ghost" }))).toBeNull();
    await join("ali", code);
    await expectConsistent();
  });

  it("leaving works between the start and the scheduler", async () => {
    await join("ali", await publish());
    await leave("ali", START + 1);
    expect(await participant("ali")).toBeUndefined();
  });

  it("the owner has to cancel; a removed record stays", async () => {
    await join("ali", await publish());
    expect(await errorOf(leave("own"))).toBe("not-allowed");
    await call(removeParticipantHandler, "own", { challengeId: "c1", userId: "ali" });
    await leave("ali");
    expect((await participant("ali"))?.status).toBe("removed");
    await expectConsistent();
  });

  it("removing: not after the start, not the moderator", async () => {
    await join("ali", await publish());
    await accept("mod");
    const remove = (userId: string, now = NOW) =>
      errorOf(call(removeParticipantHandler, "own", { challengeId: "c1", userId }, now));
    expect(await remove("mod")).toBe("not-allowed");
    expect(await remove("own")).toBe("not-allowed");
    expect(await remove("ali", START)).toBe("challenge-not-open");
    expect(await remove("ali")).toBeNull();
    expect(await remove("ali")).toBeNull();
  });

  it("not once the last day is over, though the challenge is still active (D13)", async () => {
    const code = await publish();
    await join("ali", code);
    await join("bob", code);
    await db.doc("challenges/c1").update({ status: "active" });
    await leave("ali", END - 1);
    expect((await participant("ali"))?.status).toBe("left");
    expect(await errorOf(leave("bob", END))).toBe("challenge-not-open");
    expect((await participant("bob"))?.status).toBe("active");
    // Whoever is gone already may ask again.
    expect(await errorOf(leave("ali", END))).toBeNull();
  });

  it("not from a frozen or finished challenge", async () => {
    await join("ali", await publish());
    for (const status of ["frozen", "completed", "cancelled"]) {
      await db.doc("challenges/c1").update({ status });
      expect(await errorOf(leave("ali"))).toBe("challenge-not-open");
    }
  });
});

describe("dailyChallengeTick (BR-17)", () => {
  const joined = async (uid: string) => (await get(`users/${uid}`))?.stats.challengesJoined;

  it("starts at the first moment of the first day, once", async () => {
    const code = await publish();
    await accept("mod");
    await join("ali", code);
    expect(await runDailyChallengeTick(db, START - 1)).toEqual({ started: [], cancelled: [] });
    expect(await runDailyChallengeTick(db, START)).toEqual({ started: ["c1"], cancelled: [] });
    expect(await challenge()).toMatchObject({ status: "active", startedAt: Timestamp.fromMillis(START) });
    // Only players count as having joined.
    expect(await Promise.all(["own", "ali", "mod"].map(joined))).toEqual([1, 1, 0]);
    expect(await runDailyChallengeTick(db, START)).toEqual({ started: [], cancelled: [] });
    expect(await joined("ali")).toBe(1);
    // Now leaving is recorded, for the owner too.
    await call(leaveChallengeHandler, "own", { challengeId: "c1" }, START);
    expect((await participant("own"))?.status).toBe("left");
    await expectConsistent();
  });

  it("two runs at the same time count once", async () => {
    await join("ali", await publish());
    await accept("mod");
    const runs = await Promise.all([1, 2, 3].map(() => runDailyChallengeTick(db, START)));
    expect(runs.flatMap((r) => r.started)).toEqual(["c1"]);
    expect(await joined("ali")).toBe(1);
  });

  it.each([
    ["moderator_missing", async () => void (await join("ali", await publish()))],
    [
      "moderator_missing",
      async () => {
        await join("ali", await publish());
        await accept("mod");
        await user("mod", { status: "banned" });
      },
    ],
    ["not_enough_players", async () => void (await publish().then(() => accept("mod")))],
    [
      "not_enough_players",
      async () => {
        await join("ali", await publish());
        await accept("mod");
        await user("ali", { status: "suspended" });
      },
    ],
  ])("cancels: %s", async (reason, arrange) => {
    await arrange();
    expect(await runDailyChallengeTick(db, START)).toEqual({ started: [], cancelled: ["c1"] });
    expect(await challenge()).toMatchObject({ status: "cancelled", cancelReason: reason });
    expect(await joined("own")).toBe(0);
  });

  it("a broken challenge does not stop the others, and is reported", async () => {
    const ids = ["a", "b", "c", "d", "e"];
    for (const id of ids) {
      await publish([], { moderatorId: "own", allowModeratorAsPlayer: true }, id);
      await join("ali", (await challenge(id)).inviteCode);
    }
    // A participant whose uid cannot be a document ID.
    await db.doc("challengeParticipants/b_x").set({ challengeId: "b", userId: "x//y", role: "player", status: "active" });
    await expect(runDailyChallengeTick(db, START, 2)).rejects.toThrow("1 challenge(s) failed");
    const statuses = await Promise.all(ids.map(async (id) => (await challenge(id)).status));
    expect(statuses).toEqual(["active", "pending", "active", "active", "active"]);
  });

  it("leaves alone what was moved to a later date in the meantime", async () => {
    await publish();
    expect(await startOrCancel(db, "c1", START - 1)).toBeNull();
    expect((await challenge()).status).toBe("pending");
  });

  it("an edit that races with the start either wins or is refused", async () => {
    await join("ali", await publish());
    await accept("mod");
    const move = { challengeId: "c1", settings: settings({ firstDay: "20270120", lastDay: "20270125" }) };
    const [edit] = await Promise.all([
      errorOf(call(updateChallengeHandler, "own", move, START - 1)),
      runDailyChallengeTick(db, START),
    ]);
    const c = await challenge();
    const moved = c.startDate.toMillis() !== START;
    expect([edit, c.status, moved]).toEqual(edit === null ? [null, "pending", true] : ["challenge-not-open", "active", false]);
    await expectConsistent();
  });
});

describe("onChallengeStatusChange (BR-18)", () => {
  it("expires open invites and frees the code, twice without harm", async () => {
    const code = await publish(["ali", "bob"]);
    await accept("ali");
    await decline("bob");
    await closeInvites(db, "c1", code);
    expect(await Promise.all(["mod", "ali", "bob"].map(async (u) => (await invite(u))?.status))).toEqual([
      "expired",
      "accepted",
      "declined",
    ]);
    expect(await get(`inviteCodes/${code}`)).toBeUndefined();
    await db.doc(`inviteCodes/${code}`).set({ challengeId: "other" });
    await closeInvites(db, "c1", code);
    expect(await get(`inviteCodes/${code}`)).toEqual({ challengeId: "other" });
    await expect(closeInvites(db, "c1", null)).resolves.toBeUndefined();
  });
});

describe("onUserUpdate (BR-19)", () => {
  it("copies the current profile to every record, in pages", async () => {
    for (const id of ["a", "b", "c"]) await join("ali", await publish([], {}, id));
    await user("ali", { displayName: "New", photoUrl: "https://x" });
    await refreshUserSnapshots(db, "ali", 2);
    for (const id of ["a", "b", "c"]) {
      expect((await participant("ali", id))?.userSnapshot).toEqual({
        username: "ali",
        displayName: "New",
        photoUrl: "https://x",
      });
      expect((await participant("own", id))?.userSnapshot.displayName).toBe("Name own");
    }
  });

  it("a late event does not undo the anonymization", async () => {
    await publish();
    await db.doc("users/own").delete();
    await db.doc(participantPath("c1", "own")).update({ userSnapshot: { username: null, displayName: "", photoUrl: null } });
    await refreshUserSnapshots(db, "own");
    expect((await participant("own"))?.userSnapshot.displayName).toBe("");
  });
});

describe("onUserDelete (BR-20)", () => {
  const anonymous = { username: null, displayName: "", photoUrl: null };
  const remove = async (uid: string) => {
    await deleteUserData(db, bucket, uid);
    // Running again changes nothing and does not fail.
    await deleteUserData(db, bucket, uid);
  };

  it("row 1: drafts are deleted, also the ones the owner deleted before", async () => {
    await db.doc("challenges/d1").set(draft());
    await db.doc("challenges/d2").set(draft({ status: "cancelled" }));
    await db.doc("challenges/d3").set(draft({ ownerId: "ali", moderatorId: "own" }));
    await remove("own");
    expect((await db.collection("challenges").get()).docs.map((d) => d.id)).toEqual(["d3"]);
  });

  it("row 2: a pending challenge of theirs is cancelled", async () => {
    await publish(["ali"]);
    await accept("ali");
    await remove("own");
    expect(await challenge()).toMatchObject({ status: "cancelled", cancelReason: "owner_deleted" });
    expect((await participant("own"))?.userSnapshot).toEqual(anonymous);
    expect((await participant("ali"))?.userSnapshot.displayName).toBe("Name ali");
  });

  it("row 3: a pending challenge of somebody else forgets them", async () => {
    await publish(["ali", "bob"]);
    await accept("ali");
    await accept("mod");
    await remove("ali");
    expect(await participant("ali")).toBeUndefined();
    await expectConsistent();
    await remove("mod");
    expect(await participant("mod")).toBeUndefined();
    expect(await challenge()).toMatchObject({ moderatorAccepted: false, status: "pending" });
    await expectConsistent();
    expect(await errorOf(call(updateChallengeHandler, "own", { challengeId: "c1", settings: settings({ moderatorId: "bob" }) }))).toBeNull();
  });

  it.each(["active", "frozen"])("row 4: %s goes on without them", async (status) => {
    const code = await publish();
    await accept("mod");
    await join("ali", code);
    await runDailyChallengeTick(db, START);
    await db.doc("challenges/c1").update({ status });
    await remove("ali");
    expect(await participant("ali")).toMatchObject({ status: "left", userSnapshot: anonymous });
    await remove("mod");
    expect(await participant("mod")).toMatchObject({ status: "left", userSnapshot: anonymous });
    await remove("own");
    expect(await participant("own")).toMatchObject({ status: "left", userSnapshot: anonymous });
    expect(await challenge()).toMatchObject({ status, moderatorId: "mod", ownerId: "own" });
    await expectConsistent();
  });

  it.each(["completed", "cancelled"])("row 5: %s keeps an anonymous record", async (status) => {
    await join("ali", await publish());
    await db.doc("challenges/c1").update({ status });
    await remove("ali");
    await remove("own");
    for (const uid of ["ali", "own"]) {
      expect(await participant(uid)).toMatchObject({ status: "active", userSnapshot: anonymous });
    }
    expect((await challenge()).status).toBe(status);
  });

  it("a removed or departed member stays that way, anonymously", async () => {
    const code = await publish();
    await accept("mod");
    for (const uid of ["ali", "bob", "eve"]) await join(uid, code);
    await call(removeParticipantHandler, "own", { challengeId: "c1", userId: "eve" });
    await runDailyChallengeTick(db, START);
    await call(leaveChallengeHandler, "ali", { challengeId: "c1" }, START);
    await remove("ali");
    await remove("eve");
    expect(await participant("ali")).toMatchObject({ status: "left", userSnapshot: anonymous });
    expect(await participant("eve")).toMatchObject({ status: "removed", userSnapshot: anonymous });
    await expectConsistent();
  });

  it("row 6: invites they sent or received are deleted", async () => {
    await publish(["ali", "bob"]);
    await publish(["own"], { moderatorId: "ali" }, "c2", "ali");
    await relate("ali", "bob");
    await remove("ali");
    expect((await db.collection("challengeInvites").get()).docs.map((d) => d.id).sort()).toEqual(["c1_bob", "c1_mod"]);
    await remove("own");
    expect((await db.collection("challengeInvites").get()).size).toBe(0);
  });

  it("row 6: also when there are more than fit into one batch", async () => {
    await publish(["ali", "bob"]);
    await publish(["own"], { moderatorId: "ali" }, "c2", "ali");
    await relate("bob", "own");
    await publish(["own"], { moderatorId: "bob" }, "c3", "bob");
    await deleteInvites(db, "own", 1);
    expect((await db.collection("challengeInvites").get()).size).toBe(0);
  });

  it("afterwards nothing can be written for them", async () => {
    const code = await publish(["ali"]);
    await remove("ali");
    expect(await errorOf(join("ali", code))).toBe("account-missing");
    expect(await call(inviteToChallengeHandler, "own", { challengeId: "c1", inviteeIds: ["ali"] })).toEqual({
      results: [{ userId: "ali", error: "not-friends" }],
    });
  });

  it("a challenge that fails does not stop the others", async () => {
    await publish([], {}, "c1");
    await publish([], {}, "c2");
    await db.doc("challengeParticipants/bad").set({ challengeId: "x//y", userId: "own", status: "active" });
    await expect(deleteUserData(db, bucket, "own")).rejects.toThrow("cleanup failed");
    for (const id of ["c1", "c2"]) expect((await challenge(id)).status).toBe("cancelled");
    expect((await db.collection("challengeInvites").get()).size).toBe(0);
  });
});
