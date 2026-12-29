/** notifications, reports (docs/02 §2, §9, §10). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { collection, deleteDoc, doc, getDoc, getDocs, orderBy, query, setDoc, updateDoc, where } from "firebase/firestore";
import { as, Data, patch, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld();

describe("notifications", () => {
  const PATH = "notifications/n1";
  const notification = {
    userId: "alice",
    type: "comment",
    actorId: "bob",
    challengeId: "c1",
    checkInId: "c1_alice_20270112",
    params: { challengeTitle: "Morning run" },
    source: null,
    isRead: false,
    expiresAt: new Date(Date.now() + 90 * 86_400_000),
    createdAt: new Date(),
  };
  const update = (uid: string | null, data: Data) => updateDoc(doc(as(uid), PATH), { ...data, ...touch() });

  beforeEach(() => seed(PATH, notification));

  it("only the recipient reads them", async () => {
    const list = (uid: string, owner = uid) =>
      query(collection(as(uid), "notifications"), where("userId", "==", owner), orderBy("createdAt", "desc"));
    await assertSucceeds(getDoc(doc(as("alice"), PATH)));
    expect((await assertSucceeds(getDocs(list("alice")))).size).toBe(1);
    for (const uid of [null, "bob", "root"]) await assertFails(getDoc(doc(as(uid), PATH)));
    await assertFails(getDocs(list("bob", "alice")));
    await patch("users/alice", { status: "banned" });
    await assertFails(getDoc(doc(as("alice"), PATH)));
  });

  it("the recipient marks them read and nothing else", async () => {
    await assertSucceeds(update("alice", { isRead: true }));
    await assertFails(update("alice", { isRead: "yes" }));
    await assertFails(update("alice", { isRead: true, title: "x" }));
    await assertFails(update("alice", { sentPush: true }));
    await assertFails(update("bob", { isRead: true }));
    await assertFails(updateDoc(doc(as("alice"), PATH), { isRead: true })); // K15
  });

  // The app must not take this for an error: a notification can go at any time.
  it("one that is gone is refused, not reported as missing", async () => {
    await assertFails(getDoc(doc(as("alice"), "notifications/gone")));
  });

  it("nobody creates them; the recipient deletes them", async () => {
    for (const uid of ["alice", "root"]) {
      await assertFails(setDoc(doc(as(uid), "notifications/n2"), { ...notification, ...stamps() }));
    }
    await assertFails(deleteDoc(doc(as("bob"), PATH)));
    await assertSucceeds(deleteDoc(doc(as("alice"), PATH)));
  });
});

describe("reports", () => {
  const PATH = "reports/r1";
  const report = (overrides: Data = {}): Data => ({
    reporterId: "alice",
    targetType: "comment",
    targetId: "k1",
    challengeId: "c1",
    reason: "Insulting",
    status: "open",
    ...overrides,
  });
  const create = (uid: string | null, data: Data) => setDoc(doc(as(uid), PATH), { ...data, ...stamps() });
  const update = (uid: string | null, data: Data) => updateDoc(doc(as(uid), PATH), { ...data, ...touch() });
  const resolution = { status: "resolved", resolvedBy: "root", action: "Comment hidden" };

  it.each(["user", "checkin", "comment"])("active users report a %s", async (targetType) => {
    await assertSucceeds(create("alice", report({ targetType })));
  });

  it("K15: needs server timestamps", async () => {
    await assertFails(setDoc(doc(as("alice"), PATH), { ...report(), ...stamps(), createdAt: new Date(0) }));
    await seed(PATH, report());
    await assertFails(updateDoc(doc(as("root"), PATH), resolution));
  });

  it("guests, banned users and impostors cannot", async () => {
    await assertFails(create(null, report()));
    await assertFails(create("bora", report({ reporterId: "bora" })));
    await assertFails(create("bob", report()));
  });

  it.each([
    ["an unknown target type", { targetType: "badge" }],
    ["an empty reason", { reason: "" }],
    ["a long reason", { reason: "x".repeat(501) }],
    ["a resolved report", { status: "resolved" }],
    ["an unknown field", { action: "ban" }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(create("alice", report(change)));
  });

  it("only admins read the queue", async () => {
    await seed(PATH, report());
    await assertSucceeds(getDoc(doc(as("root"), PATH)));
    await assertSucceeds(getDocs(query(collection(as("root"), "reports"), where("status", "==", "open"))));
    for (const uid of [null, "alice", "mert", "bannedroot"]) await assertFails(getDoc(doc(as(uid), PATH)));
  });

  it("only admins resolve, once, and only the resolution fields", async () => {
    await seed(PATH, report());
    for (const uid of ["alice", "mert", "bannedroot"]) {
      await assertFails(update(uid, { ...resolution, resolvedBy: uid }));
    }
    await assertFails(update("root", { ...resolution, resolvedBy: "alice" }));
    await assertFails(update("root", { ...resolution, reason: "rewritten" }));
    await assertFails(update("root", { ...resolution, status: "open" }));
    await assertSucceeds(update("root", resolution));
    await assertFails(update("root", { ...resolution, status: "dismissed" }));
  });

  it("nobody deletes a report", async () => {
    await seed(PATH, report());
    await assertFails(deleteDoc(doc(as("alice"), PATH)));
    await assertFails(deleteDoc(doc(as("root"), PATH)));
  });
});
