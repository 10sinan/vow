/**
 * What follows from a suspension that ends, a ban and a deleted account
 * (modules/admin BR-17, BR-19, BR-20, BR-25), against the Firestore emulator:
 * `npm run test:emulator`.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { removeBanned } from "./data/accountCleanup";
import { startOfDay } from "./domain/calendar";
import { invitePath, participantPath } from "./paths";
import { runTick, startOrCancel } from "./scheduled/dailyChallengeTick";
import { endSuspensions } from "./scheduled/endSuspensions";
import { deleteUserData } from "./triggers/onUserDelete";
import { handleUserUpdate } from "./triggers/onUserUpdate";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = () => getStorage().bucket();

const ZONE = "Europe/Istanbul";
const HOUR = 3_600_000;
const START = startOfDay("20270111", ZONE);
const END = startOfDay("20270118", ZONE);
const NOW = Date.parse("2027-01-12T09:00:00Z");
const at = Timestamp.fromMillis;

const get = async (path: string): Promise<DocumentData | undefined> => (await db.doc(path).get()).data();
const user = async (uid: string, change: object = {}) => {
  await db.doc(`users/${uid}`).set({
    uid,
    username: uid,
    displayName: `Name ${uid}`,
    photoUrl: null,
    status: "active",
    globalRole: "user",
    stats: { challengesJoined: 0, challengesWon: 0, totalApproved: 0, totalScore: 0 },
    ...change,
  });
  await db.doc(`users/${uid}/private/data`).set({ email: `${uid}@x.co`, fcmTokens: [] });
};
const participant = (uid: string, change: object = {}, id = "c1") =>
  db.doc(participantPath(id, uid)).set({
    challengeId: id,
    userId: uid,
    role: "player",
    status: "active",
    acceptedTermsVersion: 1,
    userSnapshot: { username: uid, displayName: `Name ${uid}`, photoUrl: null },
    score: 25,
    ...change,
  });
const invite = (uid: string, change: object = {}, id = "c1") =>
  db.doc(invitePath(id, uid)).set({
    challengeId: id,
    inviterId: "own",
    inviteeId: uid,
    role: "player",
    status: "pending",
    sendCount: 1,
    declinedRoles: [],
    ...change,
  });
/** own plays and owns, mod moderates, ali and bob play. */
async function challenge(status: string, change: object = {}, id = "c1") {
  await Promise.all([
    db.doc(`challenges/${id}`).set({
      title: "Morning run",
      ownerId: "own",
      moderatorId: "mod",
      moderatorAccepted: true,
      allowModeratorAsPlayer: false,
      maxParticipants: 10,
      termsVersion: 1,
      status,
      startDate: at(START),
      startedAt: at(START),
      endDate: at(END),
      timezone: ZONE,
      frequency: { type: "daily" },
      checkInWindow: { startMinute: 300, endMinute: 1439 },
      memberIds: ["ali", "bob", "mod", "own"],
      participantCount: 3,
      ...change,
    }),
    ...["own", "ali", "bob"].map((uid) => participant(uid, {}, id)),
    participant("mod", { role: "moderator" }, id),
  ]);
}
const c1 = async () => (await get("challenges/c1")) as DocumentData;
const record = (uid: string, id = "c1") => get(participantPath(id, uid));
async function ban(uid: string) {
  await db.doc(`users/${uid}`).update({ status: "banned" });
  await removeBanned(db, uid);
}
/** Everything the cleanup may touch, to compare before and after. */
const everything = async () =>
  Object.fromEntries(
    (await Promise.all(["challenges", "challengeParticipants", "challengeInvites"].map((c) => db.collection(c).get()))).flatMap(
      (list) => list.docs.map((d) => [d.ref.path, d.updateTime.toMillis()]),
    ),
  );

beforeEach(async () => {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: "DELETE" },
  );
  await Promise.all(["own", "mod", "ali", "bob", "eve"].map((uid) => user(uid)));
});
afterAll(() => Promise.all(getApps().map((app) => deleteApp(app))));

describe("a suspension ends (BR-17)", () => {
  const suspend = async (uid: string, untilMs: number) => {
    await db.doc(`users/${uid}`).update({ status: "suspended", suspendedUntil: at(untilMs) });
    await db.doc(`users/${uid}/private/data`).update({ moderation: { status: "suspended", reason: "x", until: at(untilMs) } });
  };

  it("at its time, not before, and only suspensions", async () => {
    await suspend("ali", NOW);
    await suspend("bob", NOW + 1);
    await db.doc("users/eve").update({ status: "banned", suspendedUntil: null });
    expect(await endSuspensions(db, NOW)).toEqual({ reinstated: ["ali"] });
    expect(await get("users/ali")).toMatchObject({ status: "active", suspendedUntil: null });
    expect(await get("users/ali/private/data")).not.toHaveProperty("moderation");
    expect((await get("users/bob"))?.status).toBe("suspended");
    expect((await get("users/eve"))?.status).toBe("banned");
    expect(await endSuspensions(db, NOW)).toEqual({});
  });

  it("page by page", async () => {
    for (const uid of ["own", "mod", "ali", "bob", "eve"]) await suspend(uid, NOW - HOUR);
    expect((await endSuspensions(db, NOW, 2)).reinstated).toHaveLength(5);
  });

  it("first of all: a challenge that starts in the same run finds the account open", async () => {
    await challenge("pending", { startDate: at(NOW) });
    await suspend("mod", NOW);
    expect(await runTick(db, NOW)).toMatchObject({ reinstated: ["mod"], started: ["c1"], cancelled: [] });
  });

  it("one that fails does not stop the rest of the run", async () => {
    await challenge("pending", { startDate: at(NOW) });
    await suspend("eve", NOW);
    const failing = Object.create(db, {
      collection: {
        value: (name: string) => {
          if (name === "users") throw new Error("no index");
          return db.collection(name);
        },
      },
    }) as typeof db;
    await expect(runTick(failing, NOW)).rejects.toThrow("no index");
    expect((await c1()).status).toBe("active");
  });
});

describe("a ban (BR-19)", () => {
  it("the owner of a pending challenge: it is cancelled", async () => {
    await challenge("pending");
    await ban("own");
    expect(await c1()).toMatchObject({ status: "cancelled", cancelReason: "moderation" });
    expect((await record("own"))?.userSnapshot.displayName).toBe("Name own");
  });

  it("a player of a pending challenge: the seat is free again", async () => {
    await challenge("pending");
    await ban("ali");
    expect(await record("ali")).toBeUndefined();
    expect(await c1()).toMatchObject({ status: "pending", participantCount: 2, memberIds: ["bob", "mod", "own"] });
  });

  it("the moderator of a pending challenge: the owner picks another one", async () => {
    await challenge("pending");
    await ban("mod");
    expect(await record("mod")).toBeUndefined();
    expect(await c1()).toMatchObject({ status: "pending", moderatorAccepted: false, memberIds: ["ali", "bob", "own"] });
  });

  it("whoever the owner removed stays removed, or the code would let them in again", async () => {
    await challenge("pending", { memberIds: ["bob", "mod", "own"], participantCount: 2 });
    await participant("ali", { status: "removed" });
    await ban("ali");
    expect((await record("ali"))?.status).toBe("removed");
  });

  it.each(["active", "frozen"])("a player of an %s challenge has left, with name and score", async (status) => {
    await challenge(status);
    await ban("ali");
    expect(await record("ali")).toMatchObject({
      status: "left",
      score: 25,
      userSnapshot: { username: "ali", displayName: "Name ali" },
    });
    expect(await c1()).toMatchObject({ status, moderatorAccepted: true, participantCount: 2, memberIds: ["bob", "mod", "own"] });
  });

  it.each(["active", "frozen"])("the moderator of an %s challenge: it needs a new one", async (status) => {
    await challenge(status);
    await ban("mod");
    expect((await record("mod"))?.status).toBe("left");
    expect(await c1()).toMatchObject({ status, moderatorAccepted: false, participantCount: 3 });
  });

  it("the owner of an active challenge has left, it goes on", async () => {
    await challenge("active");
    await ban("own");
    expect((await record("own"))?.status).toBe("left");
    expect(await c1()).toMatchObject({ status: "active", participantCount: 2 });
  });

  it.each(["completed", "cancelled"])("a %s challenge stays as it is", async (status) => {
    await challenge(status);
    const before = await everything();
    for (const uid of ["own", "mod", "ali"]) await ban(uid);
    expect(await everything()).toEqual(before);
  });

  it("drafts and friendships stay, open invites go, answered ones do not", async () => {
    await db.doc("challenges/d1").set({ status: "draft", ownerId: "own", moderatorId: "mod" });
    await db.doc("friendships/ali_own").set({ userIds: ["ali", "own"], status: "accepted" });
    await challenge("active", { ownerId: "bob" });
    await invite("eve");
    await invite("own", { inviterId: "bob" }, "c2");
    await invite("ali", { status: "accepted" });
    await invite("bob", { inviterId: "ali" }, "c3");
    await ban("own");
    expect(await get("challenges/d1")).toMatchObject({ status: "draft" });
    expect(await get("friendships/ali_own")).toBeDefined();
    expect(await get(invitePath("c1", "eve"))).toBeUndefined();
    expect(await get(invitePath("c2", "own"))).toBeUndefined();
    expect(await get(invitePath("c1", "ali"))).toBeDefined();
    expect(await get(invitePath("c3", "bob"))).toBeDefined();
  });

  it("a second run changes nothing", async () => {
    await challenge("active");
    await challenge("pending", {}, "c2");
    await challenge("pending", { ownerId: "ali", moderatorId: "own" }, "c3");
    await ban("own");
    await ban("mod");
    await ban("ali");
    const before = await everything();
    for (const uid of ["own", "mod", "ali"]) await removeBanned(db, uid);
    expect(await everything()).toEqual(before);
  });

  it("lifted before the cleanup ran: nothing happens; nor for a suspension", async () => {
    await challenge("active");
    await invite("ali", {}, "c2");
    const before = await everything();
    await removeBanned(db, "ali");
    await db.doc("users/ali").update({ status: "suspended" });
    await removeBanned(db, "ali");
    expect(await everything()).toEqual(before);
  });

  it("one challenge that fails does not keep the person in the others", async () => {
    await challenge("active");
    // Cannot be saved without a moderator.
    await db.doc("challenges/bad").set({ status: "pending", ownerId: "bob", termsVersion: 1 });
    await participant("ali", {}, "bad");
    await db.doc("users/ali").update({ status: "banned" });
    await expect(removeBanned(db, "ali")).rejects.toThrow("challenges:");
    expect((await record("ali"))?.status).toBe("left");
  });

  it("while the scheduler starts the challenge: whoever is first, they fit together", async () => {
    await challenge("pending", { startDate: at(NOW) });
    await db.doc("users/own").update({ status: "banned" });
    await Promise.all([startOrCancel(db, "c1", NOW), removeBanned(db, "own")]);
    const after = await c1();
    if (after.status === "active") {
      expect(after.memberIds).toEqual(["ali", "bob", "mod"]);
      expect((await record("own"))?.status).toBe("left");
    } else {
      expect(after).toMatchObject({ status: "cancelled", cancelReason: "moderation" });
    }
  });
});

describe("onUserUpdate", () => {
  const profile = { username: "ali", displayName: "Ali", photoUrl: null, status: "active" };
  const run = async (before: object, after: object) => {
    const done: string[] = [];
    await handleUserUpdate(db, "ali", before, after, {
      refresh: async () => void done.push("refresh"),
      remove: async () => void done.push("remove"),
    });
    return done;
  };

  it("reacts to the profile and to a ban, and to nothing else", async () => {
    expect(await run(profile, { ...profile, stats: {} })).toEqual([]);
    expect(await run(profile, { ...profile, displayName: "Al" })).toEqual(["refresh"]);
    expect(await run(profile, { ...profile, status: "suspended" })).toEqual([]);
    for (const status of ["active", "suspended"]) {
      expect(await run({ ...profile, status }, { ...profile, status: "banned" })).toEqual(["remove"]);
    }
    expect(await run({ ...profile, status: "banned" }, { ...profile, status: "banned", bio: "x" })).toEqual([]);
    expect(await run(profile, { ...profile, displayName: "Al", status: "banned" })).toEqual(["refresh", "remove"]);
  });
});

describe("a deleted account (BR-25)", () => {
  const report = (id: string, change: object) =>
    db.doc(`reports/${id}`).set({ reporterId: "bob", targetType: "user", targetId: "eve", reason: "Rude", status: "open", ...change });
  const action = (id: string, change: object) =>
    db.doc(`moderationActions/${id}`).set({ adminId: "root", subjectId: "eve", account: "warn", reason: "Rude to others", ...change });

  it("what they reported stays without them, what was reported about them closes, reasons go", async () => {
    await report("by", { reporterId: "ali" });
    await report("byClosed", { reporterId: "ali", status: "resolved", resolvedBy: "root" });
    await report("about", { targetId: "ali" });
    await report("aboutClosed", { targetId: "ali", status: "resolved", resolvedBy: "root" });
    await report("sameId", { targetType: "comment", targetId: "ali" });
    await report("other", {});
    await action("a1", { subjectId: "ali" });
    await action("a2", {});
    for (let i = 0; i < 2; i++) await deleteUserData(db, bucket, "ali");

    expect(await get("reports/by")).toMatchObject({ reporterId: null, reason: "Rude", status: "open" });
    expect(await get("reports/byClosed")).toMatchObject({ reporterId: null, status: "resolved" });
    // Nobody decided it, so nobody is told that it was reviewed (BR-11).
    const about = await get("reports/about");
    expect([about?.status, about?.resolvedBy ?? null]).toEqual(["dismissed", null]);
    expect(await get("reports/aboutClosed")).toMatchObject({ status: "resolved", resolvedBy: "root" });
    expect(await get("reports/sameId")).toMatchObject({ status: "open" });
    expect(await get("reports/other")).toMatchObject({ reporterId: "bob", status: "open" });
    expect(await get("moderationActions/a1")).toMatchObject({ subjectId: "ali", reason: null });
    expect(await get("moderationActions/a2")).toMatchObject({ reason: "Rude to others" });
  });
});
