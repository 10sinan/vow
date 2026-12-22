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
  writeBatch,
} from "firebase/firestore";
import { as, Data, mediaDoc, omit, patch, penaltyDoc, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld();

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

  it("only Functions create or delete them", async () => {
    for (const uid of ["alice", "mert", "root"]) {
      await assertFails(setDoc(doc(as(uid), "penalties/p2"), { ...penaltyDoc("bob"), ...stamps() }));
      await assertFails(deleteDoc(doc(as(uid), "penalties/p1")));
    }
  });

  describe("player proof", () => {
    const submit = { status: "proof_submitted", proofMediaIds: ["a", "b", "c"] };
    beforeEach(async () => {
      for (const id of ["a", "b", "c", "d"]) await seed(`proofMedia/${id}`, proof(id));
    });

    it("submits 1 to 3 photos", async () => {
      await assertSucceeds(update("alice", submit));
      await seed("penalties/p1", penaltyDoc("alice", { type: "social" }));
      await assertSucceeds(update("alice", { ...submit, proofMediaIds: ["a"] }));
    });

    it("only for one's own pending social penalty", async () => {
      for (const uid of [null, "bob", "mert", "root"]) await assertFails(update(uid, submit));
      await patch("penalties/p1", { type: "points" });
      await assertFails(update("alice", submit));
      for (const status of ["completed", "waived", "proof_submitted"]) {
        await patch("penalties/p1", { type: "both", status });
        await assertFails(update("alice", submit));
      }
    });

    it.each([
      ["no photos", { proofMediaIds: [] }],
      ["four photos", { proofMediaIds: ["a", "b", "c", "d"] }],
      ["duplicates", { proofMediaIds: ["a", "a"] }],
      ["an unknown photo at position 1", { proofMediaIds: ["ghost", "a", "b"] }],
      ["an unknown photo at position 2", { proofMediaIds: ["a", "ghost", "b"] }],
      ["an unknown photo at position 3", { proofMediaIds: ["a", "b", "ghost"] }],
      ["K15: a client clock", { updatedAt: new Date(0) }],
      ["self-completion", { status: "completed" }],
      ["fewer points", { points: 0 }],
    ] as [string, Data][])("rejects %s", async (_label, change) => {
      await assertFails(updateDoc(doc(as("alice"), "penalties/p1"), { ...submit, ...touch(), ...change }));
    });

    it("one photo does not count twice as a string and a number", async () => {
      await seed("proofMedia/7", proof("7"));
      await assertFails(update("alice", { ...submit, proofMediaIds: ["7", 7] }));
    });

    it("not after leaving the challenge", async () => {
      await patch("challengeParticipants/c1_alice", { status: "left" });
      await assertFails(update("alice", submit));
    });

    it("cannot be submitted and deleted in one batch", async () => {
      const db = as("alice");
      await assertFails(
        writeBatch(db)
          .update(doc(db, "penalties/p1"), { ...submit, proofMediaIds: ["a"], ...touch() })
          .delete(doc(db, "proofMedia/a"))
          .commit(),
      );
    });

    it("rejects photos of another penalty or player", async () => {
      await patch("proofMedia/b", { penaltyId: "p9" });
      await assertFails(update("alice", submit));
      await patch("proofMedia/b", { penaltyId: "p1", ownerId: "bob" });
      await assertFails(update("alice", submit));
    });
  });

  describe("resolution", () => {
    it.each([
      ["mert", "completed", {}],
      ["mert", "waived", { waiveReason }],
      ["root", "completed", {}], // K16
      ["root", "waived", { waiveReason }],
    ] as [string, string, Data][])("%s marks it %s", async (uid, status, more) => {
      await assertSucceeds(update(uid, resolve(uid, status, more)));
      await seed("penalties/p1", penaltyDoc("alice", { status: "proof_submitted" }));
      await assertSucceeds(update(uid, resolve(uid, status, more)));
    });

    it.each(["alice", "bob", "olivia", "zed", "bannedroot"])("%s cannot resolve it", async (uid) => {
      await assertFails(update(uid, resolve(uid, "completed")));
      await assertFails(update(uid, resolve(uid, "waived", { waiveReason })));
    });

    it("K6: nobody settles their own penalty", async () => {
      await patch("challengeParticipants/c1_mert", { role: "player" });
      await seed("penalties/p2", penaltyDoc("mert"));
      await assertFails(update("mert", resolve("mert", "completed"), "p2"));
      await assertFails(update("mert", resolve("mert", "waived", { waiveReason }), "p2"));
      await seed("penalties/p3", penaltyDoc("root"));
      await assertFails(update("root", resolve("root", "waived", { waiveReason }), "p3"));
    });

    it.each([
      ["a missing waive reason", resolve("mert", "waived")],
      ["a short waive reason", resolve("mert", "waived", { waiveReason: "x".repeat(9) })],
      ["a long waive reason", resolve("mert", "waived", { waiveReason: "x".repeat(501) })],
      ["a reason on completion", resolve("mert", "completed", { waiveReason })],
      ["a forged resolver", resolve("olivia", "completed")],
      ["a client clock", { ...resolve("mert", "completed"), resolvedAt: new Date(0) }],
      ["other fields", resolve("mert", "completed", { points: 0 })],
      ["reopening", resolve("mert", "pending")],
    ] as [string, Data][])("rejects %s", async (_label, data) => {
      await assertFails(update("mert", data));
    });

    it("is final", async () => {
      await patch("penalties/p1", { status: "completed" });
      await assertFails(update("mert", resolve("mert", "waived", { waiveReason })));
    });
  });
});

describe("penalty proof photos", () => {
  const create = (uid: string, data: Data) => setDoc(doc(as(uid), "proofMedia/n1"), { ...data, ...stamps() });

  it("the penalised player registers and deletes them while it is pending", async () => {
    await assertSucceeds(create("alice", proof("n1")));
    await assertSucceeds(deleteDoc(doc(as("alice"), "proofMedia/n1")));
    await seed("proofMedia/n1", proof("n1"));
    await patch("penalties/p1", { status: "proof_submitted" });
    await assertFails(deleteDoc(doc(as("alice"), "proofMedia/n1")));
  });

  it("rejects other players, settled penalties and points-only penalties", async () => {
    await assertFails(create("bob", proof("n1", { ownerId: "bob", storagePath: "penalties/c1/bob/p1/n1.jpg" })));
    await assertFails(create("alice", proof("n1", { storagePath: "penalties/c1/alice/p2/n1.jpg" })));
    await assertFails(create("alice", proof("n1", { checkInId: "x" })));
    // alice plays in both challenges; the penalty belongs to c1.
    await patch("challengeParticipants/cx_alice", { role: "player" });
    await assertFails(create("alice", proof("n1", { challengeId: "cx", storagePath: "penalties/cx/alice/p1/n1.jpg" })));
    await patch("penalties/p1", { status: "completed" });
    await assertFails(create("alice", proof("n1")));
    await patch("penalties/p1", { status: "pending", type: "points" });
    await assertFails(create("alice", proof("n1")));
  });
});

describe.each([
  ["streaks", "global_alice", { userId: "alice", scope: "global", current: 3, longest: 5 }],
  ["userBadges", "alice_streak-7", { userId: "alice", badgeId: "streak-7" }],
])("%s", (name, id, data) => {
  it("active users read, nobody writes", async () => {
    await seed(`${name}/${id}`, data);
    await assertSucceeds(getDoc(doc(as("zed"), `${name}/${id}`)));
    await assertSucceeds(getDocs(query(collection(as("zed"), name), where("userId", "==", "alice"))));
    await assertFails(getDoc(doc(as(null), `${name}/${id}`)));
    await assertFails(getDoc(doc(as("bora"), `${name}/${id}`)));
    for (const uid of ["alice", "mert", "root"]) {
      await assertFails(setDoc(doc(as(uid), `${name}/new`), { ...data, ...stamps() }));
      await assertFails(updateDoc(doc(as(uid), `${name}/${id}`), { userId: "zed", ...touch() }));
      await assertFails(deleteDoc(doc(as(uid), `${name}/${id}`)));
    }
  });
});
