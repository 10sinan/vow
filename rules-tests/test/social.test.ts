/** comments, friendships (docs/02 §2, §7). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
} from "firebase/firestore";
import { as, checkInDoc, checkInId, Data, omit, patch, seed, snapshotOf, stamps, touch, useWorld } from "./helpers/world";

useWorld();

describe("comments", () => {
  const ID = checkInId("alice");
  const comment = (uid: string, overrides: Data = {}): Data => ({
    challengeId: "c1",
    checkInId: ID,
    authorId: uid,
    text: "Well done!",
    status: "visible",
    authorSnapshot: snapshotOf(uid),
    ...overrides,
  });
  const create = (uid: string | null, data: Data) => setDoc(doc(as(uid), "comments/n1"), { ...data, ...stamps() });
  const update = (uid: string | null, data: Data) => updateDoc(doc(as(uid), "comments/k1"), { ...data, ...touch() });

  beforeEach(async () => {
    await seed(`dailyCheckIns/${ID}`, checkInDoc("alice"));
    await seed("comments/k1", { ...comment("bob"), createdAt: new Date() });
  });

  const ofCheckIn = (uid: string | null) =>
    query(collection(as(uid), "comments"), where("challengeId", "==", "c1"), where("checkInId", "==", ID));
  /** What the app asks for. */
  const visible = (uid: string | null) =>
    query(ofCheckIn(uid), where("status", "==", "visible"), orderBy("createdAt", "desc"));

  it("members and admins read the visible ones, also as a list", async () => {
    for (const uid of ["alice", "mert", "root"]) {
      await assertSucceeds(getDoc(doc(as(uid), "comments/k1")));
      expect((await assertSucceeds(getDocs(visible(uid)))).size).toBe(1);
    }
    for (const uid of [null, "zed", "lena", "bora"]) {
      await assertFails(getDoc(doc(as(uid), "comments/k1")));
      await assertFails(getDocs(visible(uid)));
    }
  });

  it.each(["deleted", "hidden"])("BR-05: only admins read a %s one, not even its author", async (status) => {
    await patch("comments/k1", { status, hiddenBy: "mert" });
    for (const uid of ["alice", "bob", "mert"]) {
      await assertFails(getDoc(doc(as(uid), "comments/k1")));
      expect((await assertSucceeds(getDocs(visible(uid)))).size).toBe(0);
    }
    await assertSucceeds(getDoc(doc(as("root"), "comments/k1")));
  });

  it("BR-05: a query that could return others is refused, except for admins", async () => {
    await assertFails(getDocs(ofCheckIn("alice")));
    await assertFails(getDocs(ofCheckIn("mert")));
    expect((await assertSucceeds(getDocs(ofCheckIn("root")))).size).toBe(1);
  });

  it("BR-02: written while the challenge is active or completed", async () => {
    await patch("challenges/c1", { status: "completed" });
    await assertSucceeds(create("alice", comment("alice")));
  });

  it.each(["frozen", "cancelled", "pending"])("BR-02: a %s challenge takes no new ones", async (status) => {
    await patch("challenges/c1", { status });
    await assertFails(create("alice", comment("alice")));
    await assertFails(create("root", comment("root")));
    // What is there can still be read and taken away.
    await assertSucceeds(getDoc(doc(as("alice"), "comments/k1")));
    await assertSucceeds(update("bob", { status: "deleted" }));
  });

  it("BR-02: also under a missed day and by its player", async () => {
    await patch(`dailyCheckIns/${ID}`, { status: "missed" });
    await assertSucceeds(create("alice", comment("alice")));
  });

  it.each(["alice", "mert", "root"])("%s comments (K16)", async (uid) => {
    await assertSucceeds(create(uid, comment(uid)));
  });

  it.each([null, "zed", "lena", "bora"])("%s cannot comment", async (uid) => {
    await assertFails(create(uid, comment(uid ?? "guest")));
  });

  it.each([
    ["empty text", { text: "" }],
    ["blank text", { text: "   " }],
    ["301 characters", { text: "x".repeat(301) }],
    ["a forged author", { authorId: "bob", authorSnapshot: snapshotOf("bob") }],
    ["K14: a forged snapshot", { authorSnapshot: snapshotOf("bob") }],
    ["K14: a forged photo only", { authorSnapshot: { ...snapshotOf("alice"), photoUrl: "https://evil" } }],
    ["hidden from the start", { status: "hidden" }],
    ["an unknown check-in", { checkInId: "ghost" }],
    ["an unknown field", { extra: 1 }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(create("alice", comment("alice", change)));
  });

  it("the check-in must belong to the same challenge", async () => {
    await patch(`dailyCheckIns/${ID}`, { challengeId: "cx" });
    await assertFails(create("alice", comment("alice")));
  });

  it("300 characters are fine", async () => {
    await assertSucceeds(create("alice", comment("alice", { text: "x".repeat(300) })));
  });

  it("the author removes it but cannot edit the text", async () => {
    await assertFails(update("bob", { text: "edited" }));
    await assertFails(update("bob", { status: "deleted", text: "edited" }));
    await assertFails(update("alice", { status: "deleted" }));
    await assertSucceeds(update("bob", { status: "deleted" }));
    await assertFails(update("bob", { status: "visible" }));
  });

  it("the moderator hides it", async () => {
    const uid = "mert";
    await assertFails(update(uid, { status: "hidden" }));
    await assertFails(update(uid, { status: "hidden", hiddenBy: "alice" }));
    await assertFails(update(uid, { status: "hidden", hiddenBy: uid, text: "censored" }));
    await assertSucceeds(update(uid, { status: "hidden", hiddenBy: uid }));
  });

  // An admin goes through `moderate`, which keeps the record (modules/admin §7).
  it("players, other moderators and admins cannot hide it", async () => {
    for (const uid of ["alice", "olivia", "zed", "bora", "root"]) {
      await assertFails(update(uid, { status: "hidden", hiddenBy: uid }));
    }
  });

  it("BR-17: a moderator who has not accepted yet cannot hide it", async () => {
    await patch("challenges/c1", { moderatorAccepted: false });
    await assertFails(update("mert", { status: "hidden", hiddenBy: "mert" }));
  });

  it("K15: needs server timestamps", async () => {
    await assertFails(setDoc(doc(as("alice"), "comments/n1"), { ...comment("alice"), ...stamps(), createdAt: new Date(0) }));
    await assertFails(updateDoc(doc(as("bob"), "comments/k1"), { status: "deleted" }));
  });

  it("the author cannot touch a comment the moderator has hidden", async () => {
    await patch("comments/k1", { status: "hidden", hiddenBy: "mert" });
    await assertFails(update("bob", { status: "deleted" }));
  });

  it("nobody deletes the document", async () => {
    for (const uid of ["bob", "mert", "root"]) await assertFails(deleteDoc(doc(as(uid), "comments/k1")));
  });
});

describe("friendships", () => {
  const PATH = "friendships/alice_bob";
  // alice asked bob.
  const friendship = (overrides: Data = {}): Data => ({
    userIds: ["alice", "bob"],
    requesterId: "alice",
    addresseeId: "bob",
    status: "pending",
    ...overrides,
  });
  const create = (uid: string | null, data: Data, path = PATH) =>
    setDoc(doc(as(uid), path), { ...data, ...stamps() });
  const update = (uid: string | null, data: Data) => updateDoc(doc(as(uid), PATH), { ...data, ...touch() });
  const remove = (uid: string | null) => deleteDoc(doc(as(uid), PATH));
  const answer = (status: string): Data => ({ status, respondedAt: serverTimestamp() });

  it("either side sends the request under the same sorted ID", async () => {
    await assertSucceeds(create("alice", friendship()));
    await assertSucceeds(remove("alice"));
    await assertSucceeds(create("bob", friendship({ requesterId: "bob", addresseeId: "alice" })));
  });

  it.each([
    ["a forged requester", { requesterId: "bob", addresseeId: "alice" }],
    ["a pre-accepted request", { status: "accepted" }],
    ["unsorted userIds", { userIds: ["bob", "alice"] }],
    ["a stranger in userIds", { userIds: ["alice", "zed"] }],
    ["an unknown field", { blockedBy: "alice" }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(create("alice", friendship(change)));
  });

  it("rejects guests, banned users, unsorted IDs, unknown users and oneself", async () => {
    await assertFails(create(null, friendship()));
    await assertFails(create("alice", friendship(), "friendships/bob_alice"));
    await assertFails(
      create("alice", friendship({ userIds: ["alice", "ghost"], addresseeId: "ghost" }), "friendships/alice_ghost"),
    );
    await assertFails(
      create("alice", friendship({ userIds: ["alice", "alice"], addresseeId: "alice" }), "friendships/alice_alice"),
    );
    await patch("users/alice", { status: "banned" });
    await assertFails(create("alice", friendship()));
  });

  it("only the two of them read it", async () => {
    await seed(PATH, friendship());
    const mine = (uid: string, member = uid) =>
      query(collection(as(uid), "friendships"), where("userIds", "array-contains", member));
    for (const uid of ["alice", "bob"]) {
      await assertSucceeds(getDoc(doc(as(uid), PATH)));
      expect((await assertSucceeds(getDocs(mine(uid)))).size).toBe(1);
    }
    for (const uid of [null, "zed", "root"]) await assertFails(getDoc(doc(as(uid), PATH)));
    await assertFails(getDocs(mine("zed", "alice")));
  });

  it("the two of them may ask for a missing friendship", async () => {
    await assertSucceeds(getDoc(doc(as("alice"), PATH)));
    await assertSucceeds(getDoc(doc(as("bob"), PATH)));
    await assertFails(getDoc(doc(as("zed"), PATH)));
  });

  it.each(["accepted", "declined"])("the addressee answers: %s", async (status) => {
    await seed(PATH, friendship());
    await assertFails(update("alice", answer(status)));
    await assertFails(update("zed", answer(status)));
    await assertFails(update("bob", { status }));
    await assertFails(update("bob", { ...answer(status), requesterId: "bob" }));
    await assertSucceeds(update("bob", answer(status)));
  });

  it("K15: needs server timestamps", async () => {
    await assertFails(setDoc(doc(as("alice"), PATH), { ...friendship(), ...stamps(), createdAt: new Date(0) }));
    await seed(PATH, friendship());
    await assertFails(update("bob", { status: "accepted", respondedAt: new Date(0) }));
    await assertFails(updateDoc(doc(as("bob"), PATH), answer("accepted")));
  });

  it("a declined request stays declined", async () => {
    await seed(PATH, friendship({ status: "declined" }));
    await assertFails(update("bob", answer("accepted")));
    await assertFails(update("alice", { status: "pending" }));
  });

  it.each(["pending", "accepted"])("both sides delete it while %s", async (status) => {
    for (const uid of ["alice", "bob"]) {
      await seed(PATH, friendship({ status }));
      await assertFails(remove("zed"));
      await assertSucceeds(remove(uid));
    }
  });

  it("K7: a declined requester cannot clear the way for a new request", async () => {
    await seed(PATH, friendship({ status: "declined" }));
    await assertFails(remove("alice"));
    await assertFails(create("alice", friendship()));
    // Neither directly nor by blocking first and deleting the block.
    await assertFails(update("alice", { status: "blocked", blockedBy: "alice" }));
    await assertSucceeds(remove("bob"));
  });

  it("both sides can block", async () => {
    for (const uid of ["alice", "bob"]) {
      await seed(PATH, friendship({ status: "accepted" }));
      await assertFails(update(uid, { status: "blocked", blockedBy: uid === "alice" ? "bob" : "alice" }));
      await assertFails(update("zed", { status: "blocked", blockedBy: "zed" }));
      await assertSucceeds(update(uid, { status: "blocked", blockedBy: uid }));
    }
    await seed(PATH, friendship({ status: "declined" }));
    await assertSucceeds(update("bob", { status: "blocked", blockedBy: "bob" }));
  });

  describe("D1: blocking someone without a prior relationship", () => {
    const block = (overrides: Data = {}) => friendship({ status: "blocked", blockedBy: "alice", ...overrides });

    it("either side can do it, and only the blocker lifts it", async () => {
      await assertSucceeds(create("alice", block()));
      await assertFails(create("bob", friendship({ requesterId: "bob", addresseeId: "alice" })));
      await assertFails(remove("bob"));
      await assertSucceeds(remove("alice"));
      await assertSucceeds(create("bob", block({ requesterId: "bob", addresseeId: "alice", blockedBy: "bob" })));
    });

    it.each([
      ["in the other person's name", { blockedBy: "bob" }],
      ["with a forged requester", { requesterId: "bob", addresseeId: "alice" }],
      ["for two strangers", { requesterId: "zed", blockedBy: "zed" }],
      ["with unsorted userIds", { userIds: ["bob", "alice"] }],
      ["with an unknown field", { respondedAt: null }],
      ["as accepted", { status: "accepted" }],
      ["as declined", { status: "declined" }],
      ["without blockedBy", { blockedBy: undefined }],
    ] as [string, Data][])("rejects it %s", async (_label, change) => {
      const data = block(change);
      await assertFails(create("alice", change.blockedBy === undefined && "blockedBy" in change ? omit(data, "blockedBy") : data));
    });

    it("rejects guests, banned users, unknown users, client timestamps and other IDs", async () => {
      await assertFails(create(null, block()));
      await assertFails(create("zed", block()));
      await assertFails(create("alice", block(), "friendships/bob_alice"));
      await assertFails(
        create("alice", block({ userIds: ["alice", "ghost"], addresseeId: "ghost" }), "friendships/alice_ghost"),
      );
      await assertFails(setDoc(doc(as("alice"), PATH), { ...block(), ...stamps(), createdAt: new Date(0) }));
      await patch("users/alice", { status: "banned" });
      await assertFails(create("alice", block()));
    });

    it("cannot overwrite a declined request (K7) or the other side's block (K9)", async () => {
      await seed(PATH, friendship({ status: "declined" }));
      await assertFails(create("alice", block()));
      await seed(PATH, friendship({ status: "blocked", blockedBy: "bob" }));
      await assertFails(create("alice", block()));
    });
  });

  it("K9: only the blocker lifts the block, by deleting it", async () => {
    await seed(PATH, friendship({ status: "blocked", blockedBy: "bob" }));
    await assertFails(remove("alice"));
    await assertFails(create("alice", friendship()));
    await assertFails(update("alice", { status: "blocked", blockedBy: "alice" }));
    await assertFails(update("alice", { status: "accepted" }));
    await assertFails(update("bob", answer("accepted")));
    await assertSucceeds(remove("bob"));
  });
});
