/**
 * Notifications against the Firestore emulator: `npm run test:emulator`
 * (modules/notifications). That the triggers are connected at all is up to
 * `npm run test:e2e`.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { syncNotification, Wanted } from "./data/notificationStore";
import { RETENTION_MS } from "./domain/notification";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();

const get = async (path: string): Promise<DocumentData | undefined> => (await db.doc(path).get()).data();
const notification = (id: string) => get(`notifications/${id}`);
/** What the recipient does by tapping it. */
const read = (id: string) => db.doc(`notifications/${id}`).update({ isRead: true });

const user = (uid: string, change: object = {}) =>
  db.doc(`users/${uid}`).set({ uid, username: uid, displayName: `Name ${uid}`, photoUrl: null, status: "active", ...change });

beforeEach(async () => {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: "DELETE" },
  );
  await Promise.all(["mod", "ali", "bob", "zed"].map((uid) => user(uid)));
});
afterAll(() => Promise.all(getApps().map((a) => deleteApp(a))));

describe("syncNotification (§6)", () => {
  const draft = (source: string | null = "s1", change: object = {}) =>
    ({ userId: "ali", type: "comment", source, params: { challengeTitle: "Run" }, ...change }) as Wanted;
  const sync = (wanted: Wanted) => syncNotification(db, "n1", async () => wanted);

  it("creates it unread, for 90 days, with every field", async () => {
    await sync(draft("s1", { actorId: "bob", challengeId: "c1" }));
    const stored = await notification("n1");
    expect(stored).toEqual({
      userId: "ali",
      type: "comment",
      actorId: "bob",
      challengeId: "c1",
      checkInId: null,
      params: { challengeTitle: "Run" },
      source: "s1",
      isRead: false,
      expiresAt: expect.any(Timestamp),
      createdAt: expect.any(Timestamp),
      updatedAt: expect.any(Timestamp),
    });
    expect(stored?.expiresAt.toMillis() - stored?.createdAt.toMillis()).toBe(RETENTION_MS);
  });

  it("the same again changes nothing, also once it was read (BR-02)", async () => {
    await sync(draft());
    await read("n1");
    const before = await notification("n1");
    await Promise.all([sync(draft()), sync(draft())]);
    expect(await notification("n1")).toEqual(before);
  });

  it("something new makes it unread and moves it to the top (BR-01)", async () => {
    await sync(draft());
    await read("n1");
    const before = await notification("n1");
    await sync(draft("s2", { params: { challengeTitle: "Walk" } }));
    const after = await notification("n1");
    expect(after).toMatchObject({ isRead: false, source: "s2", params: { challengeTitle: "Walk" } });
    expect(after?.createdAt.toMillis()).toBeGreaterThan(before?.createdAt.toMillis());
    expect(after?.expiresAt.toMillis() - after?.createdAt.toMillis()).toBe(RETENTION_MS);
  });

  it("goes when there is nothing to report, and stays when it is left alone", async () => {
    await sync(draft());
    await sync("leave");
    expect(await notification("n1")).toBeDefined();
    await sync(null);
    expect(await notification("n1")).toBeUndefined();
    await sync(null);
    await sync("leave");
    expect(await notification("n1")).toBeUndefined();
  });

  it("not for a deleted account (BR-06)", async () => {
    await db.doc("users/ali").delete();
    await sync(draft());
    expect(await notification("n1")).toBeUndefined();
  });

  it("at the same moment as the account is deleted: nothing is written afterwards", async () => {
    await Promise.all([sync(draft()), db.doc("users/ali").delete()]);
    await db.doc("notifications/n1").delete();
    await sync(draft());
    expect(await notification("n1")).toBeUndefined();
  });

  it("the queue: a smaller count is no news, and an earlier deadline is not taken over", async () => {
    const queue = (source: string, count: number) => draft(source, { type: "review_pending", params: { count } });
    await sync(queue("2000", 2));
    await read("n1");
    const before = await notification("n1");
    await sync(queue("1000", 1));
    expect(await notification("n1")).toEqual({ ...before, params: { count: 1 }, updatedAt: expect.any(Timestamp) });
    await sync(queue("1500", 2));
    expect(await notification("n1")).toMatchObject({ isRead: false, source: "2000", params: { count: 2 } });
    await read("n1");
    await sync(queue("3000", 2));
    expect(await notification("n1")).toMatchObject({ isRead: false, source: "3000" });
  });
});
