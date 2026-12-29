/**
 * Notifications against the Firestore emulator: `npm run test:emulator`
 * (modules/notifications). That the triggers are connected at all is up to
 * `npm run test:e2e`.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { syncFriendship, syncInvite, syncMemberNews } from "./data/notificationSources";
import { syncNotification, Wanted } from "./data/notificationStore";
import { MemberNotification, RETENTION_MS } from "./domain/notification";
import { friendshipPath, invitePath, participantPath } from "./paths";
import { handleStatusChange } from "./triggers/onChallengeStatusChange";
import { changesFriendship } from "./triggers/onFriendshipWrite";
import { changesInvite } from "./triggers/onInviteWrite";

const PROJECT = "demo-vow";
if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error("Run with `npm run test:emulator`.");

initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });
const db = getFirestore();

const get = async (path: string): Promise<DocumentData | undefined> => (await db.doc(path).get()).data();
const notification = (id: string) => get(`notifications/${id}`);
/** What the recipient does by tapping it. */
const read = (id: string) => db.doc(`notifications/${id}`).update({ isRead: true });

/** Everybody's notifications, by ID. */
const ids = async () => (await db.collection("notifications").select().get()).docs.map((d) => d.id).sort();

const user = (uid: string, change: object = {}) =>
  db.doc(`users/${uid}`).set({ uid, username: uid, displayName: `Name ${uid}`, photoUrl: null, status: "active", ...change });
const participant = (uid: string, change: object = {}) =>
  db.doc(participantPath("c1", uid)).set({
    challengeId: "c1",
    userId: uid,
    role: "player",
    status: "active",
    acceptedTermsVersion: 1,
    ...change,
  });
const setChallenge = (change: object = {}) =>
  db.doc("challenges/c1").set({
    title: "Morning run",
    ownerId: "ali",
    moderatorId: "mod",
    moderatorAccepted: true,
    status: "active",
    termsVersion: 1,
    ...change,
  });
const patchChallenge = (change: object) => db.doc("challenges/c1").update(change);
const invite = (uid: string, change: object = {}) =>
  db.doc(invitePath("c1", uid)).set({
    challengeId: "c1",
    inviterId: "ali",
    inviteeId: uid,
    role: "player",
    status: "pending",
    challengeSnapshot: { title: "Morning run" },
    ...change,
  });

beforeEach(async () => {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: "DELETE" },
  );
  await Promise.all(["mod", "ali", "bob", "zed"].map((uid) => user(uid)));
  await Promise.all([setChallenge(), participant("ali"), participant("bob"), participant("mod", { role: "moderator" })]);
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

describe("friendships (BR-12)", () => {
  const friendship = (status: string, change: object = {}) =>
    db.doc(friendshipPath("ali", "bob")).set({
      userIds: ["ali", "bob"],
      requesterId: "bob",
      addresseeId: "ali",
      status,
      ...change,
    });
  const sync = () => syncFriendship(db, "ali", "bob");

  it("a request, for the one who is asked", async () => {
    await friendship("pending");
    await sync();
    expect(await ids()).toEqual(["friend_request_ali_bob"]);
    expect(await notification("friend_request_ali_bob")).toMatchObject({
      userId: "ali",
      type: "friend_request",
      actorId: "bob",
      challengeId: null,
      source: null,
      // Names are read from the profile (BR-07).
      params: {},
    });
  });

  it("accepted: the request goes, the one who asked is told; twice changes nothing", async () => {
    await friendship("pending");
    await sync();
    await friendship("accepted");
    await sync();
    expect(await ids()).toEqual(["friend_accepted_bob_ali"]);
    await read("friend_accepted_bob_ali");
    const before = await notification("friend_accepted_bob_ali");
    expect(before).toMatchObject({ userId: "bob", type: "friend_accepted", actorId: "ali" });
    await sync();
    expect(await notification("friend_accepted_bob_ali")).toEqual(before);
  });

  it.each(["declined", "blocked"])("%s: nothing is left, whoever asked", async (status) => {
    await friendship("pending");
    await sync();
    await friendship(status);
    await sync();
    expect(await ids()).toEqual([]);
    await friendship("accepted", { requesterId: "ali", addresseeId: "bob" });
    await sync();
    expect(await ids()).toEqual(["friend_accepted_ali_bob"]);
    await friendship(status);
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("withdrawn before the trigger ran: nothing appears", async () => {
    await friendship("pending");
    await db.doc(friendshipPath("ali", "bob")).delete();
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("not for somebody without an account", async () => {
    await db.doc("users/ali").delete();
    await friendship("pending");
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("only looks when the status or the direction changed", () => {
    const pending = { status: "pending", requesterId: "bob" };
    expect(changesFriendship(undefined, pending)).toBe(true);
    expect(changesFriendship(pending, { ...pending, status: "accepted" })).toBe(true);
    expect(changesFriendship(pending, undefined)).toBe(true);
    expect(changesFriendship(pending, { ...pending, requesterId: "ali" })).toBe(true);
    expect(changesFriendship(pending, { ...pending, updatedAt: 1 })).toBe(false);
  });
});

describe("invites (BR-13)", () => {
  const ID = "invite_c1_zed";
  const sync = () => syncInvite(db, "c1", "zed");

  it("while it is open", async () => {
    await invite("zed");
    await sync();
    expect(await notification(ID)).toMatchObject({
      userId: "zed",
      type: "challenge_invite",
      actorId: "ali",
      challengeId: "c1",
      source: "player",
      params: { challengeTitle: "Morning run" },
    });
    for (const status of ["accepted", "declined", "expired"]) {
      await invite("zed");
      await sync();
      await invite("zed", { status });
      await sync();
      expect(await ids()).toEqual([]);
    }
  });

  it("asked to moderate instead: the same row, new", async () => {
    await invite("zed");
    await sync();
    await read(ID);
    await sync();
    expect((await notification(ID))?.isRead).toBe(true);
    await invite("zed", { role: "moderator" });
    await sync();
    expect(await ids()).toEqual([ID]);
    expect(await notification(ID)).toMatchObject({ type: "moderator_invite", source: "moderator", isRead: false });
  });

  it("a deleted one goes; none for somebody without an account", async () => {
    await invite("zed");
    await sync();
    await db.doc(invitePath("c1", "zed")).delete();
    await sync();
    expect(await ids()).toEqual([]);
    await db.doc("users/zed").delete();
    await invite("zed");
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("only looks at the status and the role, not at a new title or another sending", () => {
    const open = { status: "pending", role: "player", challengeSnapshot: { title: "A" } };
    expect(changesInvite(undefined, open)).toBe(true);
    expect(changesInvite({ ...open, status: "accepted" }, open)).toBe(true);
    expect(changesInvite(open, { ...open, role: "moderator" })).toBe(true);
    expect(changesInvite(open, undefined)).toBe(true);
    expect(changesInvite(open, { ...open, challengeSnapshot: { title: "B" }, sendCount: 2 })).toBe(false);
  });
});

describe("news about a challenge (BR-06, BR-11, BR-18)", () => {
  const all = (type: MemberNotification, ...uids: string[]) => uids.map((uid) => `${type}_c1_${uid}`);
  const change = (before: object, after: object) => handleStatusChange(db, "c1", before, after);

  it("started: every active member, once", async () => {
    await participant("zed", { status: "left" });
    await change({ status: "pending" }, { status: "active" });
    expect(await ids()).toEqual(all("challenge_started", "ali", "bob", "mod"));
    expect(await notification("challenge_started_c1_bob")).toMatchObject({
      userId: "bob",
      actorId: null,
      challengeId: "c1",
      params: { challengeTitle: "Morning run" },
    });
    await read("challenge_started_c1_bob");
    const before = await notification("challenge_started_c1_bob");
    await change({ status: "pending" }, { status: "active" });
    expect(await notification("challenge_started_c1_bob")).toEqual(before);
  });

  it("unfrozen is not started", async () => {
    await change({ status: "frozen" }, { status: "active" });
    await change({ status: "active" }, { status: "frozen" });
    expect(await ids()).toEqual([]);
  });

  it("ended; the order of the triggers does not matter", async () => {
    await patchChallenge({ status: "completed" });
    await change({ status: "active" }, { status: "completed" });
    await change({ status: "pending" }, { status: "active" });
    expect(await ids()).toEqual([
      ...all("challenge_ended", "ali", "bob", "mod"),
      ...all("challenge_started", "ali", "bob", "mod"),
    ]);
  });

  it("cancelled by the scheduler: the owner too, with the reason", async () => {
    await patchChallenge({ status: "cancelled", cancelReason: "not_enough_players" });
    await change({ status: "pending" }, { status: "cancelled" });
    expect(await ids()).toEqual(all("challenge_cancelled", "ali", "bob", "mod"));
    expect((await notification("challenge_cancelled_c1_ali"))?.params).toEqual({
      challengeTitle: "Morning run",
      cancelReason: "not_enough_players",
    });
  });

  it("cancelled by the owner: everybody else (BR-05)", async () => {
    await patchChallenge({ status: "cancelled" });
    await change({ status: "pending" }, { status: "cancelled" });
    expect(await ids()).toEqual(all("challenge_cancelled", "bob", "mod"));
    expect((await notification("challenge_cancelled_c1_bob"))?.params).toEqual({ challengeTitle: "Morning run" });
  });

  it("no longer true when the trigger runs: nothing appears", async () => {
    for (const type of ["challenge_ended", "challenge_cancelled", "terms_changed"] as const) {
      await syncMemberNews(db, "c1", type);
    }
    expect(await ids()).toEqual([]);
  });

  it("somebody without an account gets nothing, the others do", async () => {
    await db.doc("users/ali").delete();
    await change({ status: "pending" }, { status: "active" });
    expect(await ids()).toEqual(all("challenge_started", "bob", "mod"));
  });

  describe("new terms", () => {
    const pending = (termsVersion: number) => ({ status: "pending", termsVersion });
    const terms = async (version: number) => {
      await patchChallenge(pending(version));
      await change(pending(version - 1), pending(version));
    };

    it("for those who agreed to the old ones, not for the owner", async () => {
      await participant("ali", { acceptedTermsVersion: 2 });
      await participant("zed", { acceptedTermsVersion: 2 });
      await terms(2);
      expect(await ids()).toEqual(all("terms_changed", "bob", "mod"));
      expect(await notification("terms_changed_c1_bob")).toMatchObject({ source: "2", params: { challengeTitle: "Morning run" } });
    });

    it("changed again: one row, new; a late trigger changes nothing", async () => {
      await terms(2);
      await terms(3);
      await read("terms_changed_c1_bob");
      const before = await notification("terms_changed_c1_bob");
      expect(before).toMatchObject({ source: "3" });
      await change(pending(1), pending(2));
      expect(await notification("terms_changed_c1_bob")).toEqual(before);
      await terms(4);
      expect(await notification("terms_changed_c1_bob")).toMatchObject({ source: "4", isRead: false });
    });

    it("not for the moderator who is asked again and gets an invite", async () => {
      await invite("mod", { role: "moderator" });
      await terms(2);
      expect(await ids()).toEqual(all("terms_changed", "bob"));
    });

    it("not on publishing, not when only other fields change", async () => {
      await patchChallenge(pending(1));
      await change({ status: "draft" }, pending(1));
      await change(pending(1), pending(1));
      expect(await ids()).toEqual([]);
    });
  });

  it("invites close, badges and notifications do not stop each other (BR-04)", async () => {
    const broken = () => Promise.reject(new Error("broken"));
    const [active, completed] = [{ status: "active" }, { status: "completed" }];
    await patchChallenge(completed);
    await invite("zed", { role: "moderator" });
    await expect(handleStatusChange(db, "c1", active, completed, { notify: broken })).rejects.toThrow("broken");
    expect((await get(invitePath("c1", "zed")))?.status).toBe("expired");
    expect(await ids()).toEqual([]);
    await expect(handleStatusChange(db, "c1", active, completed, { award: broken, close: broken })).rejects.toThrow("broken");
    expect(await ids()).toEqual(all("challenge_ended", "ali", "bob", "mod"));
  });
});
