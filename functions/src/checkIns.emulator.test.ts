/**
 * Check-in callables, automatic results, moderator replacement and account
 * cleanup against the Firestore and Storage emulators: `npm run test:emulator`.
 * Who may do what in which status is covered by domain/checkIn.test.ts; this is
 * about documents, files, permissions, transactions and time.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { HttpsError } from "firebase-functions/v2/https";
import { ChallengeHandler } from "./callable/challengeCallable";
import { CheckInHandler } from "./callable/checkInCallable";
import {
  addExtraProofHandler,
  appealCheckInHandler,
  deleteCheckInHandler,
  submitCheckInHandler,
  updateCheckInHandler,
} from "./callable/checkIns";
import { respondToInviteHandler } from "./callable/invites";
import { joinByCodeHandler, previewHandler } from "./callable/joinChallenge";
import { leaveWithFilesHandler } from "./callable/leaveChallenge";
import { replaceModeratorHandler } from "./callable/replaceModerator";
import { reviewCheckInHandler } from "./callable/reviewCheckIn";
import { BucketSource } from "./data/proofFiles";
import { startOfDay } from "./domain/calendar";
import { friendshipPath, invitePath, participantPath } from "./paths";
import { runTick } from "./scheduled/dailyChallengeTick";
import { expireCheckIn, expireCheckIns } from "./scheduled/expireCheckIns";
import { closeInvites } from "./triggers/onChallengeStatusChange";
import { deleteUserData } from "./triggers/onUserDelete";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = () => getStorage().bucket();

const ZONE = "Europe/Istanbul";
const HOUR = 3_600_000;
const TODAY = "20270112";
const NOW = Date.parse("2027-01-12T09:00:00Z"); // 12:00 in Istanbul
const START = startOfDay("20270111", ZONE);
const END = startOfDay("20270121", ZONE);
const ID = `c1_ali_${TODAY}`;

const auth = (uid: string, verified = true) => ({ uid, token: { email_verified: verified } as never });
const call = <T>(handler: CheckInHandler<T>, uid: string, data: object, now = NOW, files: BucketSource = bucket) =>
  handler({ db, bucket: files }, auth(uid), data, now);
const callChallenge = <T>(handler: ChallengeHandler<T>, uid: string, data: object, now = NOW) =>
  handler(db, auth(uid), data, now);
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
const relate = (a: string, b: string, status = "accepted") =>
  db.doc(friendshipPath(a, b)).set({ userIds: [a, b].sort(), requesterId: a, addresseeId: b, status });
const participant = (uid: string, change: object = {}, id = "c1") =>
  db.doc(participantPath(id, uid)).set({
    challengeId: id,
    userId: uid,
    role: "player",
    status: "active",
    acceptedTermsVersion: 1,
    userSnapshot: { username: uid, displayName: `Name ${uid}`, photoUrl: null },
    ...change,
  });
const setChallenge = (change: object = {}, id = "c1") =>
  db.doc(`challenges/${id}`).set({
    title: "Run",
    description: null,
    rules: "Show it",
    ownerId: "own",
    moderatorId: "mod",
    moderatorAccepted: true,
    allowModeratorAsPlayer: false,
    status: "active",
    startDate: Timestamp.fromMillis(START),
    endDate: Timestamp.fromMillis(END),
    timezone: ZONE,
    frequency: { type: "daily" },
    checkInWindow: { startMinute: 300, endMinute: 1380 },
    proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
    penaltyRule: { type: "points", points: 5, escalation: false },
    scoring: { approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 },
    maxParticipants: 10,
    termsVersion: 1,
    memberIds: ["ali", "bob", "mod", "own"],
    participantCount: 3,
    ...change,
  });
const patchChallenge = (change: object) => db.doc("challenges/c1").update(change);

const mediaId = (name: string) => name.padEnd(16, "0");
const pathOf = (name: string, uid = "ali", checkIn = `c1_${uid}_${TODAY}`) =>
  `proofs/${checkIn.split("_")[0]}/${uid}/${checkIn}/${mediaId(name)}.jpg`;
const upload = (name: string, uid = "ali", checkIn = `c1_${uid}_${TODAY}`, contentType = "image/jpeg", bytes = 10) =>
  bucket().file(pathOf(name, uid, checkIn)).save(Buffer.alloc(bytes), { contentType, resumable: false });
const exists = async (path: string) => (await bucket().file(path).exists())[0];
const photo = (name: string, change: object = {}) => ({
  mediaId: mediaId(name),
  width: 1080,
  height: 1920,
  source: "camera",
  ...change,
});
const kept = (name: string) => ({ mediaId: mediaId(name) });

const checkIn = (id = ID) => get(`dailyCheckIns/${id}`);
const log = async (id = ID) =>
  (await db.collection("checkInReviews").where("checkInId", "==", id).get()).docs
    .map((d): DocumentData => ({ id: d.id, ...d.data() }))
    .sort((a, b) => a.createdAt.toMillis() - b.createdAt.toMillis());
const deadline = async (id = ID) => (await checkIn(id))?.statusDeadline?.toMillis() ?? null;
const revision = async (id = ID) => (await checkIn(id))?.revision as string;

/** Uploads the photos and sends the check-in. */
async function submit(uid = "ali", names = ["a"], change: object = {}, now = NOW) {
  await Promise.all(names.map((name) => upload(name, uid)));
  return call(
    submitCheckInHandler,
    uid,
    { challengeId: "c1", dayKey: TODAY, note: null, photos: names.map((n) => photo(n)), ...change },
    now,
  );
}
const review = async (decision: string, reason: string | null = null, now = NOW, uid = "mod", id = ID) =>
  call(reviewCheckInHandler, uid, { checkInId: id, revision: (await revision(id)) ?? "none", decision, reason }, now);
const REASON = "The photo is not readable";
const addProof = async (names = ["x"], now = NOW) => {
  await Promise.all(names.map((name) => upload(name)));
  return call(addExtraProofHandler, "ali", { checkInId: ID, photos: names.map((n) => photo(n)) }, now);
};
const appeal = (now = NOW, reason = REASON, uid = "ali") =>
  call(appealCheckInHandler, uid, { checkInId: ID, reason }, now);

beforeEach(async () => {
  await Promise.all([
    fetch(
      `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
      { method: "DELETE" },
    ),
    bucket().deleteFiles(),
  ]);
  await Promise.all([
    ...["own", "mod", "ali", "bob", "eve", "zed"].map((uid) => user(uid)),
    ...["mod", "ali", "eve", "zed"].map((uid) => relate("own", uid)),
    setChallenge(),
    ...["own", "ali", "bob"].map((uid) => participant(uid)),
    participant("mod", { role: "moderator" }),
  ]);
});
afterAll(() => Promise.all(getApps().map((a) => deleteApp(a))));

describe("every callable checks the caller", () => {
  const photos = [photo("a")];
  const handlers: [string, CheckInHandler<unknown>, object][] = [
    ["submitCheckIn", submitCheckInHandler, { challengeId: "c1", dayKey: TODAY, photos }],
    ["updateCheckIn", updateCheckInHandler, { checkInId: ID, revision: "x", photos }],
    ["deleteCheckIn", deleteCheckInHandler, { checkInId: ID, revision: "x" }],
    ["addExtraProof", addExtraProofHandler, { checkInId: ID, photos }],
    ["appealCheckIn", appealCheckInHandler, { checkInId: ID, reason: REASON }],
    ["reviewCheckIn", reviewCheckInHandler, { checkInId: ID, revision: "x", decision: "approve" }],
    [
      "replaceModerator",
      ({ db: store }, ...rest) => replaceModeratorHandler(store, ...rest),
      { challengeId: "c1", moderatorId: "eve" },
    ],
  ];

  it.each(handlers)("%s", async (_name, handler, data) => {
    expect(await errorOf(handler({ db, bucket }, undefined, data, NOW))).toBe("sign-in-required");
    expect(await errorOf(handler({ db, bucket }, auth("ali", false), data, NOW))).toBe("email-not-verified");
    expect(await errorOf(call(handler, "ghost", data))).toBe("account-missing");
    await user("ali", { username: null });
    expect(await errorOf(call(handler, "ali", data))).toBe("profile-incomplete");
    for (const status of ["banned", "suspended"]) {
      await user("ali", { status });
      expect(await errorOf(call(handler, "ali", data))).toBe("account-blocked");
    }
  });

  it.each(handlers.slice(1, 6))("%s: a check-in that is not there", async (name, handler, data) => {
    expect(await errorOf(call(handler, "ali", data))).toBe(name === "deleteCheckIn" ? null : "check-in-not-found");
  });
});

describe("submitCheckIn", () => {
  it("writes the check-in and its photos", async () => {
    const taken = NOW - HOUR;
    await upload("b");
    const result = await submit("ali", ["a"], {
      note: "  done  ",
      photos: [photo("a", { capturedAt: taken }), photo("b", { source: "gallery", capturedAt: taken })],
    });
    expect(result).toEqual({ checkInId: ID });
    expect(await checkIn()).toEqual({
      challengeId: "c1",
      userId: "ali",
      dayKey: TODAY,
      note: "done",
      mediaIds: [mediaId("a"), mediaId("b")],
      status: "pending_review",
      submittedAt: Timestamp.fromMillis(NOW),
      statusDeadline: Timestamp.fromMillis(NOW + 48 * HOUR),
      revision: expect.any(String),
      lastReviewId: null,
      extraProofUsed: false,
      appealUsed: false,
      appealReason: null,
      createdAt: Timestamp.fromMillis(NOW),
      updatedAt: Timestamp.fromMillis(NOW),
    });
    expect(await get(`proofMedia/${mediaId("a")}`)).toMatchObject({
      challengeId: "c1",
      ownerId: "ali",
      checkInId: ID,
      type: "image",
      storagePath: pathOf("a"),
      sizeBytes: 10,
      source: "camera",
      purpose: "checkin",
      capturedAt: Timestamp.fromMillis(taken),
    });
    // BR-06: only the camera knows when a photo was taken.
    expect((await get(`proofMedia/${mediaId("b")}`))?.capturedAt).toBeNull();
  });

  it("a lost answer can be asked for again, even after the window", async () => {
    await submit();
    const before = await checkIn();
    expect(await submit("ali", ["a"], {}, NOW + 20 * HOUR)).toEqual({ checkInId: ID });
    expect(await checkIn()).toEqual(before);
    expect(await errorOf(submit("ali", ["b"]))).toBe("already-submitted");
    expect(await errorOf(submit("ali", ["a"], { note: "other" }))).toBe("already-submitted");
  });

  it("two at the same time: one wins", async () => {
    const results = await Promise.all([errorOf(submit("ali", ["a"])), errorOf(submit("ali", ["b"]))]);
    expect(results.sort()).toEqual(["already-submitted", null].sort());
    expect((await db.collection("proofMedia").get()).size).toBe(1);
  });

  it("members only play while they are players here", async () => {
    expect(await errorOf(submit("mod"))).toBe("not-allowed");
    expect(await errorOf(submit("eve"))).toBe("not-allowed");
    for (const status of ["left", "removed"]) {
      await participant("ali", { status });
      expect(await errorOf(submit())).toBe("not-allowed");
    }
    expect(await errorOf(submit("ali", ["a"], { challengeId: "nope" }))).toBe("not-allowed");
    await participant("mod", { role: "player" });
    expect(await errorOf(submit("mod"))).toBeNull();
  });

  it("not in another status, on another day or outside the window", async () => {
    for (const status of ["pending", "completed", "cancelled", "frozen"]) {
      await patchChallenge({ status });
      expect(await errorOf(submit())).toBe("challenge-not-active");
    }
    await patchChallenge({ status: "active" });
    expect(await errorOf(submit("ali", ["a"], { dayKey: "20270111" }))).toBe("day-changed");
    expect(await errorOf(submit("ali", ["a"], {}, Date.parse("2027-01-12T01:59:59.999Z")))).toBe("window-closed");
    expect(await errorOf(submit("ali", ["a"], {}, Date.parse("2027-01-12T20:01:00Z")))).toBe("window-closed");
    expect(await errorOf(submit("ali", ["a"], {}, Date.parse("2027-01-12T20:00:59.999Z")))).toBeNull();
  });

  it("the requirements of the challenge", async () => {
    await patchChallenge({ proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: true, cameraOnly: true } });
    expect(await errorOf(submit())).toBe("note-required");
    expect(await errorOf(submit("ali", ["a"], { note: "   " }))).toBe("note-required");
    expect(await errorOf(submit("ali", ["a"], { note: "x", photos: [photo("a", { source: "gallery" })] }))).toBe("camera-required");
    expect(await errorOf(submit("ali", ["a"], { note: "x" }))).toBeNull();
  });

  it.each([
    ["no photos", { photos: [] }],
    ["four photos", { photos: ["a", "b", "c", "d"].map((n) => photo(n)) }],
    ["the same photo twice", { photos: [photo("a"), photo("a")] }],
    ["a photo without data", { photos: [kept("a")] }],
    ["a short media ID", { photos: [photo("a", { mediaId: "short" })] }],
    ["a path as the media ID", { photos: [photo("a", { mediaId: "../../bob/aaaaaaaaaaaa" })] }],
    ["no width", { photos: [photo("a", { width: 0 })] }],
    ["an unknown source", { photos: [photo("a", { source: "web" })] }],
    ["a bad time", { photos: [photo("a", { capturedAt: "yesterday" })] }],
    ["a long note", { note: "x".repeat(501) }],
    ["no day", { dayKey: "today" }],
  ])("refuses %s", async (_label, change) => {
    expect(await errorOf(submit("ali", ["a"], change))).toBe("invalid-content");
  });

  it("the files have to be there and be photos", async () => {
    const send = (name: string) =>
      errorOf(call(submitCheckInHandler, "ali", { challengeId: "c1", dayKey: TODAY, photos: [photo(name)] }));
    expect(await send("missing")).toBe("photo-missing");
    await upload("png", "ali", ID, "image/png");
    expect(await send("png")).toBe("photo-missing");
    await upload("big", "ali", ID, "image/jpeg", 5 * 1024 * 1024);
    expect(await send("big")).toBe("photo-missing");
    await upload("bobs", "bob");
    expect(await send("bobs")).toBe("photo-missing");
    expect(await checkIn()).toBeUndefined();
  });

  it("nobody overwrites another player's photo by using its ID", async () => {
    await submit("bob", ["a"]);
    const theirs = await get(`proofMedia/${mediaId("a")}`);
    expect(await errorOf(submit("ali", ["a"]))).toBe("photo-missing");
    expect(await get(`proofMedia/${mediaId("a")}`)).toEqual(theirs);
  });

  it("BR-05: as often as the week asks for; a rejected one can be made up", async () => {
    await patchChallenge({ frequency: { type: "weekly", timesPerWeek: 2 } });
    const other = (day: string, status: string, uid = "ali") =>
      db.doc(`dailyCheckIns/c1_${uid}_${day}`).set({ challengeId: "c1", userId: uid, dayKey: day, status });
    await other("20270111", "approved");
    await other("20270113", "rejected");
    await other("20270118", "approved"); // the next week
    await other("20270114", "approved", "bob");
    await other("20270114", "pending_review");
    expect(await errorOf(submit())).toBe("week-complete");
    await other("20270114", "rejected");
    expect(await errorOf(submit())).toBeNull();
  });
});

describe("updateCheckIn and deleteCheckIn", () => {
  const update = async (photos: object[], change: object = {}, now = NOW, uid = "ali") =>
    call(updateCheckInHandler, uid, { checkInId: ID, revision: await revision(), note: null, photos, ...change }, now);
  const remove = (rev: string, now = NOW, uid = "ali") =>
    call(deleteCheckInHandler, uid, { checkInId: ID, revision: rev }, now);

  it("replaces photos and note, and deletes the file of the dropped photo", async () => {
    await submit("ali", ["a", "b"]);
    const before = await checkIn();
    await upload("c");
    await update([kept("b"), photo("c")], { note: "better" }, NOW + HOUR);
    const after = await checkIn();
    expect(after).toMatchObject({ note: "better", mediaIds: [mediaId("b"), mediaId("c")], status: "pending_review" });
    expect(after?.statusDeadline).toEqual(before?.statusDeadline);
    expect(after?.revision).not.toBe(before?.revision);
    expect([await exists(pathOf("a")), await exists(pathOf("b")), await exists(pathOf("c"))]).toEqual([false, true, true]);
    expect((await get(`proofMedia/${mediaId("a")}`))?.removedAt).toEqual(Timestamp.fromMillis(NOW + HOUR));
  });

  it("a removed photo never comes back, not even with a new file at its path", async () => {
    await submit("ali", ["a", "b"]);
    await update([kept("b")]);
    await upload("a");
    expect(await errorOf(update([kept("b"), photo("a")]))).toBe("photo-missing");
    expect(await errorOf(update([kept("b"), kept("a")]))).toBe("invalid-content");
    await remove(await revision());
    expect(await errorOf(submit("ali", ["b"]))).toBe("photo-missing");
    expect(await errorOf(submit("ali", ["new"]))).toBeNull();
  });

  it("repeating it is harmless, an old version is refused", async () => {
    await submit();
    const old = await revision();
    await update([kept("a")], { note: "better" });
    const now = await checkIn();
    await update([kept("a")], { note: "better", revision: old });
    expect(await checkIn()).toEqual(now);
    expect(await errorOf(update([kept("a")], { note: "third", revision: old }))).toBe("check-in-changed");
  });

  it("only the player, before any decision, in today's window", async () => {
    await submit();
    expect(await errorOf(update([kept("a")], { note: "x" }, NOW, "bob"))).toBe("not-allowed");
    expect(await errorOf(remove(await revision(), NOW, "mod"))).toBe("not-allowed");
    for (const later of [Date.parse("2027-01-12T20:01:00Z"), NOW + 24 * HOUR]) {
      expect(await errorOf(update([kept("a")], { note: "x" }, later))).toBe("window-closed");
      expect(await errorOf(remove(await revision(), later))).toBe("window-closed");
    }
    await review("request_more_proof");
    await addProof();
    expect(await errorOf(update([kept("a")], { note: "x" }))).toBe("check-in-closed");
    expect(await errorOf(remove(await revision()))).toBe("check-in-closed");
  });

  it("keeps to the requirements", async () => {
    await submit("ali", ["a"], { note: "x" });
    await patchChallenge({ proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: true, cameraOnly: true } });
    expect(await errorOf(update([kept("a")]))).toBe("note-required");
    await upload("g");
    expect(await errorOf(update([photo("g", { source: "gallery" })], { note: "y" }))).toBe("camera-required");
  });

  it("deleting removes the files; doing it twice is fine, but spares a new one", async () => {
    await submit();
    const old = await revision();
    await remove(old);
    expect([await checkIn(), await exists(pathOf("a"))]).toEqual([undefined, false]);
    await remove(old);
    await submit("ali", ["b"]);
    expect(await errorOf(remove(old))).toBe("check-in-changed");
    expect(await exists(pathOf("b"))).toBe(true);
  });

  it("a file that cannot be deleted does not make it fail", async () => {
    await submit();
    const rev = await revision();
    const broken = () => {
      throw new Error("no bucket");
    };
    await call(deleteCheckInHandler, "ali", { checkInId: ID, revision: rev }, NOW, broken);
    expect(await checkIn()).toBeUndefined();
  });
});

describe("reviewCheckIn", () => {
  beforeEach(() => submit());

  it.each([
    ["approve", null, "approved", null, null],
    ["reject", REASON, "rejected", 24, REASON],
    ["request_more_proof", null, "needs_more_proof", 12, null],
    ["request_more_proof", "Show the date", "needs_more_proof", 12, "Show the date"],
  ])("%s with reason %p", async (decision, reason, status, hours, stored) => {
    const now = NOW + HOUR;
    await review(decision, reason, now);
    expect(await checkIn()).toMatchObject({
      status,
      statusDeadline: hours === null ? null : Timestamp.fromMillis(now + hours * HOUR),
      lastReviewId: ID,
      extraProofUsed: decision === "request_more_proof",
    });
    expect(await get(`checkInReviews/${ID}`)).toEqual({
      checkInId: ID,
      challengeId: "c1",
      playerId: "ali",
      reviewerId: "mod",
      decision,
      reason: stored,
      previousStatus: "pending_review",
      newStatus: status,
      createdAt: Timestamp.fromMillis(now),
      updatedAt: Timestamp.fromMillis(now),
    });
  });

  it("a reason for every rejection, 10 to 500 characters", async () => {
    for (const reason of [null, "too short", " ".repeat(20), "x".repeat(501)]) {
      expect(await errorOf(review("reject", reason))).toBe("invalid-content");
    }
    expect(await errorOf(review("maybe"))).toBe("invalid-content");
    expect(await errorOf(review("reject", "x".repeat(10)))).toBeNull();
  });

  it("only the moderator who accepted, never for themselves", async () => {
    for (const uid of ["own", "ali", "bob", "eve"]) expect(await errorOf(review("approve", null, NOW, uid))).toBe("not-allowed");
    await patchChallenge({ moderatorAccepted: false });
    expect(await errorOf(review("approve"))).toBe("not-allowed");
    await patchChallenge({ moderatorAccepted: true });
    await participant("mod", { role: "player" });
    await submit("mod", ["m"]);
    expect(await errorOf(review("approve", null, NOW, "mod", `c1_mod_${TODAY}`))).toBe("not-allowed");
  });

  it("only what the moderator saw", async () => {
    const seen = await revision();
    await call(updateCheckInHandler, "ali", { checkInId: ID, revision: seen, note: "new", photos: [kept("a")] });
    const decide = { checkInId: ID, revision: seen, decision: "approve" };
    expect(await errorOf(call(reviewCheckInHandler, "mod", decide))).toBe("check-in-changed");
  });

  it("an edit and a decision at the same time: one wins", async () => {
    const seen = await revision();
    const results = await Promise.all([
      errorOf(call(reviewCheckInHandler, "mod", { checkInId: ID, revision: seen, decision: "approve" })),
      errorOf(call(updateCheckInHandler, "ali", { checkInId: ID, revision: seen, note: "new", photos: [kept("a")] })),
    ]);
    const after = await checkIn();
    if (results[0] === null) {
      expect(results[1]).toBe("check-in-closed");
      expect(after).toMatchObject({ status: "approved", note: null });
    } else {
      expect(results).toEqual(["check-in-changed", null]);
      expect(after).toMatchObject({ status: "pending_review", note: "new" });
    }
  });

  it("up to 48 hours; not in a frozen challenge", async () => {
    expect(await errorOf(review("approve", null, NOW + 48 * HOUR))).toBe("deadline-passed");
    await patchChallenge({ status: "frozen" });
    expect(await errorOf(review("approve"))).toBe("challenge-not-active");
    await patchChallenge({ status: "active" });
    expect(await errorOf(review("approve", null, NOW + 48 * HOUR - 1))).toBeNull();
  });

  it("repeating a decision is harmless, a different one is refused", async () => {
    await review("reject", REASON);
    await review("reject", REASON, NOW + HOUR);
    expect(await log()).toHaveLength(1);
    expect(await errorOf(review("approve"))).toBe("check-in-closed");
  });

  it("an old rejection that arrives again does not decide the appeal", async () => {
    await review("reject", REASON);
    await appeal();
    await review("reject", REASON);
    expect((await checkIn())?.status).toBe("appealed");
    expect(await errorOf(review("approve"))).toBe("check-in-closed");
  });
});

describe("addExtraProof (BR-12)", () => {
  beforeEach(async () => {
    await submit("ali", ["a", "b", "c"]);
    await review("request_more_proof");
  });

  it("appends up to three photos and starts the review again", async () => {
    const before = await revision();
    const later = NOW + 11 * HOUR + 30 * 60_000; // the window is closed, which does not matter
    await addProof(["x", "y", "z"], later);
    const after = await checkIn();
    expect(after).toMatchObject({
      status: "pending_review",
      mediaIds: ["a", "b", "c", "x", "y", "z"].map(mediaId),
      extraProofUsed: true,
      lastReviewId: ID,
    });
    expect(after?.revision).not.toBe(before);
    expect(await deadline()).toBe(later + 48 * HOUR);
    expect((await get(`proofMedia/${mediaId("x")}`))?.purpose).toBe("extra_proof");
    expect(await errorOf(review("request_more_proof"))).toBeNull(); // the same request again
    expect((await checkIn())?.status).toBe("pending_review");
    await review("reject", REASON, later);
    expect((await log()).map((entry) => entry.decision)).toEqual(["request_more_proof", "reject"]);
  });

  it("a lost answer can be asked for again, also after the next decision", async () => {
    await addProof();
    const before = await checkIn();
    await addProof(["x"], NOW + 20 * HOUR);
    expect(await checkIn()).toEqual(before);
    await review("approve");
    await addProof();
    expect(await errorOf(addProof(["y"]))).toBe("check-in-closed");
  });

  it("12 hours, only the player, only new photos", async () => {
    expect(await errorOf(addProof(["x"], NOW + 12 * HOUR))).toBe("deadline-passed");
    const bobs = { checkInId: ID, photos: [photo("x")] };
    expect(await errorOf(call(addExtraProofHandler, "bob", bobs))).toBe("not-allowed");
    expect(await errorOf(addProof(["a"]))).toBe("photo-missing");
    await patchChallenge({ proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: true, cameraOnly: true } });
    const gallery = { checkInId: ID, photos: [photo("x", { source: "gallery" })] };
    expect(await errorOf(call(addExtraProofHandler, "ali", gallery))).toBe("camera-required");
    expect(await errorOf(addProof(["x"], NOW + 12 * HOUR - 1))).toBeNull();
  });
});

describe("appealCheckIn (BR-14)", () => {
  beforeEach(async () => {
    await submit();
    await review("reject", REASON);
  });

  it("once, with an entry in the log", async () => {
    await appeal(NOW + HOUR, "  It is on photo two  ");
    expect(await checkIn()).toMatchObject({
      status: "appealed",
      appealUsed: true,
      appealReason: "It is on photo two",
      lastReviewId: ID,
    });
    expect(await deadline()).toBe(NOW + 49 * HOUR);
    expect((await log())[1]).toMatchObject({ decision: "appeal", reviewerId: "ali", reason: "It is on photo two" });
    await appeal(NOW + 60 * HOUR, "It is on photo two");
    expect(await errorOf(appeal(NOW + HOUR, "Another reason here"))).toBe("check-in-closed");
    expect(await log()).toHaveLength(2);
  });

  it.each([
    ["appeal_approve", null, "approved"],
    ["appeal_reject", REASON, "rejected"],
  ])("%s is final", async (decision, reason, status) => {
    await appeal();
    await review(decision, reason);
    expect(await checkIn()).toMatchObject({ status, statusDeadline: null, appealUsed: true });
    expect((await checkIn())?.lastReviewId).not.toBe(ID);
    expect(await errorOf(appeal(NOW, "Yet another reason"))).toBe("check-in-closed");
    expect(await log()).toHaveLength(3);
  });

  it("24 hours, only the player, 10 to 500 characters", async () => {
    expect(await errorOf(appeal(NOW + 24 * HOUR))).toBe("deadline-passed");
    expect(await errorOf(appeal(NOW, REASON, "bob"))).toBe("not-allowed");
    for (const reason of ["too short", "x".repeat(501)]) expect(await errorOf(appeal(NOW, reason))).toBe("invalid-content");
    await participant("ali", { status: "left" });
    expect(await errorOf(appeal())).toBe("not-allowed"); // BR-16
    await participant("ali");
    expect(await errorOf(appeal(NOW + 24 * HOUR - 1))).toBeNull();
  });
});

describe("the scheduler settles what is overdue (BR-13)", () => {
  it.each([
    ["pending_review", async () => {}, 48, "auto_approved", "auto_approve", null],
    ["needs_more_proof", () => review("request_more_proof"), 12, "rejected", "auto_reject", 24],
    ["appealed", () => review("reject", REASON).then(() => appeal()), 48, "auto_approved", "auto_approve", null],
  ] as [string, () => Promise<unknown>, number, string, string, number | null][])(
    "%s",
    async (from, prepare, hours, status, decision, next) => {
      await submit();
      await prepare();
      const due = NOW + hours * HOUR;
      expect(await expireCheckIns(db, due - 1)).toEqual({ autoApproved: [], autoRejected: [] });
      expect((await checkIn())?.status).toBe(from);
      const result = await expireCheckIns(db, due);
      expect(result).toEqual(
        status === "rejected" ? { autoApproved: [], autoRejected: [ID] } : { autoApproved: [ID], autoRejected: [] },
      );
      expect((await checkIn())?.status).toBe(status);
      expect(await deadline()).toBe(next === null ? null : due + next * HOUR);
      const last = (await log()).pop();
      expect(last).toMatchObject({ reviewerId: "system", decision, reason: null, previousStatus: from, newStatus: status });
      expect((await checkIn())?.lastReviewId).toBe(last?.id);
      expect(await expireCheckIns(db, due)).toEqual({ autoApproved: [], autoRejected: [] });
    },
  );

  it("a missed extra proof can be appealed; a rejection stays as it is", async () => {
    await submit();
    await review("request_more_proof");
    await expireCheckIns(db, NOW + 12 * HOUR);
    await appeal(NOW + 13 * HOUR);
    expect((await checkIn())?.status).toBe("appealed");
    await review("appeal_reject", REASON, NOW + 14 * HOUR);
    expect(await expireCheckIns(db, NOW + 1000 * HOUR)).toEqual({ autoApproved: [], autoRejected: [] });
  });

  it("goes on for a player who left (BR-16), but not in a frozen challenge", async () => {
    await submit();
    await participant("ali", { status: "left" });
    await patchChallenge({ status: "frozen" });
    expect((await expireCheckIns(db, NOW + 48 * HOUR)).autoApproved).toEqual([]);
    await patchChallenge({ status: "active" });
    expect((await expireCheckIns(db, NOW + 48 * HOUR)).autoApproved).toEqual([ID]);
  });

  it("the moderator, the player and the scheduler at the same time: one wins", async () => {
    await submit();
    const rev = await revision();
    const due = NOW + 48 * HOUR;
    const decide = { checkInId: ID, revision: rev, decision: "reject", reason: REASON };
    await Promise.all([errorOf(call(reviewCheckInHandler, "mod", decide, due - 1)), expireCheckIn(db, ID, due)]);
    const entries = await log();
    expect(entries).toHaveLength(1);
    expect((await checkIn())?.status).toBe(entries[0].newStatus);
  });

  it("extra proof and the scheduler at the same time: one wins", async () => {
    await submit();
    await review("request_more_proof");
    await upload("x");
    const due = NOW + 12 * HOUR;
    const [proof] = await Promise.all([errorOf(addProof(["x"], due - 1)), expireCheckIn(db, ID, due)]);
    const after = await checkIn();
    if (proof === null) {
      expect(after).toMatchObject({ status: "pending_review", mediaIds: ["a", "x"].map(mediaId) });
      expect(await log()).toHaveLength(1);
    } else {
      expect([proof, after?.status, after?.mediaIds]).toEqual(["check-in-closed", "rejected", [mediaId("a")]]);
      expect(await log()).toHaveLength(2);
    }
  });

  it("one broken check-in stops neither the others nor the start of challenges", async () => {
    const overdue = { status: "pending_review", statusDeadline: Timestamp.fromMillis(NOW), userId: "ali", lastReviewId: null };
    await db.doc("dailyCheckIns/broken").set({ ...overdue, challengeId: "" });
    await db.doc("dailyCheckIns/frozen").set({ ...overdue, challengeId: "c2" });
    await setChallenge({ status: "frozen" }, "c2");
    for (const [i, id] of ["o1", "o2", "o3"].entries()) {
      await db.doc(`dailyCheckIns/${id}`).set({ ...overdue, challengeId: "c1", dayKey: `2027010${i + 7}` });
    }
    await setChallenge({ status: "pending", startDate: Timestamp.fromMillis(NOW) }, "c3");
    for (const uid of ["own", "ali"]) await participant(uid, {}, "c3");
    await participant("mod", { role: "moderator" }, "c3");
    await expect(expireCheckIns(db, NOW, 2)).rejects.toThrow("1 check-in(s) failed");
    for (const id of ["o1", "o2", "o3"]) expect((await checkIn(id))?.status).toBe("auto_approved");
    expect((await checkIn("frozen"))?.status).toBe("pending_review");
    await expect(runTick(db, NOW)).rejects.toThrow("1 check-in(s) failed");
    expect((await get("challenges/c3"))?.status).toBe("active");
    // The steps after the broken one ran as well.
    expect((await get("challenges/c1"))?.closedThrough).toBe("20270111");
    await db.doc("dailyCheckIns/broken").delete();
    const nothing = { started: [], cancelled: [], autoApproved: [], autoRejected: [], finalized: [], missed: [], completed: [] };
    expect(await runTick(db, NOW)).toEqual(nothing);
  });
});

describe("a new moderator (BR-17)", () => {
  const replace = (moderatorId = "eve", uid = "own", now = NOW) =>
    callChallenge(replaceModeratorHandler, uid, { challengeId: "c1", moderatorId }, now);
  const answer = (accept: boolean, uid = "eve", now = NOW) =>
    callChallenge(respondToInviteHandler, uid, { challengeId: "c1", accept, termsVersion: 1, role: "moderator" }, now);
  const preview = (uid = "eve", now = NOW) => callChallenge(previewHandler, uid, { challengeId: "c1" }, now);
  const orphan = () => deleteUserData(db, bucket, "mod");

  it.each(["active", "frozen"])("a deleted moderator leaves the %s challenge without one", async (status) => {
    await patchChallenge({ status });
    await orphan();
    expect(await get("challenges/c1")).toMatchObject({ moderatorId: "mod", moderatorAccepted: false, status });
    expect((await get("challenges/c1"))?.memberIds).toEqual(["ali", "bob", "own"]);
  });

  it("a deleted player changes nothing about the moderator", async () => {
    await deleteUserData(db, bucket, "ali");
    expect((await get("challenges/c1"))?.moderatorAccepted).toBe(true);
  });

  it("is invited, sees the challenge, accepts and decides", async () => {
    await submit();
    await orphan();
    const others = await Promise.all(["own", "ali", "bob"].map((uid) => get(participantPath("c1", uid))));
    await replace();
    expect(await get("challenges/c1")).toMatchObject({ moderatorId: "eve", moderatorAccepted: false, termsVersion: 1 });
    expect(await errorOf(review("approve", null, NOW, "eve"))).toBe("not-allowed");
    expect(await preview()).toMatchObject({ inviteRole: "moderator", isMember: false });
    await answer(true);
    expect(await get("challenges/c1")).toMatchObject({
      moderatorAccepted: true,
      allowModeratorAsPlayer: false,
      participantCount: 3,
      memberIds: ["ali", "bob", "eve", "own"],
    });
    expect(await get(participantPath("c1", "eve"))).toMatchObject({ role: "moderator", status: "active" });
    expect(await Promise.all(["own", "ali", "bob"].map((uid) => get(participantPath("c1", uid))))).toEqual(others);
    await review("approve", null, NOW, "eve");
    expect((await checkIn())?.status).toBe("approved");
    expect(await errorOf(replace("zed"))).toBe("not-allowed");
  });

  it("who may ask whom", async () => {
    expect(await errorOf(replace())).toBe("not-allowed"); // there still is one
    await orphan();
    for (const uid of ["ali", "eve"]) expect(await errorOf(replace("zed", uid))).toBe("not-allowed");
    await user("ned");
    expect(await errorOf(replace("ned"))).toBe("not-friends");
    for (const uid of ["ali", "own"]) expect(await errorOf(replace(uid))).toBe("moderator-unavailable");
    await relate("own", "bob");
    await participant("bob", { status: "left" });
    expect(await errorOf(replace("bob"))).toBe("moderator-unavailable");
    await participant("own", { status: "left" });
    expect(await errorOf(replace())).toBe("not-allowed");
  });

  it("only while the challenge runs; a pending invite can always be declined", async () => {
    await orphan();
    expect(await errorOf(replace("eve", "own", END))).toBe("challenge-not-open");
    await patchChallenge({ status: "frozen" });
    expect(await errorOf(replace())).toBe("challenge-not-open");
    await patchChallenge({ status: "active" });
    expect(await errorOf(replace("eve", "own", END - 1))).toBeNull();
    expect(await errorOf(answer(true, "eve", END))).toBe("challenge-not-open");
    expect(await errorOf(preview("eve", END))).toBe("challenge-not-open");
    for (const status of ["frozen", "completed"]) {
      await patchChallenge({ status });
      expect(await errorOf(answer(true))).toBe("challenge-not-open");
    }
    await answer(false, "eve", END);
    expect((await get(invitePath("c1", "eve")))?.status).toBe("declined");
  });

  it("after a no, or no answer, somebody else is asked", async () => {
    await orphan();
    await replace();
    await replace("zed");
    expect((await get(invitePath("c1", "eve")))?.status).toBe("expired");
    expect(await errorOf(answer(true))).toBe("challenge-not-open"); // it is not theirs any more
    await answer(false, "zed");
    expect(await errorOf(replace("zed"))).toBe("invite-declined");
    await replace("eve");
    expect(await errorOf(answer(true))).toBeNull();
  });

  it("player invites and the code stay closed", async () => {
    await orphan();
    await patchChallenge({ inviteCode: "ABC234" });
    await db.doc("inviteCodes/ABC234").set({ challengeId: "c1" });
    await db.doc(invitePath("c1", "zed")).set({
      challengeId: "c1", inviterId: "own", inviteeId: "zed", role: "player", status: "pending", sendCount: 1, declinedRoles: [],
    });
    expect(await errorOf(answer(true, "zed"))).toBe("challenge-not-open");
    expect(await errorOf(preview("zed"))).toBe("challenge-not-open");
    expect(await errorOf(callChallenge(joinByCodeHandler, "eve", { code: "ABC234", termsVersion: 1 }))).toBe("invalid-code");
  });

  it("a late onChallengeStatusChange does not take the invite back", async () => {
    await orphan();
    await replace();
    await closeInvites(db, "c1", null);
    expect((await get(invitePath("c1", "eve")))?.status).toBe("pending");
    await patchChallenge({ status: "cancelled" });
    await closeInvites(db, "c1", null);
    expect((await get(invitePath("c1", "eve")))?.status).toBe("expired");
  });
});

describe("a deleted account (BR-18)", () => {
  it.each([
    ["pending_review", async () => {}],
    ["needs_more_proof", () => review("request_more_proof")],
    ["appealed", () => review("reject", REASON).then(() => appeal())],
  ] as [string, () => Promise<unknown>][])("%s disappears with its log", async (status, prepare) => {
    await submit();
    await prepare();
    expect((await checkIn())?.status).toBe(status);
    await deleteUserData(db, bucket, "ali");
    expect([await checkIn(), await log()]).toEqual([undefined, []]);
  });

  it("leaving before the start takes unused photos along, leaving later does not", async () => {
    await patchChallenge({ status: "pending" });
    await upload("a");
    const failing: BucketSource = () => {
      throw new Error("no bucket");
    };
    await upload("b", "bob");
    await call(leaveWithFilesHandler, "bob", { challengeId: "c1" }, NOW, failing);
    expect(await exists(pathOf("b", "bob", `c1_bob_${TODAY}`))).toBe(true);
    // Trying again finishes it.
    await call(leaveWithFilesHandler, "bob", { challengeId: "c1" });
    expect(await exists(pathOf("b", "bob", `c1_bob_${TODAY}`))).toBe(false);
    await patchChallenge({ status: "active" });
    await call(leaveWithFilesHandler, "ali", { challengeId: "c1" });
    expect((await get(participantPath("c1", "ali")))?.status).toBe("left");
    expect(await exists(pathOf("a", "ali", `c1_ali_${TODAY}`))).toBe(true);
  });

  it.each([
    ["approved", () => review("approve")],
    ["auto_approved", () => expireCheckIns(db, NOW + 48 * HOUR)],
    ["rejected", () => review("reject", REASON).then(() => appeal()).then(() => review("appeal_reject", REASON))],
  ] as [string, () => Promise<unknown>][])("%s stays without words and photos", async (status, prepare) => {
    await submit("ali", ["a"], { note: "secret" });
    await prepare();
    await deleteUserData(db, bucket, "ali");
    expect(await checkIn()).toMatchObject({ status, note: null, appealReason: null, mediaIds: [] });
    const entries = await log();
    expect(entries.length).toBeGreaterThan(0);
    for (const entry of entries) {
      if (entry.decision === "appeal") expect(entry.reason).toBeNull();
      if (entry.reviewerId === "mod" && entry.decision.endsWith("reject")) expect(entry.reason).toBe(REASON);
    }
  });

  it("files and photo records go, also those never submitted; others keep theirs", async () => {
    await submit();
    await submit("bob", ["b"]);
    await upload("unused");
    await participant("ali", { status: "left" }, "c9");
    await upload("old", "ali", "c9_ali_20260101");
    await deleteUserData(db, bucket, "ali");
    const [files] = await bucket().getFiles({ prefix: "proofs/" });
    expect(files.map((f) => f.name)).toEqual([pathOf("b", "bob")]);
    const media = await db.collection("proofMedia").get();
    expect(media.docs.map((d) => d.get("ownerId"))).toEqual(["bob"]);
    expect(await checkIn(`c1_bob_${TODAY}`)).toBeDefined();
    await expect(deleteUserData(db, bucket, "ali")).resolves.toBeUndefined();
  });

  it("without storage the rest is still cleaned up, and the failure reported", async () => {
    await submit();
    const broken = () => {
      throw new Error("no bucket");
    };
    await expect(deleteUserData(db, broken, "ali")).rejects.toThrow("no bucket");
    expect(await checkIn()).toBeUndefined();
    expect((await db.collection("proofMedia").get()).size).toBe(0);
  });

  it("a check-in sent at the same moment leaves nothing behind", async () => {
    await upload("a");
    const send = call(submitCheckInHandler, "ali", { challengeId: "c1", dayKey: TODAY, photos: [photo("a")] });
    await Promise.all([errorOf(send), deleteUserData(db, bucket, "ali")]);
    expect(await checkIn()).toBeUndefined();
    expect((await db.collection("proofMedia").get()).size).toBe(0);
    expect(await exists(pathOf("a"))).toBe(false);
  });
});
