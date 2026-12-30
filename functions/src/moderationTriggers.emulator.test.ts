/**
 * What the triggers do after an admin decided (modules/admin §8.4, §10), against
 * the Firestore and Storage emulators: `npm run test:emulator`. That they are
 * connected at all is up to `npm run test:e2e`.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { syncDecision, syncReport } from "./data/notificationSources";
import { handleModerationAction } from "./triggers/onModerationActionCreate";
import { closesReport } from "./triggers/onReportWrite";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();
const bucket = () => getStorage().bucket();
const MINUTE = 60_000;

const get = async (path: string): Promise<DocumentData | undefined> => (await db.doc(path).get()).data();
const notifications = async () =>
  (await db.collection("notifications").get()).docs.map((d): DocumentData & { id: string } => ({ id: d.id, ...d.data() }));
const upload = (path: string) => bucket().file(path).save(Buffer.alloc(10), { contentType: "image/jpeg", resumable: false });
const files = async () => (await bucket().getFiles())[0].map((file) => file.name).sort();

/** Stores the action and does what its trigger does. */
async function act(change: object, now = Date.now()) {
  const action = {
    adminId: "root",
    subjectId: "ali",
    targetType: "user",
    targetId: "ali",
    content: "none",
    account: "none",
    days: null,
    reason: "Insulting another member",
    reportCount: 0,
    createdAt: Timestamp.fromMillis(now),
    ...change,
  };
  await db.doc("moderationActions/a1").set(action);
  await handleModerationAction(db, bucket, "a1", action);
}

beforeEach(async () => {
  await Promise.all([
    fetch(
      `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
      { method: "DELETE" },
    ),
    bucket().deleteFiles(),
  ]);
  await Promise.all(["ali", "al", "bob"].map((uid) => db.doc(`users/${uid}`).set({ uid, username: uid, status: "active" })));
});
afterAll(() => Promise.all(getApps().map((app) => deleteApp(app))));

describe("a warning", () => {
  it("tells the person why, but not who", async () => {
    await act({ account: "warn", content: "remove", targetType: "comment", targetId: "k1" });
    const all = await notifications();
    expect(all).toMatchObject([
      { id: "warning_a1", userId: "ali", type: "warning", actorId: null, params: { reason: "Insulting another member" } },
    ]);
    expect(JSON.stringify(all)).not.toContain("root");
  });

  it("once, also if the trigger runs twice", async () => {
    await act({ account: "warn" });
    await db.doc("notifications/warning_a1").update({ isRead: true });
    await act({ account: "warn" });
    expect(await notifications()).toMatchObject([{ isRead: true }]);
  });

  it.each([
    ["none", {}],
    ["suspend", { days: 7 }],
    ["ban", {}],
    ["reinstate", {}],
    ["grant_admin", {}],
  ])("nothing for %s", async (account, change) => {
    await act({ account, ...change });
    expect(await notifications()).toEqual([]);
  });

  it("nothing for an account that was deleted meanwhile", async () => {
    await db.doc("users/ali").delete();
    await act({ account: "warn" });
    expect(await notifications()).toEqual([]);
  });
});

describe("a closed report (BR-11)", () => {
  const report = (change: object) =>
    db.doc("reports/r1").set({ reporterId: "bob", targetType: "user", targetId: "ali", reason: "Rude", status: "open", ...change });

  it.each(["resolved", "dismissed"])("%s: whoever reported is told that it was read, not what came of it", async (status) => {
    await report({ status, resolvedBy: "root", actionId: "a1" });
    await syncReport(db, "r1");
    const all = await notifications();
    expect(all).toMatchObject([{ id: "report_r1", userId: "bob", type: "report_reviewed", actorId: null, params: {} }]);
    expect(JSON.stringify(all)).not.toMatch(/root|ali|resolved|dismissed|Rude/);
  });

  it.each([
    ["still open", {}],
    ["closed because the account is gone", { status: "dismissed" }],
    ["whoever reported is gone", { status: "resolved", resolvedBy: "root", reporterId: null }],
  ])("nothing: %s", async (_label, change) => {
    await report(change);
    await syncReport(db, "r1");
    expect(await notifications()).toEqual([]);
  });

  it("only closing counts", () => {
    expect(closesReport({ status: "open" }, { status: "resolved" })).toBe(true);
    expect(closesReport({ status: "open" }, { status: "dismissed" })).toBe(true);
    expect(closesReport(undefined, { status: "open" })).toBe(false);
    expect(closesReport({ status: "resolved", reporterId: "bob" }, { status: "resolved", reporterId: null })).toBe(false);
    expect(closesReport({ status: "open" }, undefined)).toBe(false);
  });
});

it("a removed check-in renews the line of its decision", async () => {
  await db.doc("challenges/c1").set({ title: "Run", status: "active" });
  await db.doc("challengeParticipants/c1_ali").set({ status: "active" });
  const setDecision = async (id: string, decision: string, status: string) => {
    await db.doc(`checkInReviews/${id}`).set({ decision, reviewerId: "admin", reason: null });
    await db.doc("dailyCheckIns/c1_ali_20270111").set({
      challengeId: "c1",
      userId: "ali",
      dayKey: "20270111",
      status,
      lastReviewId: id,
    });
    await syncDecision(db, "c1_ali_20270111");
  };
  await setDecision("v1", "approve", "approved");
  await setDecision("v2", "remove", "rejected");
  expect(await notifications()).toMatchObject([
    { id: "decision_c1_ali_20270111", type: "checkin_rejected", actorId: null, isRead: false, params: { decision: "remove" } },
  ]);
});

describe("files", () => {
  const day = "proofs/c1/ali/c1_ali_20270111";
  const removal = { targetType: "checkin", targetId: "c1_ali_20270111", content: "remove" };

  it("all photos of the check-in, also those replaced earlier, and of no other", async () => {
    const others = ["proofs/c1/ali/c1_ali_20270112/m1.jpg", "proofs/c1/al/c1_al_20270111/m1.jpg", "avatars/ali/avatar.jpg"];
    await Promise.all([`${day}/m1.jpg`, `${day}/old.jpg`, ...others].map(upload));
    for (let i = 0; i < 2; i++) await act(removal);
    expect(await files()).toEqual([...others].sort());
  });

  it("nothing without a removal", async () => {
    await Promise.all([`${day}/m1.jpg`, "avatars/ali/avatar.jpg"].map(upload));
    await act({ ...removal, content: "none", account: "warn" });
    await act({ targetType: "comment", targetId: "k1", content: "remove" });
    await act({ account: "ban" });
    expect(await files()).toHaveLength(2);
  });

  it("the avatar of a cleaned profile, and only theirs", async () => {
    await Promise.all(["avatars/ali/avatar.jpg", "avatars/al/avatar.jpg"].map(upload));
    await act({ content: "remove" }, Date.now() + MINUTE);
    expect(await files()).toEqual(["avatars/al/avatar.jpg"]);
  });

  it("not one that was uploaded since", async () => {
    await upload("avatars/ali/avatar.jpg");
    await act({ content: "remove" }, Date.now() - MINUTE);
    expect(await files()).toEqual(["avatars/ali/avatar.jpg"]);
  });

  it("a warning reaches the person even if the files cannot be deleted", async () => {
    const action = { ...removal, account: "warn", subjectId: "ali", reason: "Insulting", createdAt: Timestamp.now() };
    await db.doc("moderationActions/a1").set(action);
    const broken = () => {
      throw new Error("no bucket");
    };
    await expect(handleModerationAction(db, broken, "a1", action)).rejects.toThrow("no bucket");
    expect(await notifications()).toHaveLength(1);
  });
});

it("somebody else's folder cannot be reached through the ID", async () => {
  await upload("proofs/c1/ali/c1_ali_20270111/m1.jpg");
  await act({ targetType: "checkin", targetId: "c1", content: "remove" });
  expect(await files()).toHaveLength(1);
  expect(await get("notifications/warning_a1")).toBeUndefined();
});
