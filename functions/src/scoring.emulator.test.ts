/**
 * Scores, penalties, streaks and the scheduler's part in them against the
 * Firestore emulator: `npm run test:emulator`. The arithmetic is covered by
 * domain/scoring.test.ts and its neighbours; this is about documents,
 * transactions and time.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { HttpsError } from "firebase-functions/v2/https";
import { CheckInHandler } from "./callable/checkInCallable";
import { appealCheckInHandler, submitCheckInHandler } from "./callable/checkIns";
import { leaveChallengeHandler } from "./callable/leaveChallenge";
import { reviewCheckInHandler } from "./callable/reviewCheckIn";
import { inTransaction } from "./data/challengeStore";
import { loadPlayer, settle } from "./data/standingStore";
import { startOfDay } from "./domain/calendar";
import { CheckInStatus } from "./domain/checkIn";
import { invitePath, participantPath } from "./paths";
import { closeDays } from "./scheduled/closeDays";
import { completeChallenges } from "./scheduled/completeChallenges";
import { runTick } from "./scheduled/dailyChallengeTick";
import { expireCheckIns } from "./scheduled/expireCheckIns";
import { finalizeRejections } from "./scheduled/finalizeRejections";
import { closesInvites, onChallengeStatusChange } from "./triggers/onChallengeStatusChange";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = () => getStorage().bucket();

const ZONE = "Europe/Istanbul";
const HOUR = 3_600_000;
const NOW = Date.parse("2027-01-12T09:00:00Z"); // 12:00 in Istanbul
const START = startOfDay("20270111", ZONE);
const END = startOfDay("20270114", ZONE);
const REASON = "The photo is not readable";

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
  db.doc(`users/${uid}`).set({
    uid,
    username: uid,
    displayName: `Name ${uid}`,
    photoUrl: null,
    status: "active",
    stats: { challengesJoined: 1, challengesWon: 0, totalApproved: 0, totalScore: 0 },
    ...change,
  });
const participant = (uid: string, change: object = {}, id = "c1") =>
  db.doc(participantPath(id, uid)).set({
    challengeId: id,
    userId: uid,
    role: "player",
    status: "active",
    joinedAt: Timestamp.fromMillis(START - HOUR),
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

const idOf = (day: string, uid = "ali", challengeId = "c1") => `${challengeId}_${uid}_202701${day}`;
/** What submitCheckIn writes; without a deadline the status is taken as final. */
const seed = (
  day: string,
  status: CheckInStatus = "pending_review",
  deadlineMs: number | null = status === "pending_review" ? NOW + 48 * HOUR : null,
  uid = "ali",
  challengeId = "c1",
) =>
  db.doc(`dailyCheckIns/${idOf(day, uid, challengeId)}`).set({
    challengeId,
    userId: uid,
    dayKey: `202701${day}`,
    note: null,
    mediaIds: ["m1"],
    status,
    submittedAt: Timestamp.fromMillis(NOW - HOUR),
    statusDeadline: deadlineMs === null ? null : Timestamp.fromMillis(deadlineMs),
    revision: "r1",
    lastReviewId: null,
    extraProofUsed: false,
    appealUsed: false,
    appealReason: null,
  });

const checkIn = (day: string, uid = "ali", challengeId = "c1") => get(`dailyCheckIns/${idOf(day, uid, challengeId)}`);
const record = (uid = "ali", id = "c1") => get(participantPath(id, uid));
const penalty = (day: string, uid = "ali") => get(`penalties/${idOf(day, uid)}`);
const penaltyIds = async () => (await db.collection("penalties").get()).docs.map((d) => d.id).sort();
const globalStreak = (uid = "ali") => get(`streaks/global_${uid}`);

const review = (day: string, decision: string, now = NOW, challengeId = "c1") =>
  call(
    reviewCheckInHandler,
    "mod",
    { checkInId: idOf(day, "ali", challengeId), revision: "r1", decision, reason: REASON },
    now,
  );
const appeal = (day: string, now = NOW) =>
  call(appealCheckInHandler, "ali", { checkInId: idOf(day), reason: REASON }, now);

beforeEach(async () => {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: "DELETE" },
  );
  await Promise.all([
    ...["mod", "ali", "bob"].map((uid) => user(uid)),
    setChallenge(),
    ...["ali", "bob"].map((uid) => participant(uid)),
    participant("mod", { role: "moderator" }),
  ]);
});
afterAll(() => Promise.all(getApps().map((a) => deleteApp(a))));

describe("a decision writes the score (BR-01, BR-24)", () => {
  it("an approval: points, counters and the global streak", async () => {
    await seed("11");
    await review("11", "approve");
    expect(await checkIn("11")).toMatchObject({ status: "approved", pointsAwarded: 11 });
    expect(await record()).toMatchObject({
      score: 11,
      currentStreak: 1,
      longestStreak: 1,
      approvedCount: 1,
      closedThrough: null,
    });
    expect(await globalStreak()).toEqual({
      userId: "ali",
      scope: "global",
      current: 1,
      longest: 1,
      lastDayKey: "20270111",
      runs: [{ first: "20270111", last: "20270111" }],
      createdAt: Timestamp.fromMillis(NOW),
      updatedAt: Timestamp.fromMillis(NOW),
    });
    // Nothing of another player, and nothing of the challenge.
    expect(await record("bob")).toMatchObject({ score: 0 });
    expect((await get("challenges/c1"))?.updatedAt).toBeUndefined();
  });

  it("a late approval also raises what the days after it are worth", async () => {
    await seed("11");
    await seed("12");
    await review("12", "approve");
    expect((await checkIn("12"))?.pointsAwarded).toBe(11);
    expect((await checkIn("11"))?.pointsAwarded).toBeUndefined();
    await review("11", "approve", NOW + HOUR);
    expect([(await checkIn("11"))?.pointsAwarded, (await checkIn("12"))?.pointsAwarded]).toEqual([11, 12]);
    expect(await record()).toMatchObject({ score: 23, currentStreak: 2, approvedCount: 2 });
    expect(await globalStreak()).toMatchObject({ current: 2, lastDayKey: "20270112" });
  });

  it("an automatic approval counts too", async () => {
    await seed("11");
    await expireCheckIns(db, NOW + 48 * HOUR);
    expect(await checkIn("11")).toMatchObject({ status: "auto_approved", pointsAwarded: 11 });
    expect(await record()).toMatchObject({ score: 11 });
    expect(await globalStreak()).toMatchObject({ current: 1 });
  });

  it("a refused appeal is final at once: minus 5 and a penalty", async () => {
    await seed("11");
    await review("11", "reject");
    await appeal("11");
    expect(await record()).toMatchObject({ score: 0, rejectedCount: 0 });
    expect(await penaltyIds()).toEqual([]);

    await review("11", "appeal_reject", NOW + HOUR);
    expect((await checkIn("11"))?.pointsAwarded).toBe(-5);
    expect(await record()).toMatchObject({ score: -10, rejectedCount: 1, penaltyCount: 1 });
    expect(await penalty("11")).toEqual({
      challengeId: "c1",
      userId: "ali",
      checkInId: idOf("11"),
      reason: "rejected",
      type: "points",
      points: 5,
      socialText: null,
      status: "applied",
      proofMediaIds: [],
      resolvedBy: null,
      resolvedAt: null,
      waiveReason: null,
      createdAt: Timestamp.fromMillis(NOW + HOUR),
      updatedAt: Timestamp.fromMillis(NOW + HOUR),
    });
    expect(await globalStreak()).toBeUndefined();
  });

  it.each([
    ["social", { points: 0, status: "pending", socialText: "Buy coffee" }, -5],
    ["both", { points: 5, status: "pending", socialText: "Buy coffee" }, -10],
  ])("a %s penalty waits for the task", async (type, fields, score) => {
    await patchChallenge({ penaltyRule: { type, points: 5, socialText: "Buy coffee", escalation: false } });
    await seed("11", "appealed", NOW + HOUR);
    await review("11", "appeal_reject");
    expect(await penalty("11")).toMatchObject({ type, ...fields });
    expect(await record()).toMatchObject({ score, penaltyCount: 1 });
  });

  it("a points penalty of 0 points is not written", async () => {
    await patchChallenge({ penaltyRule: { type: "points", points: 0, escalation: false } });
    await seed("11", "appealed", NOW + HOUR);
    await review("11", "appeal_reject");
    expect(await penaltyIds()).toEqual([]);
    expect(await record()).toMatchObject({ score: -5, penaltyCount: 0 });
  });

  it("a player who left gets the points but no new penalty (BR-11)", async () => {
    await seed("11", "appealed", NOW + HOUR);
    await participant("ali", { status: "left" });
    await review("11", "appeal_reject");
    expect(await record()).toMatchObject({ score: -5, rejectedCount: 1, penaltyCount: 0, status: "left" });
    expect(await penaltyIds()).toEqual([]);
  });

  it("without an account there is no global streak", async () => {
    await seed("11");
    await db.doc("users/ali").delete();
    await review("11", "approve");
    expect(await record()).toMatchObject({ score: 11 });
    expect(await globalStreak()).toBeUndefined();
  });

  it("what was decided before scores existed is counted at the first settle", async () => {
    await seed("11", "approved");
    await seed("12");
    await review("12", "approve");
    expect([(await checkIn("11"))?.pointsAwarded, (await checkIn("12"))?.pointsAwarded]).toEqual([11, 12]);
    expect(await record()).toMatchObject({ score: 23, approvedCount: 2 });
    // The global streak is not filled in afterwards.
    expect(await globalStreak()).toMatchObject({ runs: [{ first: "20270112", last: "20270112" }] });
  });

  it("an approval over the weekly target is worth 0", async () => {
    await patchChallenge({ frequency: { type: "weekly", timesPerWeek: 1 }, endDate: Timestamp.fromMillis(END + 96 * HOUR) });
    await seed("11", "approved");
    await seed("12");
    await review("12", "approve");
    expect((await checkIn("12"))?.pointsAwarded).toBe(0);
    expect(await record()).toMatchObject({ score: 11, approvedCount: 1 });
  });

  it("two challenges approve at the same time: the global streak has both days", async () => {
    await setChallenge({}, "c2");
    await participant("ali", {}, "c2");
    await seed("11");
    await seed("12", "pending_review", NOW + 48 * HOUR, "ali", "c2");
    await Promise.all([review("11", "approve"), review("12", "approve", NOW, "c2")]);
    expect(await globalStreak()).toMatchObject({ current: 2, longest: 2 });
    expect([(await record())?.score, (await record("ali", "c2"))?.score]).toEqual([11, 11]);
  });

  it("a waived penalty no longer counts", async () => {
    await seed("11", "appealed", NOW + HOUR);
    await review("11", "appeal_reject");
    await inTransaction(db, async (tx) => {
      const player = await loadPlayer(tx, db, "c1", "ali");
      settle(tx, db, player, { waivedPenaltyId: idOf("11") }, NOW);
    });
    expect(await record()).toMatchObject({ score: -5, penaltyCount: 0, rejectedCount: 1 });
  });
});

describe("a rejection becomes final (BR-07)", () => {
  const due = NOW + 24 * HOUR;
  const rejected = async () => {
    await seed("11");
    await review("11", "reject");
  };

  it("when the time to appeal is over, once", async () => {
    await rejected();
    expect(await record()).toMatchObject({ score: 0, rejectedCount: 0 });
    expect(await finalizeRejections(db, due - 1)).toEqual({ finalized: [] });
    expect(await finalizeRejections(db, due)).toEqual({ finalized: [idOf("11")] });
    const after = await checkIn("11");
    expect(after).toMatchObject({ status: "rejected", statusDeadline: null, pointsAwarded: -5 });
    expect(await record()).toMatchObject({ score: -10, rejectedCount: 1, penaltyCount: 1 });
    expect(await penalty("11")).toMatchObject({ reason: "rejected" });
    const settled = await record();
    expect(await finalizeRejections(db, due + HOUR)).toEqual({ finalized: [] });
    expect([await checkIn("11"), await record()]).toEqual([after, settled]);
  });

  it("and cannot be appealed any more", async () => {
    await rejected();
    await finalizeRejections(db, due);
    expect(await errorOf(appeal("11", due - 1))).toBe("deadline-passed");
  });

  it("not in a frozen challenge", async () => {
    await rejected();
    await patchChallenge({ status: "frozen" });
    expect(await finalizeRejections(db, due)).toEqual({ finalized: [] });
    expect((await checkIn("11"))?.statusDeadline).not.toBeNull();
  });

  it("an appeal at the same moment: one of the two wins", async () => {
    await rejected();
    const [appealed] = await Promise.all([errorOf(appeal("11", due - 1)), finalizeRejections(db, due)]);
    const after = await checkIn("11");
    if (appealed === null) {
      expect(after).toMatchObject({ status: "appealed" });
      expect(await penaltyIds()).toEqual([]);
    } else {
      expect([appealed, after?.status, after?.statusDeadline]).toEqual(["deadline-passed", "rejected", null]);
      expect(await penaltyIds()).toEqual([idOf("11")]);
    }
  });

  it("one broken rejection does not stop the others, and is reported", async () => {
    await seed("11", "rejected", due);
    await db
      .doc("dailyCheckIns/broken")
      .set({ status: "rejected", statusDeadline: Timestamp.fromMillis(due - 1), challengeId: "", userId: "ali" });
    await seed("12", "rejected", due);
    await expect(finalizeRejections(db, due, 1)).rejects.toThrow("1 rejection(s) failed");
    expect(await record()).toMatchObject({ rejectedCount: 2, score: -20 });
  });
});

/** The moment the scheduler can close this day of January. */
const closing = (day: number) => startOfDay(`202701${day + 1}`, ZONE) + 5 * 60_000;
const missedIds = (day: string) => [idOf(day), idOf(day, "bob")];
const checkInsOf = async (uid: string) =>
  (await db.collection("dailyCheckIns").where("userId", "==", uid).get()).docs.map((d) => d.id).sort();

describe("closing days (BR-08…11)", () => {
  it("writes the missed check-in, the penalty and how far it got, once", async () => {
    expect(await closeDays(db, closing(11) - 1)).toEqual({ missed: [] });
    expect((await closeDays(db, closing(11))).missed.sort()).toEqual(missedIds("11"));
    const missed = await checkIn("11");
    expect(missed).toEqual({
      challengeId: "c1",
      userId: "ali",
      dayKey: "20270111",
      note: null,
      mediaIds: [],
      status: "missed",
      submittedAt: null,
      statusDeadline: null,
      revision: expect.any(String),
      lastReviewId: null,
      extraProofUsed: false,
      appealUsed: false,
      appealReason: null,
      pointsAwarded: -5,
      createdAt: Timestamp.fromMillis(closing(11)),
      updatedAt: Timestamp.fromMillis(closing(11)),
    });
    expect(await penalty("11")).toMatchObject({ reason: "missed", checkInId: idOf("11"), points: 5 });
    const settled = await record();
    expect(settled).toMatchObject({ score: -10, missedCount: 1, penaltyCount: 1, closedThrough: "20270111" });
    expect((await get("challenges/c1"))?.closedThrough).toBe("20270111");

    expect(await closeDays(db, closing(11) + HOUR)).toEqual({ missed: [] });
    expect([await checkIn("11"), await record()]).toEqual([missed, settled]);
  });

  it("closes all the days the scheduler was away, and stops at the last", async () => {
    await closeDays(db, closing(19));
    expect(await checkInsOf("ali")).toEqual([idOf("11"), idOf("12"), idOf("13")]);
    expect(await record()).toMatchObject({ score: -30, missedCount: 3, closedThrough: "20270113" });
  });

  it("advances without a missed day, which ends a weekly streak", async () => {
    await patchChallenge({ frequency: { type: "weekly", timesPerWeek: 1 }, endDate: Timestamp.fromMillis(startOfDay("20270125", ZONE)) });
    await participant("bob", { status: "left" });
    await seed("11", "approved");
    await seed("18", "rejected");
    await closeDays(db, closing(17));
    expect(await record()).toMatchObject({ currentStreak: 1, missedCount: 0, closedThrough: "20270117" });
    expect(await closeDays(db, closing(24))).toEqual({ missed: [] });
    expect(await record()).toMatchObject({ currentStreak: 0, longestStreak: 1, closedThrough: "20270124" });
  });

  it("leaves alone who left, a moderator who does not play, and a frozen challenge", async () => {
    await participant("bob", { status: "left" });
    await patchChallenge({ status: "frozen" });
    expect(await closeDays(db, closing(11))).toEqual({ missed: [] });
    await patchChallenge({ status: "active" });
    expect(await closeDays(db, closing(11))).toEqual({ missed: [idOf("11")] });
    expect([await checkInsOf("bob"), await checkInsOf("mod")]).toEqual([[], []]);
  });

  it("D10: the day of a start too late in the day is not missed", async () => {
    await patchChallenge({ startedAt: Timestamp.fromMillis(START + 12 * HOUR) });
    expect(await closeDays(db, closing(11))).toEqual({ missed: [] });
    expect(await record()).toMatchObject({ score: 0, closedThrough: "20270111" });
    expect((await closeDays(db, closing(12))).missed.sort()).toEqual(missedIds("12"));
  });

  it("a proof sent in the last second is not missed", async () => {
    const last = startOfDay("20270112", ZONE) - 1000;
    const data = { challengeId: "c1", dayKey: "20270111", note: null, photos: [] as object[] };
    const mediaId = "a".padEnd(16, "0");
    await bucket()
      .file(`proofs/c1/ali/${idOf("11")}/${mediaId}.jpg`)
      .save(Buffer.alloc(10), { contentType: "image/jpeg", resumable: false });
    data.photos = [{ mediaId, width: 10, height: 10, source: "camera" }];
    const [sent] = await Promise.all([
      errorOf(call(submitCheckInHandler, "ali", data, last)),
      // Losing the race fails the run for this player; the next one finishes it.
      closeDays(db, closing(11)).catch(() => null),
    ]);
    await closeDays(db, closing(11));
    const after = await checkIn("11");
    if (sent === null) {
      expect(after?.status).toBe("pending_review");
      expect(await penalty("11")).toBeUndefined();
      expect(await record()).toMatchObject({ score: 0, missedCount: 0, closedThrough: "20270111" });
    } else {
      expect([sent, after?.status]).toEqual(["already-submitted", "missed"]);
    }
  });

  it("leaving at the same moment: the record matches what was written", async () => {
    await db.doc("challenges/c1").update({ memberIds: ["ali", "bob", "mod"], participantCount: 2 });
    await Promise.all([
      leaveChallengeHandler(db, auth("bob"), { challengeId: "c1" }, closing(11)),
      closeDays(db, closing(11)),
    ]);
    const missed = (await checkInsOf("bob")).length;
    expect(await record("bob")).toMatchObject({ status: "left", missedCount: missed, penaltyCount: missed });
  });

  it("a deleted account misses nothing, and does not hold the challenge up", async () => {
    await db.doc("users/ali").delete();
    expect((await closeDays(db, closing(12))).missed.filter((id) => id.startsWith("c1_ali"))).toEqual([]);
    expect(await record()).toMatchObject({ score: 0, missedCount: 0, closedThrough: "20270112" });
  });

  it("one broken challenge or player does not stop the others, and is reported", async () => {
    await setChallenge({ timezone: "Nowhere/Nothing" }, "c0");
    await db.doc("challengeParticipants/c1_x").set({ challengeId: "c1", userId: "x//y", role: "player", status: "active" });
    // c0 itself, and c1 through its broken player.
    await expect(closeDays(db, closing(11))).rejects.toThrow("2 challenge(s) failed");
    expect((await checkInsOf("ali")).length).toBe(1);
    // Somebody is not done, so the challenge is looked at again.
    expect((await get("challenges/c1"))?.closedThrough).toBeUndefined();
  });
});

describe("completing challenges (BR-12…17)", () => {
  const after = closing(13);
  const approved = async (uid = "ali") => {
    for (const day of ["11", "12", "13"]) await seed(day, "approved", null, uid);
  };
  const challenge = async () => (await get("challenges/c1")) as DocumentData;
  const stats = async (uid: string) => (await get(`users/${uid}`))?.stats;

  it("writes bonus, rank, winners and statistics, once", async () => {
    await approved();
    await closeDays(db, after);
    expect(await completeChallenges(db, after)).toEqual({ completed: ["c1"] });
    expect(await challenge()).toMatchObject({ status: "completed", winnerIds: ["ali"] });
    expect(await record()).toMatchObject({ score: 86, perfectBonus: 50, rank: 1 });
    expect(await record("bob")).toMatchObject({ score: -30, perfectBonus: 0, rank: 2 });
    expect(await record("mod")).toMatchObject({ score: 0, rank: null });
    expect(await stats("ali")).toEqual({ challengesJoined: 1, challengesWon: 1, totalApproved: 3, totalScore: 86 });
    expect(await stats("bob")).toEqual({ challengesJoined: 1, challengesWon: 0, totalApproved: 0, totalScore: -30 });
    expect(await stats("mod")).toMatchObject({ totalScore: 0 });

    const written = [await challenge(), await record(), await stats("ali")];
    expect(await completeChallenges(db, after + HOUR)).toEqual({ completed: [] });
    expect(await runTick(db, after + HOUR)).toMatchObject({ completed: [], missed: [] });
    expect([await challenge(), await record(), await stats("ali")]).toEqual(written);
  });

  it("two runs at the same time count once", async () => {
    await approved();
    await closeDays(db, after);
    const runs = await Promise.all([completeChallenges(db, after), completeChallenges(db, after)]);
    expect(runs.flatMap((r) => r.completed)).toEqual(["c1"]);
    expect(await stats("ali")).toMatchObject({ challengesWon: 1, totalScore: 86 });
    expect(await record()).toMatchObject({ score: 86 });
  });

  it.each([
    ["a day is not closed", async () => patchChallenge({ status: "active" })],
    ["a proof waits for the moderator", () => closed("pending_review", after + HOUR)],
    ["more proof is asked for", () => closed("needs_more_proof", after + HOUR)],
    ["an appeal waits", () => closed("appealed", after + HOUR)],
    ["a rejection can be appealed", () => closed("rejected", after + HOUR)],
    [
      "the proof of somebody who left waits",
      async () => {
        await participant("bob", { status: "left" });
        await seed("11", "pending_review", after + HOUR, "bob");
        await closeDays(db, after);
      },
    ],
  ] as [string, () => Promise<unknown>][])("not while %s", async (_why, arrange) => {
    await arrange();
    expect(await completeChallenges(db, after)).toEqual({ completed: [] });
    expect((await challenge()).status).toBe("active");
  });

  async function closed(status: CheckInStatus, deadlineMs: number) {
    await seed("11", status, deadlineMs);
    await closeDays(db, after);
  }

  it("not before the last day is over, and not while frozen", async () => {
    await participant("ali", { status: "left" });
    await participant("bob", { status: "left" });
    expect(await completeChallenges(db, END - 1)).toEqual({ completed: [] });
    await patchChallenge({ status: "frozen" });
    expect(await completeChallenges(db, END)).toEqual({ completed: [] });
  });

  it("a deleted account does not stand in the way", async () => {
    await closeDays(db, after);
    await db.doc("users/bob").delete();
    expect(await completeChallenges(db, after)).toEqual({ completed: ["c1"] });
    expect(await get("users/bob")).toBeUndefined();
    expect(await challenge()).toMatchObject({ winnerIds: [] });
    expect(await record("bob")).toMatchObject({ rank: 1 });
  });

  it("ends when everybody left, with nobody ranked", async () => {
    await participant("ali", { status: "left", score: 11, approvedCount: 1 });
    await participant("bob", { status: "left" });
    expect(await completeChallenges(db, END)).toEqual({ completed: ["c1"] });
    expect(await challenge()).toMatchObject({ winnerIds: [] });
    expect(await record()).toMatchObject({ rank: null, score: 11 });
    expect(await stats("ali")).toMatchObject({ totalScore: 0 });
  });

  it("one broken challenge does not stop the others, and is reported", async () => {
    await setChallenge({ timezone: "Nowhere/Nothing" }, "c0");
    await closeDays(db, after).catch(() => null);
    await expect(completeChallenges(db, after, 1)).rejects.toThrow("1 challenge(s) failed");
    expect((await challenge()).status).toBe("completed");
  });

  it("one run of the scheduler goes all the way, in order", async () => {
    await seed("11");
    await seed("12", "rejected", NOW + 24 * HOUR);
    expect(await runTick(db, closing(14))).toMatchObject({
      autoApproved: [idOf("11")],
      finalized: [idOf("12")],
      completed: ["c1"],
    });
    expect(await record()).toMatchObject({ approvedCount: 1, rejectedCount: 1, missedCount: 1 });
  });

  it("closes the open invite for a moderator, which freezing does not", async () => {
    expect([
      closesInvites("pending", "active"),
      closesInvites("pending", "cancelled"),
      closesInvites("active", "completed"),
      closesInvites("active", "frozen"),
      closesInvites("frozen", "active"),
      closesInvites("draft", "pending"),
      closesInvites("pending", "pending"),
      closesInvites("completed", "completed"),
    ]).toEqual([true, true, true, false, false, false, false, false]);

    await patchChallenge({ moderatorId: "eve", moderatorAccepted: false });
    await db.doc(invitePath("c1", "eve")).set({ challengeId: "c1", inviteeId: "eve", role: "moderator", status: "pending" });
    const moveTo = async (status: string) => {
      const before = await db.doc("challenges/c1").get();
      await patchChallenge({ status });
      const after = await db.doc("challenges/c1").get();
      await onChallengeStatusChange.run({ data: { before, after }, params: { challengeId: "c1" } } as never);
      return (await get(invitePath("c1", "eve")))?.status;
    };
    expect(await moveTo("frozen")).toBe("pending");
    expect(await moveTo("active")).toBe("pending");
    expect(await moveTo("completed")).toBe("expired");
  });
});
