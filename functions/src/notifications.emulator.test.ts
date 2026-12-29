/**
 * Notifications against the Firestore emulator: `npm run test:emulator`
 * (modules/notifications). That the triggers are connected at all is up to
 * `npm run test:e2e`.
 */
import { deleteApp, getApps, initializeApp } from "firebase-admin/app";
import { DocumentData, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import {
  syncBadge,
  syncComment,
  syncDecision,
  syncFriendship,
  syncInvite,
  syncMemberNews,
  syncPenalty,
  syncReviewQueue,
} from "./data/notificationSources";
import { deleteNotifications } from "./data/checkInCleanup";
import { syncNotification, Wanted } from "./data/notificationStore";
import { MemberNotification, RETENTION_MS } from "./domain/notification";
import { friendshipPath, invitePath, participantPath } from "./paths";
import { handleStatusChange } from "./triggers/onChallengeStatusChange";
import { handleCheckInWrite } from "./triggers/onCheckInWrite";
import { handleCommentWrite } from "./triggers/onCommentWrite";
import { changesFriendship } from "./triggers/onFriendshipWrite";
import { changesInvite } from "./triggers/onInviteWrite";
import { changesPenalty } from "./triggers/onPenaltyWrite";
import { deleteUserData } from "./triggers/onUserDelete";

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
const HOUR = 3_600_000;
const NOW = Date.parse("2027-01-12T09:00:00Z");
const deadline = (hours: number) => Timestamp.fromMillis(NOW + hours * HOUR);
const checkInId = (uid: string, day = "20270112") => `c1_${uid}_${day}`;
const checkInPathOf = (uid: string, day?: string) => `dailyCheckIns/${checkInId(uid, day)}`;
const setCheckIn = (uid: string, change: object = {}, day = "20270112") =>
  db.doc(checkInPathOf(uid, day)).set({
    challengeId: "c1",
    userId: uid,
    dayKey: day,
    status: "pending_review",
    statusDeadline: deadline(48),
    lastReviewId: null,
    ...change,
  });
const setReview = (id: string, decision: string) => db.doc(`checkInReviews/${id}`).set({ decision });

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

  it("a record without a title does not fail for good", async () => {
    await sync(draft(null, { params: { challengeTitle: undefined } }));
    expect((await notification("n1"))?.params).toEqual({ challengeTitle: null });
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
    const award = jest.fn(() => Promise.resolve());
    await expect(handleStatusChange(db, "c1", active, completed, { notify: broken, award })).rejects.toThrow("broken");
    expect(award).toHaveBeenCalledTimes(1);
    expect((await get(invitePath("c1", "zed")))?.status).toBe("expired");
    expect(await ids()).toEqual([]);
    await expect(handleStatusChange(db, "c1", active, completed, { award: broken, close: broken })).rejects.toThrow("broken");
    expect(await ids()).toEqual(all("challenge_ended", "ali", "bob", "mod"));
  });
});

describe("the review queue (BR-14)", () => {
  const ID = "review_pending_c1_mod";
  const sync = () => syncReviewQueue(db, "c1");

  it("one row per challenge; what was decided only lowers the count", async () => {
    await setCheckIn("ali");
    await setCheckIn("bob", { status: "appealed", statusDeadline: deadline(50) });
    await setCheckIn("zed", { status: "needs_more_proof", statusDeadline: deadline(60) });
    await sync();
    expect(await ids()).toEqual([ID]);
    const source = String(deadline(50).toMillis());
    expect(await notification(ID)).toMatchObject({
      userId: "mod",
      type: "review_pending",
      actorId: null,
      challengeId: "c1",
      source,
      params: { challengeTitle: "Morning run", count: 2 },
    });
    await read(ID);
    const before = await notification(ID);
    await sync();
    expect(await notification(ID)).toEqual(before);

    await setCheckIn("bob", { status: "approved", statusDeadline: null });
    await sync();
    expect(await notification(ID)).toMatchObject({ isRead: true, source, createdAt: before?.createdAt, params: { count: 1 } });

    await setCheckIn("zed", { status: "pending_review", statusDeadline: deadline(70) });
    await sync();
    expect(await notification(ID)).toMatchObject({ isRead: false, params: { count: 2 } });

    await Promise.all(["ali", "zed"].map((uid) => setCheckIn(uid, { status: "approved", statusDeadline: null })));
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("deleted and sent again on the same day is new, under the same ID", async () => {
    await setCheckIn("ali");
    await sync();
    await read(ID);
    await setCheckIn("ali", { statusDeadline: deadline(49) });
    await sync();
    expect(await notification(ID)).toMatchObject({ isRead: false, params: { count: 1 } });
  });

  it("a moderator who plays does not see their own (BR-05)", async () => {
    await setCheckIn("mod", { statusDeadline: deadline(90) });
    await sync();
    expect(await ids()).toEqual([]);
    await setCheckIn("ali");
    await sync();
    expect(await notification(ID)).toMatchObject({ source: String(deadline(48).toMillis()), params: { count: 1 } });
  });

  it("not before the moderator accepted; whoever takes over sees it at once", async () => {
    await patchChallenge({ moderatorId: "zed", moderatorAccepted: false });
    await setCheckIn("ali");
    await sync();
    expect(await ids()).toEqual([]);
    await patchChallenge({ moderatorAccepted: true });
    const active = { status: "active" };
    await handleStatusChange(db, "c1", { ...active, moderatorAccepted: false }, { ...active, moderatorAccepted: true });
    expect(await ids()).toEqual(["review_pending_c1_zed"]);
  });

  it("seven at the same moment: seven", async () => {
    const names = Array.from({ length: 7 }, (_, i) => `p${i}`);
    await Promise.all(
      names.map(async (uid, i) => {
        await setCheckIn(uid, { statusDeadline: deadline(48 + i / 100) });
        await sync();
      }),
    );
    expect(await notification(ID)).toMatchObject({ isRead: false, params: { count: 7 } });
  });

  it("a decision and a new one at the same moment", async () => {
    await setCheckIn("ali");
    await sync();
    await read(ID);
    await Promise.all([
      setCheckIn("ali", { status: "approved", statusDeadline: null }).then(sync),
      setCheckIn("bob", { statusDeadline: deadline(49) }).then(sync),
    ]);
    expect(await notification(ID)).toMatchObject({ isRead: false, params: { count: 1 } });
  });

  it("not for a deleted account", async () => {
    await db.doc("users/mod").delete();
    await setCheckIn("ali");
    await sync();
    expect(await ids()).toEqual([]);
  });
});

describe("decisions (BR-15)", () => {
  const ID = `decision_${checkInId("ali")}`;
  const sync = () => syncDecision(db, checkInId("ali"));
  const decided = async (decision: string, status: string, reviewId = "r1") => {
    await setReview(reviewId, decision);
    await setCheckIn("ali", { status, lastReviewId: reviewId, statusDeadline: null });
  };

  it("not for a player whose account is gone but who is still listed (BR-06)", async () => {
    await decided("approve", "approved");
    await db.doc("users/ali").delete();
    await sync();
    expect(await ids()).toEqual([]);
  });

  it.each([
    ["approve", "approved", "checkin_approved"],
    ["auto_approve", "auto_approved", "checkin_approved"],
    ["appeal_approve", "approved", "checkin_approved"],
    ["reject", "rejected", "checkin_rejected"],
    ["auto_reject", "rejected", "checkin_rejected"],
    ["appeal_reject", "rejected", "checkin_rejected"],
    ["request_more_proof", "needs_more_proof", "more_proof_requested"],
  ])("%s", async (decision, status, type) => {
    await decided(decision, status);
    await sync();
    expect(await ids()).toEqual([ID]);
    expect(await notification(ID)).toMatchObject({
      userId: "ali",
      type,
      actorId: null,
      challengeId: "c1",
      checkInId: checkInId("ali"),
      source: "r1",
      params: { challengeTitle: "Morning run", dayKey: "20270112", decision },
    });
    await read(ID);
    const before = await notification(ID);
    await sync();
    expect(await notification(ID)).toEqual(before);
  });

  it("one row from the request to the last word", async () => {
    await decided("request_more_proof", "needs_more_proof");
    await sync();
    // The photo arrives.
    await setCheckIn("ali", { lastReviewId: "r1" });
    await sync();
    expect(await ids()).toEqual([]);
    await decided("reject", "rejected", "r2");
    await sync();
    await read(ID);
    // Appealed: the rejection stays as it is.
    await setCheckIn("ali", { status: "appealed", lastReviewId: "r2" });
    await sync();
    expect(await notification(ID)).toMatchObject({ type: "checkin_rejected", isRead: true });
    await decided("appeal_reject", "rejected", "r3");
    await sync();
    expect(await ids()).toEqual([ID]);
    expect(await notification(ID)).toMatchObject({ isRead: false, source: "r3", params: { decision: "appeal_reject" } });
  });

  it("the trigger of the rejection may run after the appeal", async () => {
    await setReview("r1", "reject");
    await setCheckIn("ali", { status: "appealed", lastReviewId: "r1" });
    await sync();
    expect(await notification(ID)).toMatchObject({ type: "checkin_rejected" });
  });

  it("nothing without a decision, and none is left when the check-in is gone", async () => {
    await setCheckIn("ali");
    await sync();
    expect(await ids()).toEqual([]);
    await decided("request_more_proof", "needs_more_proof");
    await sync();
    await db.doc(checkInPathOf("ali")).delete();
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("nothing new for somebody who left, but the old ones stay (BR-06, §11)", async () => {
    await decided("reject", "rejected");
    await sync();
    const before = await notification(ID);
    await participant("ali", { status: "left" });
    await decided("appeal_approve", "approved", "r2");
    await sync();
    expect(await notification(ID)).toEqual(before);
    await db.doc(`notifications/${ID}`).delete();
    await sync();
    expect(await ids()).toEqual([]);
  });
});

describe("onCheckInWrite", () => {
  const seen = async (before: object | undefined, after: object | undefined) => {
    const calls: string[] = [];
    await handleCheckInWrite(db, checkInId("ali"), before && { challengeId: "c1", ...before }, after && { challengeId: "c1", ...after }, {
      queue: async (_db, id) => void calls.push(`queue ${id}`),
      decide: async (_db, id) => void calls.push(`decision ${id}`),
    });
    return calls;
  };
  const queue = "queue c1";
  const decision = `decision ${checkInId("ali")}`;
  const open = { status: "pending_review", statusDeadline: deadline(48), lastReviewId: null };
  const later = { ...open, statusDeadline: deadline(50) };

  it.each([
    ["sent", undefined, open, [queue]],
    ["deleted", open, undefined, [queue]],
    ["deleted and sent again, seen as one write", open, later, [queue]],
    ["approved", open, { status: "approved", statusDeadline: null, lastReviewId: "r1" }, [queue, decision]],
    ["more proof asked for", open, { status: "needs_more_proof", statusDeadline: deadline(12), lastReviewId: "r1" }, [queue, decision]],
    [
      "more proof sent",
      { status: "needs_more_proof", statusDeadline: deadline(12), lastReviewId: "r1" },
      { ...later, lastReviewId: "r1" },
      [queue, decision],
    ],
    [
      "too late with more proof",
      { status: "needs_more_proof", statusDeadline: deadline(12), lastReviewId: "r1" },
      { status: "rejected", statusDeadline: deadline(36), lastReviewId: "r2" },
      [decision],
    ],
    [
      "appealed",
      { status: "rejected", statusDeadline: deadline(24), lastReviewId: "r1" },
      { status: "appealed", statusDeadline: deadline(48), lastReviewId: "r1" },
      [queue],
    ],
  ])("%s", async (_name, before, after, expected) => {
    expect(await seen(before, after)).toEqual(expected);
  });

  it("looks at nothing when it is not concerned", async () => {
    // Deadlines are objects, so a copy has to count as equal.
    const copy = { ...open, statusDeadline: deadline(48) };
    const approved = { status: "approved", statusDeadline: null, lastReviewId: "r1" };
    expect(await seen(open, { ...copy, reactions: { bob: "fire" } })).toEqual([]);
    expect(await seen(open, { ...copy, commentCount: 1 })).toEqual([]);
    expect(await seen(open, { ...copy, revision: "x", note: "edited" })).toEqual([]);
    expect(await seen(approved, { ...approved, pointsAwarded: 10 })).toEqual([]);
    expect(await seen(undefined, { status: "missed", statusDeadline: null, lastReviewId: null })).toEqual([]);
    const rejected = { status: "rejected", statusDeadline: deadline(24), lastReviewId: "r1" };
    expect(await seen(rejected, { ...rejected, statusDeadline: null })).toEqual([]);
  });

  it("the queue and the decision do not stop each other", async () => {
    await setReview("r1", "approve");
    await setCheckIn("ali", { status: "approved", statusDeadline: null, lastReviewId: "r1" });
    const after = { challengeId: "c1", status: "approved", lastReviewId: "r1" };
    const broken = () => Promise.reject(new Error("broken"));
    await expect(
      handleCheckInWrite(db, checkInId("ali"), { challengeId: "c1", ...open }, after, { queue: broken }),
    ).rejects.toThrow("broken");
    expect(await ids()).toEqual([`decision_${checkInId("ali")}`]);
  });
});

describe("penalties (BR-16)", () => {
  const PENALTY = checkInId("ali");
  const ID = `penalty_${PENALTY}`;
  const penalty = (change: object = {}) =>
    db.doc(`penalties/${PENALTY}`).set({
      challengeId: "c1",
      userId: "ali",
      checkInId: PENALTY,
      type: "both",
      points: 5,
      socialText: "Coffee",
      status: "pending",
      ...change,
    });
  const sync = () => syncPenalty(db, PENALTY);

  it("created, then waived: one row, new; without the task itself (BR-07)", async () => {
    await penalty();
    await sync();
    const expected = {
      userId: "ali",
      type: "penalty_created",
      challengeId: "c1",
      source: "created",
      params: { challengeTitle: "Morning run", dayKey: "20270112", points: 5, hasTask: true },
    };
    const stored = await notification(ID);
    expect(stored).toMatchObject(expected);
    expect(Object.keys(stored?.params).sort()).toEqual(["challengeTitle", "dayKey", "hasTask", "points"]);
    await read(ID);
    await penalty({ status: "completed" });
    await sync();
    expect(await notification(ID)).toEqual({ ...stored, isRead: true });
    await penalty({ status: "waived" });
    await sync();
    expect(await ids()).toEqual([ID]);
    expect(await notification(ID)).toMatchObject({ type: "penalty_waived", source: "waived", isRead: false });
  });

  it("waived before the first trigger ran: only the waiver, once", async () => {
    await penalty({ type: "points", status: "waived" });
    await sync();
    await read(ID);
    const before = await notification(ID);
    expect(before).toMatchObject({ type: "penalty_waived", params: { hasTask: false } });
    await sync();
    expect(await notification(ID)).toEqual(before);
  });

  it("not for somebody who left or has no account", async () => {
    await penalty();
    await participant("ali", { status: "left" });
    await sync();
    await participant("ali");
    await db.doc("users/ali").delete();
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("proof and a finished task are not reported", () => {
    const pending = { status: "pending" };
    expect([changesPenalty(undefined, pending), changesPenalty(pending, { status: "waived" })]).toEqual([true, true]);
    expect(changesPenalty(pending, { status: "proof_submitted" })).toBe(false);
    expect(changesPenalty({ status: "proof_submitted" }, { status: "completed" })).toBe(false);
    expect(changesPenalty({ status: "waived" }, { status: "waived", updatedAt: 1 })).toBe(false);
    expect(changesPenalty(pending, undefined)).toBe(false);
  });
});

describe("comments (BR-17)", () => {
  const comment = (authorId = "bob", change: object = {}) =>
    db.doc("comments/k1").set({
      challengeId: "c1",
      checkInId: checkInId("ali"),
      authorId,
      text: "Well done",
      status: "visible",
      ...change,
    });
  const sync = () => syncComment(db, "k1");
  beforeEach(() => setCheckIn("ali"));

  it("not for a player whose account is gone but who is still listed (BR-06)", async () => {
    await comment();
    await db.doc("users/ali").delete();
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("for the player, without the text; hidden or deleted it goes", async () => {
    for (const status of ["hidden", "deleted"]) {
      await comment();
      await sync();
      expect(await ids()).toEqual(["comment_k1"]);
      expect(await notification("comment_k1")).toMatchObject({
        userId: "ali",
        type: "comment",
        actorId: "bob",
        challengeId: "c1",
        checkInId: checkInId("ali"),
        params: { challengeTitle: "Morning run" },
      });
      expect(JSON.stringify(await notification("comment_k1"))).not.toContain("Well done");
      await comment("bob", { status });
      await sync();
      expect(await ids()).toEqual([]);
    }
  });

  it("read stays read; a comment that is gone takes it along", async () => {
    await comment();
    await sync();
    await read("comment_k1");
    await sync();
    expect((await notification("comment_k1"))?.isRead).toBe(true);
    await db.doc("comments/k1").delete();
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("not on one's own, not on a check-in that is gone, not for somebody who left", async () => {
    await comment("ali");
    await sync();
    await comment();
    await participant("ali", { status: "left" });
    await sync();
    await participant("ali");
    await db.doc(checkInPathOf("ali")).delete();
    await sync();
    expect(await ids()).toEqual([]);
  });

  it("not from somebody blocked, in either direction (D7)", async () => {
    await comment();
    for (const blockedBy of ["ali", "bob"]) {
      await db.doc(friendshipPath("ali", "bob")).set({ userIds: ["ali", "bob"], status: "blocked", blockedBy });
      await sync();
    }
    expect(await ids()).toEqual([]);
  });

  it("the count and the notification do not stop each other", async () => {
    const broken = () => Promise.reject(new Error("broken"));
    await comment();
    await expect(handleCommentWrite(db, "k1", checkInId("ali"), { notify: broken })).rejects.toThrow("broken");
    expect((await get(checkInPathOf("ali")))?.commentCount).toBe(1);
    await expect(handleCommentWrite(db, "k1", checkInId("ali"), { recount: broken })).rejects.toThrow("broken");
    expect(await ids()).toEqual(["comment_k1"]);
  });
});

describe("badges", () => {
  const badge = () =>
    db.doc("userBadges/ali_champion_c1").set({
      userId: "ali",
      badgeId: "champion",
      challengeId: "c1",
      badgeSnapshot: { name: { tr: "Şampiyon", en: "Champion" }, icon: "emoji_events", tier: "gold" },
    });
  const sync = () => syncBadge(db, "ali_champion_c1");

  it("with its name in both languages, once", async () => {
    await badge();
    await sync();
    const ID = "badge_ali_champion_c1";
    expect(await notification(ID)).toMatchObject({
      userId: "ali",
      type: "badge_awarded",
      challengeId: null,
      params: { badgeName: { tr: "Şampiyon", en: "Champion" }, icon: "emoji_events" },
    });
    await read(ID);
    await sync();
    expect((await notification(ID))?.isRead).toBe(true);
  });

  it("not for a badge or an account that is gone", async () => {
    await sync();
    await badge();
    await db.doc("users/ali").delete();
    await sync();
    expect(await ids()).toEqual([]);
  });
});

describe("a deleted account (BR-09)", () => {
  const bucket = () => getStorage().bucket();
  const store = (id: string, userId: string) => db.doc(`notifications/${id}`).set({ userId, type: "comment", isRead: false });

  it("takes its notifications along, those of others stay", async () => {
    await Promise.all([store("n1", "bob"), store("n2", "bob"), store("n3", "ali")]);
    await deleteUserData(db, bucket, "bob");
    expect(await ids()).toEqual(["n3"]);
    await expect(deleteUserData(db, bucket, "bob")).resolves.toBeUndefined();
  });

  it("more than one batch holds", async () => {
    await Promise.all(["n1", "n2", "n3", "n4", "n5"].map((id) => store(id, "bob")));
    await deleteNotifications(db, "bob", 2);
    expect(await ids()).toEqual([]);
  });

  it("a decision at the same moment leaves nothing behind", async () => {
    await Promise.all([setReview("r1", "approve"), setCheckIn("bob", { status: "approved", lastReviewId: "r1" })]);
    await Promise.all([syncDecision(db, checkInId("bob")), deleteUserData(db, bucket, "bob")]);
    await syncDecision(db, checkInId("bob"));
    expect(await ids()).toEqual([]);
  });
});
