/** penalties, streaks, userBadges (docs/02 §6, docs/06 §3.3). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
} from "firebase/firestore";
import { as, Data, mediaDoc, omit, patch, penaltyDoc, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld();

// The writes clients could make before Functions took them over, unchanged.
const update = (uid: string | null, data: Data, id = "p1") =>
  updateDoc(doc(as(uid), `penalties/${id}`), { ...data, ...touch() });
const proof = (id: string, overrides: Data = {}): Data => ({
  ...omit(mediaDoc("alice", id), "checkInId"),
  penaltyId: "p1",
  purpose: "penalty_proof",
  storagePath: `penalties/c1/alice/p1/${id}.jpg`,
  ...overrides,
});
const resolve = (uid: string, status: string, more: Data = {}): Data => ({
  status,
  resolvedBy: uid,
  resolvedAt: serverTimestamp(),
  ...more,
});
const waiveReason = "They were ill that day";

beforeEach(() => seed("penalties/p1", penaltyDoc("alice")));

describe("penalties", () => {
  it("members and admins read them", async () => {
    const list = (uid: string | null) => query(collection(as(uid), "penalties"), where("challengeId", "==", "c1"));
    for (const uid of ["alice", "bob", "mert", "root"]) {
      await assertSucceeds(getDoc(doc(as(uid), "penalties/p1")));
      await assertSucceeds(getDocs(list(uid)));
    }
    for (const uid of [null, "zed", "lena", "bora"]) {
      await assertFails(getDoc(doc(as(uid), "penalties/p1")));
      await assertFails(getDocs(list(uid)));
    }
  });

  it.each(["alice", "mert", "root"])("only Functions create or delete them, not %s", async (uid) => {
    await assertFails(setDoc(doc(as(uid), "penalties/p2"), { ...penaltyDoc("bob"), ...stamps() }));
    await assertFails(deleteDoc(doc(as(uid), "penalties/p1")));
  });

  it.each(["alice", "mert", "root"])("%s cannot submit proof, complete or waive (submitPenaltyProof, resolvePenalty)", async (uid) => {
    await seed("proofMedia/a", proof("a"));
    await assertFails(update(uid, { status: "proof_submitted", proofMediaIds: ["a"] }));
    for (const status of ["pending", "proof_submitted"]) {
      await patch("penalties/p1", { status });
      await assertFails(update(uid, resolve(uid, "completed")));
      await assertFails(update(uid, resolve(uid, "waived", { waiveReason })));
    }
  });
});

describe("penalty proof photos", () => {
  it.each(["alice", "mert", "root"])("only Functions register or remove them, not %s", async (uid) => {
    await assertFails(setDoc(doc(as(uid), "proofMedia/n1"), { ...proof("n1"), ownerId: uid, ...stamps() }));
    await assertFails(setDoc(doc(as("alice"), "proofMedia/n1"), { ...proof("n1"), ...stamps() }));
    await seed("proofMedia/n1", proof("n1"));
    await assertFails(updateDoc(doc(as(uid), "proofMedia/n1"), { source: "gallery", ...touch() }));
    await assertFails(deleteDoc(doc(as(uid), "proofMedia/n1")));
  });

  it("members and admins read them", async () => {
    await seed("proofMedia/n1", proof("n1"));
    for (const uid of ["alice", "bob", "mert", "root"]) await assertSucceeds(getDoc(doc(as(uid), "proofMedia/n1")));
    for (const uid of [null, "zed", "lena", "bora"]) await assertFails(getDoc(doc(as(uid), "proofMedia/n1")));
  });
});

describe.each([
  ["streaks", "global_alice", { userId: "alice", scope: "global", current: 3, longest: 5 }],
  ["userBadges", "alice_streak-7", { userId: "alice", badgeId: "streak-7" }],
])("%s", (name, id, data) => {
  it("active users read, nobody writes", async () => {
    await seed(`${name}/${id}`, data);
    await assertSucceeds(getDoc(doc(as("zed"), `${name}/${id}`)));
    const mine = query(collection(as("zed"), name), where("userId", "==", "alice"));
    await assertSucceeds(getDocs(name === "streaks" ? query(mine, where("scope", "==", "global")) : mine));
    await assertFails(getDoc(doc(as(null), `${name}/${id}`)));
    await assertFails(getDoc(doc(as("bora"), `${name}/${id}`)));
    for (const uid of ["alice", "mert", "root"]) {
      await assertFails(setDoc(doc(as(uid), `${name}/new`), { ...data, ...stamps() }));
      await assertFails(updateDoc(doc(as(uid), `${name}/${id}`), { userId: "zed", ...touch() }));
      await assertFails(deleteDoc(doc(as(uid), `${name}/${id}`)));
    }
  });
});

describe("streaks other than the global one", () => {
  const PATH = "streaks/challenge_alice_c1";
  beforeEach(async () => {
    await seed(PATH, { userId: "alice", scope: "challenge", challengeId: "c1", current: 3, longest: 5 });
    await seed("streaks/global_alice", { userId: "alice", scope: "global", current: 3, longest: 5 });
  });

  // None are written any more (leaderboard-penalties D11).
  it.each(["alice", "bob", "mert", "root"])("are closed to %s", async (uid) => {
    await assertFails(getDoc(doc(as(uid), PATH)));
    await assertFails(getDocs(query(collection(as(uid), "streaks"), where("challengeId", "==", "c1"))));
  });

  it("a profile lists global streaks; an unfiltered query is refused", async () => {
    for (const uid of ["alice", "zed"]) {
      const all = collection(as(uid), "streaks");
      await assertSucceeds(getDocs(query(all, where("userId", "==", "alice"), where("scope", "==", "global"))));
      await assertFails(getDocs(query(all, where("userId", "==", "alice"))));
      await assertFails(getDocs(all));
    }
  });
});
