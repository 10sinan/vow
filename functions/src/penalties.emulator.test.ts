/**
 * Penalty proof, the moderator's verdict and what account deletion does to
 * them, against the Firestore and Storage emulators: `npm run test:emulator`.
 * Who may do what is covered by domain/penalty.test.ts; this is about
 * documents, files, the score and transactions.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { HttpsError } from "firebase-functions/v2/https";
import { CheckInHandler } from "./callable/checkInCallable";
import { resolvePenaltyHandler, submitPenaltyProofHandler } from "./callable/penalties";
import { startOfDay } from "./domain/calendar";
import { participantPath } from "./paths";
import { closeDays } from "./scheduled/closeDays";
import { completeChallenge } from "./scheduled/completeChallenges";
import { deleteUserData } from "./triggers/onUserDelete";
import { BucketSource } from "./data/proofFiles";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = () => getStorage().bucket();

const ZONE = "Europe/Istanbul";
const HOUR = 3_600_000;
const START = startOfDay("20270111", ZONE);
const END = startOfDay("20270113", ZONE);
/** Both days are over, and with them the challenge. */
const OVER = END + HOUR;
const NOW = Date.parse("2027-01-12T09:00:00Z"); // 12:00 in Istanbul
const REASON = "They were ill that day";
const ID = "c1_ali_20270111";

const auth = (uid: string, token: object = {}) => ({ uid, token: { email_verified: true, ...token } as never });
/** `root` carries the admin claim, and has the role in `beforeEach`. */
const call = <T>(handler: CheckInHandler<T>, uid: string, data: object, now = NOW) =>
  handler({ db, bucket }, auth(uid, uid === "root" ? { role: "admin" } : {}), data, now);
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
    stats: { challengesJoined: 1, challengesWon: 0, totalApproved: 0, totalScore: 0 },
    ...change,
  });
const participant = (uid: string, change: object = {}) =>
  db.doc(participantPath("c1", uid)).set({
    challengeId: "c1",
    userId: uid,
    role: "player",
    status: "active",
    joinedAt: Timestamp.fromMillis(START - HOUR),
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
    ...change,
  });
const setChallenge = (change: object = {}) =>
  db.doc("challenges/c1").set({
    ownerId: "ali",
    termsVersion: 1,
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
    penaltyRule: { type: "both", points: 5, socialText: "Buy coffee", escalation: false },
    scoring: { approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 },
    ...change,
  });
const patchChallenge = (change: object) => db.doc("challenges/c1").update(change);

const record = (uid = "ali") => get(participantPath("c1", uid));
const penalty = (id = ID) => get(`penalties/${id}`);
const patchPenalty = (change: object, id = ID) => db.doc(`penalties/${id}`).update(change);
const stats = async (uid = "ali") => (await get(`users/${uid}`))?.stats;

const mediaId = (name: string) => name.padEnd(16, "0");
const pathOf = (name: string, uid = "ali", id = ID) => `penalties/c1/${uid}/${id}/${mediaId(name)}.jpg`;
const upload = (name: string, uid = "ali", id = ID, contentType = "image/jpeg", bytes = 10) =>
  bucket().file(pathOf(name, uid, id)).save(Buffer.alloc(bytes), { contentType, resumable: false });
const photo = (name: string, change: object = {}) => ({
  mediaId: mediaId(name),
  width: 1080,
  height: 1920,
  source: "camera",
  ...change,
});

/** Uploads the photos and sends the proof. */
async function submit(names = ["a"], uid = "ali", id = ID, now = NOW) {
  await Promise.all(names.map((name) => upload(name, uid, id)));
  return call(submitPenaltyProofHandler, uid, { penaltyId: id, photos: names.map((n) => photo(n)) }, now);
}
const send = (names: string[], uid = "ali", id = ID) =>
  call(submitPenaltyProofHandler, uid, { penaltyId: id, photos: names.map((n) => photo(n)) });
const resolve = (decision: string, uid = "mod", id = ID, reason: string | null = REASON, now = NOW) =>
  call(resolvePenaltyHandler, uid, { penaltyId: id, decision, reason }, now);

beforeEach(async () => {
  await Promise.all([
    fetch(
      `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
      { method: "DELETE" },
    ),
    bucket().deleteFiles(),
  ]);
  await Promise.all([
    ...["mod", "ali", "bob", "eve"].map((uid) => user(uid)),
    user("root", { globalRole: "admin" }),
    setChallenge(),
    ...["ali", "bob"].map((uid) => participant(uid)),
    participant("mod", { role: "moderator" }),
  ]);
  // Both days missed by both players: -10 for each day.
  await closeDays(db, OVER);
});
afterAll(() => Promise.all(getApps().map((a) => deleteApp(a))));

describe("both callables check the caller", () => {
  it.each<[string, CheckInHandler<unknown>, object]>([
    ["submitPenaltyProof", submitPenaltyProofHandler, { penaltyId: ID, photos: [photo("a")] }],
    ["resolvePenalty", resolvePenaltyHandler, { penaltyId: ID, decision: "complete" }],
  ])("%s", async (_name, handler, data) => {
    expect(await errorOf(handler({ db, bucket }, undefined, data, NOW))).toBe("sign-in-required");
    const unverified = auth("ali", { email_verified: false });
    expect(await errorOf(handler({ db, bucket }, unverified, data, NOW))).toBe("email-not-verified");
    expect(await errorOf(call(handler, "ghost", data))).toBe("account-missing");
    expect(await errorOf(call(handler, "ali", { ...data, penaltyId: "c1_ali_20270101" }))).toBe("penalty-not-found");
    await user("mod", { status: "banned" });
    expect(await errorOf(call(handler, "mod", data))).toBe("account-blocked");
    // Not even an admin whose account is not usable.
    await user("root", { status: "suspended" });
    expect(await errorOf(call(handler, "root", data))).toBe("account-blocked");
  });
});

describe("submitPenaltyProof (BR-23)", () => {
  it("registers the photos and hands the penalty to the moderator", async () => {
    await submit(["a", "b"]);
    expect(await penalty()).toMatchObject({
      status: "proof_submitted",
      proofMediaIds: [mediaId("a"), mediaId("b")],
      resolvedBy: null,
      updatedAt: Timestamp.fromMillis(NOW),
    });
    expect(await get(`proofMedia/${mediaId("a")}`)).toEqual({
      challengeId: "c1",
      ownerId: "ali",
      penaltyId: ID,
      type: "image",
      storagePath: pathOf("a"),
      width: 1080,
      height: 1920,
      sizeBytes: 10,
      source: "camera",
      capturedAt: null,
      purpose: "penalty_proof",
      createdAt: Timestamp.fromMillis(NOW),
      updatedAt: Timestamp.fromMillis(NOW),
    });
    // The score does not come back with the task done (BR-19).
    expect(await record()).toMatchObject({ score: -20, penaltyCount: 2 });
  });

  it("the camera-only setting does not apply here", async () => {
    await patchChallenge({ "proofRequirements.cameraOnly": true, "proofRequirements.noteRequired": true });
    await upload("a");
    await call(submitPenaltyProofHandler, "ali", { penaltyId: ID, photos: [photo("a", { source: "gallery" })] });
    expect(await penalty()).toMatchObject({ status: "proof_submitted" });
  });

  it("the same photos again succeed without effect, even after the verdict", async () => {
    await submit();
    await send(["a"]);
    await resolve("complete");
    const before = await penalty();
    expect(await errorOf(send(["a"]))).toBeNull();
    expect(await penalty()).toEqual(before);
    expect(await errorOf(submit(["b"]))).toBe("penalty-closed");
  });

  it("is sent once", async () => {
    await submit();
    expect(await errorOf(submit(["b"]))).toBe("penalty-closed");
  });

  it("works in a completed challenge", async () => {
    await patchChallenge({ status: "completed" });
    await submit();
    expect(await penalty()).toMatchObject({ status: "proof_submitted" });
  });

  it("refuses others, a player who has left, points penalties and frozen challenges", async () => {
    for (const uid of ["bob", "mod", "root"]) expect(await errorOf(submit(["a"], uid))).toBe("not-allowed");
    await patchPenalty({ type: "points", status: "applied" });
    expect(await errorOf(send(["a"]))).toBe("penalty-closed");
    await patchPenalty({ type: "social", status: "pending" });
    for (const status of ["frozen", "cancelled"]) {
      await patchChallenge({ status });
      expect(await errorOf(send(["a"]))).toBe("penalty-closed");
    }
    await patchChallenge({ status: "active" });
    await db.doc(participantPath("c1", "ali")).update({ status: "left" });
    expect(await errorOf(send(["a"]))).toBe("not-allowed");
  });

  it.each<[string, object[]]>([
    ["no photo", []],
    ["four photos", ["a", "b", "c", "d"].map((n) => photo(n))],
    ["the same photo twice", [photo("a"), photo("a")]],
    ["a photo without its data", [{ mediaId: mediaId("a") }]],
  ])("refuses %s", async (_label, photos) => {
    await Promise.all(["a", "b", "c", "d"].map((n) => upload(n)));
    expect(await errorOf(call(submitPenaltyProofHandler, "ali", { penaltyId: ID, photos }))).toBe("invalid-content");
  });

  it("refuses files that are missing, elsewhere or not proper photos", async () => {
    expect(await errorOf(send(["nothing"]))).toBe("photo-missing");
    await upload("other", "ali", "c1_ali_20270112");
    expect(await errorOf(send(["other"]))).toBe("photo-missing");
    await upload("png", "ali", ID, "image/png");
    expect(await errorOf(send(["png"]))).toBe("photo-missing");
    await upload("big", "ali", ID, "image/jpeg", 5 * 1024 * 1024);
    expect(await errorOf(send(["big"]))).toBe("photo-missing");
    expect(await penalty()).toMatchObject({ status: "pending", proofMediaIds: [] });
  });

  it("an ID serves only once, whoever used it", async () => {
    await submit(["a"], "bob", "c1_bob_20270111");
    expect(await errorOf(submit(["a"]))).toBe("photo-missing");
    expect(await get(`proofMedia/${mediaId("a")}`)).toMatchObject({ ownerId: "bob" });
  });
});

describe("resolvePenalty (BR-21, BR-22)", () => {
  it.each(["pending", "proof_submitted"])("completes a %s task, which changes no points", async (status) => {
    await patchPenalty({ status });
    const before = await record();
    await resolve("complete");
    expect(await penalty()).toMatchObject({
      status: "completed",
      resolvedBy: "mod",
      resolvedAt: Timestamp.fromMillis(NOW),
      waiveReason: null,
    });
    expect(await record()).toEqual(before);
  });

  it("waiving gives the penalty points back and keeps the -5 for the day", async () => {
    await patchPenalty({ status: "applied", type: "points" });
    await resolve("waive");
    expect(await penalty()).toMatchObject({ status: "waived", resolvedBy: "mod", waiveReason: REASON });
    expect(await record()).toMatchObject({ score: -15, penaltyCount: 1, missedCount: 2 });
    expect((await get(`dailyCheckIns/${ID}`))?.pointsAwarded).toBe(-5);
    expect(await record("bob")).toMatchObject({ score: -20 });
  });

  it("an admin waives a social task too", async () => {
    await resolve("waive", "root");
    expect(await penalty()).toMatchObject({ status: "waived", resolvedBy: "root" });
    expect(await record()).toMatchObject({ score: -15, penaltyCount: 1 });
  });

  it("the penalty of a player who has left can be waived", async () => {
    await db.doc(participantPath("c1", "ali")).update({ status: "left" });
    await resolve("waive");
    expect(await record()).toMatchObject({ status: "left", score: -15, penaltyCount: 1 });
  });

  it("in a completed challenge only the penalty changes", async () => {
    await completeChallenge(db, "c1", OVER);
    const before = await Promise.all([record(), record("bob"), stats(), get("challenges/c1")]);
    expect(before[3]).toMatchObject({ status: "completed" });
    await resolve("waive", "mod", ID, REASON, OVER);
    expect(await penalty()).toMatchObject({ status: "waived", waiveReason: REASON });
    await resolve("complete", "mod", "c1_ali_20270112", null, OVER);
    expect(await penalty("c1_ali_20270112")).toMatchObject({ status: "completed" });
    expect(await Promise.all([record(), record("bob"), stats(), get("challenges/c1")])).toEqual(before);
  });

  it("a points penalty stays once the challenge is completed", async () => {
    await patchPenalty({ status: "applied", type: "points" });
    await patchChallenge({ status: "completed" });
    expect(await errorOf(resolve("waive"))).toBe("penalty-closed");
  });

  it("the same verdict again succeeds without effect; another one is refused", async () => {
    await resolve("waive");
    const before = await Promise.all([penalty(), record()]);
    await resolve("waive", "mod", ID, REASON, NOW + HOUR);
    expect(await Promise.all([penalty(), record()])).toEqual(before);
    expect(await errorOf(resolve("complete"))).toBe("penalty-closed");
    expect(await errorOf(resolve("waive", "root"))).toBe("penalty-closed");
  });

  it("refuses the player, others, and a moderator who has not accepted or is penalised", async () => {
    for (const uid of ["ali", "bob", "eve"]) {
      expect(await errorOf(resolve("complete", uid))).toBe("not-allowed");
      expect(await errorOf(resolve("waive", uid))).toBe("not-allowed");
    }
    await patchChallenge({ moderatorAccepted: false });
    expect(await errorOf(resolve("complete"))).toBe("not-allowed");
    await patchChallenge({ moderatorAccepted: true, moderatorId: "ali" });
    expect(await errorOf(resolve("complete", "ali"))).toBe("not-allowed");
    // An admin has the claim and the role (modules/admin BR-01).
    await user("eve", { globalRole: "admin" });
    expect(await errorOf(resolve("complete", "eve"))).toBe("not-allowed");
    await user("root");
    expect(await errorOf(resolve("complete", "root"))).toBe("not-allowed");
    expect(await penalty()).toMatchObject({ status: "pending" });
  });

  it("refuses in a frozen challenge", async () => {
    await patchChallenge({ status: "frozen" });
    expect(await errorOf(resolve("complete"))).toBe("penalty-closed");
    expect(await errorOf(resolve("waive"))).toBe("penalty-closed");
  });

  it.each<[string, object]>([
    ["an unknown decision", { decision: "reopen" }],
    ["waiving without a reason", { decision: "waive" }],
    ["a short reason", { decision: "waive", reason: "x".repeat(9) }],
    ["a long reason", { decision: "waive", reason: "x".repeat(501) }],
  ])("refuses %s", async (_label, data) => {
    expect(await errorOf(call(resolvePenaltyHandler, "mod", { penaltyId: ID, ...data }))).toBe("invalid-content");
  });

  it("complete and waive at the same time: one wins", async () => {
    await submit();
    const results = await Promise.all([errorOf(resolve("complete")), errorOf(resolve("waive", "root"))]);
    expect([...results].sort()).toEqual(["penalty-closed", null].sort());
    const isWaived = results[1] === null;
    expect(await penalty()).toMatchObject({ status: isWaived ? "waived" : "completed" });
    expect(await record()).toMatchObject({ score: isWaived ? -15 : -20 });
  });

  it("waive and completion at the same time leave a consistent score", async () => {
    await patchPenalty({ status: "applied", type: "points" });
    const [waived] = await Promise.all([
      errorOf(resolve("waive", "mod", ID, REASON, OVER)),
      completeChallenge(db, "c1", OVER),
    ]);
    expect((await get("challenges/c1"))?.status).toBe("completed");
    // Either the waiver came first and counts, or it came too late and does not.
    expect([null, "penalty-closed"]).toContain(waived);
    const score = waived === null ? -15 : -20;
    expect(await record()).toMatchObject({ score, penaltyCount: waived === null ? 1 : 2 });
    expect(await stats()).toMatchObject({ totalScore: score });
  });
});

describe("account deletion (BR-25)", () => {
  const exists = async (path: string) => (await bucket().file(path).exists())[0];
  const streak = (uid: string) =>
    db.doc(`streaks/global_${uid}`).set({ userId: uid, scope: "global", current: 1, longest: 1 });

  beforeEach(async () => {
    await Promise.all([streak("ali"), streak("bob")]);
    await submit(["a"]);
    await submit(["b"], "bob", "c1_bob_20270111");
    // Uploaded, never sent.
    await upload("unsent", "ali", "c1_ali_20270112");
  });

  const expectForgotten = async () => {
    expect(await exists(pathOf("a"))).toBe(false);
    expect(await exists(pathOf("unsent", "ali", "c1_ali_20270112"))).toBe(false);
    expect(await get(`proofMedia/${mediaId("a")}`)).toBeUndefined();
    expect(await get("streaks/global_ali")).toBeUndefined();
    expect(await penalty()).toMatchObject({ status: "proof_submitted", proofMediaIds: [] });
  };

  it("removes the photos and the streak, keeps the penalties and everybody else's", async () => {
    await deleteUserData(db, bucket, "ali");
    await expectForgotten();
    expect(await penalty("c1_ali_20270112")).toMatchObject({ status: "pending", points: 5 });
    expect(await record()).toMatchObject({ score: -20, penaltyCount: 2 });
    expect(await exists(pathOf("b", "bob", "c1_bob_20270111"))).toBe(true);
    expect(await get(`proofMedia/${mediaId("b")}`)).toBeDefined();
    expect(await get("streaks/global_bob")).toBeDefined();
    expect(await penalty("c1_bob_20270111")).toMatchObject({ proofMediaIds: [mediaId("b")] });

    await deleteUserData(db, bucket, "ali");
    await expectForgotten();
  });

  it("a failing step does not stop the others, and the failure shows", async () => {
    const broken: BucketSource = () => {
      const real = bucket();
      return {
        deleteFiles: (options: { prefix: string }) =>
          options.prefix.startsWith("proofs/") ? Promise.reject(new Error("down")) : real.deleteFiles(options),
      } as never;
    };
    await expect(deleteUserData(db, broken, "ali")).rejects.toThrow("cleanup failed");
    await expectForgotten();
  });

  it("afterwards no proof can be registered", async () => {
    await deleteUserData(db, bucket, "ali");
    expect(await errorOf(submit(["c"], "ali", "c1_ali_20270112"))).toBe("account-missing");
  });
});
