/** checkInReviews: append-only moderator decisions (docs/02 §5, docs/06 §3.5). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc, where } from "firebase/firestore";
import { as, checkInDoc, checkInId, Data, omit, patch, reviewDoc, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld();

const ID = checkInId("alice");
const REASON = "The photo is not readable";
const input = (overrides: Data = {}): Data => ({
  checkInId: ID,
  challengeId: "c1",
  playerId: "alice",
  reviewerId: "mert",
  decision: "approve",
  previousStatus: "pending_review",
  newStatus: "approved",
  processed: false,
  ...stamps(),
  ...overrides,
});
// The first review of a check-in carries its ID (S1).
const create = (uid: string | null, data: Data, id = String(data.checkInId)) =>
  setDoc(doc(as(uid), `checkInReviews/${id}`), data);

beforeEach(() => seed(`dailyCheckIns/${ID}`, checkInDoc("alice")));

describe("create", () => {
  it.each([
    ["approve", "approved", undefined],
    ["reject", "rejected", REASON],
    ["request_more_proof", "needs_more_proof", undefined],
    ["request_more_proof", "needs_more_proof", "Show the date"],
  ])("the moderator decides: %s", async (decision, newStatus, reason) => {
    await assertSucceeds(create("mert", input({ decision, newStatus, ...(reason ? { reason } : {}) })));
  });

  it.each([
    ["appeal_approve", "approved", undefined],
    ["appeal_reject", "rejected", REASON],
  ])("the moderator answers an appeal: %s", async (decision, newStatus, reason) => {
    await patch(`dailyCheckIns/${ID}`, { status: "appealed" });
    await assertSucceeds(
      create("mert", input({ decision, newStatus, previousStatus: "appealed", ...(reason ? { reason } : {}) })),
    );
  });

  it("a 10-character reason is enough", async () => {
    await assertSucceeds(create("mert", input({ decision: "reject", newStatus: "rejected", reason: "x".repeat(10) })));
  });

  it.each([null, "alice", "bob", "olivia", "zed", "root"])("%s cannot decide", async (uid) => {
    await assertFails(create(uid, input({ reviewerId: uid ?? "guest" })));
  });

  it("a banned moderator cannot decide", async () => {
    await patch("users/mert", { status: "banned" });
    await assertFails(create("mert", input()));
  });

  it.each([
    ["a missing reason", {}],
    ["a 9-character reason", { reason: "x".repeat(9) }],
    ["a blank reason", { reason: " ".repeat(12) }],
    ["a long reason", { reason: "x".repeat(501) }],
  ] as [string, Data][])("FR-RV-03: reject and appeal_reject refuse %s", async (_label, change) => {
    await assertFails(create("mert", input({ decision: "reject", newStatus: "rejected", ...change })));
    await patch(`dailyCheckIns/${ID}`, { status: "appealed" });
    await assertFails(
      create("mert", input({ decision: "appeal_reject", newStatus: "rejected", previousStatus: "appealed", ...change })),
    );
  });

  it.each([
    ["a forged reviewer", { reviewerId: "olivia" }],
    ["processed: true", { processed: true }],
    ["K8: another player's name", { playerId: "bob" }],
    ["an unknown decision with an empty newStatus", { decision: "zz", newStatus: "" }],
    ["auto_approve with an empty newStatus", { decision: "auto_approve", newStatus: "" }],
    ["a 501-character note", { reason: "x".repeat(501) }],
    // createdAt drives the 12 h and 24 h windows of the player.
    ["a backdated createdAt", { createdAt: new Date(0) }],
    ["a client updatedAt", { updatedAt: new Date(0) }],
    ["a wrong previousStatus", { previousStatus: "appealed", decision: "appeal_approve" }],
    ["a mismatched newStatus", { newStatus: "rejected" }],
    ["K8: an appeal decision without an appeal", { decision: "appeal_approve" }],
    ["auto_approve", { decision: "auto_approve", newStatus: "auto_approved" }],
    ["appeal", { decision: "appeal", newStatus: "appealed" }],
    ["an unknown check-in", { checkInId: "ghost" }],
    ["an unknown field", { extra: 1 }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(create("mert", input(change)));
  });

  it("requires every field", async () => {
    for (const field of ["previousStatus", "newStatus", "processed", "createdAt"]) {
      await assertFails(create("mert", omit(input(), field)));
    }
  });

  it("K8: a plain decision does not settle an appeal", async () => {
    await patch(`dailyCheckIns/${ID}`, { status: "appealed" });
    await assertFails(create("mert", input({ previousStatus: "appealed" })));
  });

  it.each(["submitted", "approved", "auto_approved", "rejected", "needs_more_proof", "missed"])(
    "a check-in that is %s cannot be decided",
    async (status) => {
      await patch(`dailyCheckIns/${ID}`, { status });
      await assertFails(create("mert", input({ previousStatus: status })));
      await assertFails(create("mert", input()));
    },
  );

  it("K8 / FR-RV-07: a player-moderator cannot review their own check-in, even under another name", async () => {
    await patch("challengeParticipants/c1_mert", { role: "player" });
    const own = checkInId("mert");
    await seed(`dailyCheckIns/${own}`, checkInDoc("mert"));
    await assertFails(create("mert", input({ checkInId: own, playerId: "mert" })));
    await assertFails(create("mert", input({ checkInId: own, playerId: "alice" })));
    // They still review everybody else.
    await assertSucceeds(create("mert", input()));
  });

  it("K8: a moderator cannot decide on another challenge's check-in", async () => {
    const other = checkInId("bob", "cx");
    await seed(`dailyCheckIns/${other}`, checkInDoc("bob", { challengeId: "cx" }));
    await assertFails(create("mert", input({ checkInId: other, playerId: "bob" })));
    await assertFails(create("mert", input({ checkInId: other, playerId: "bob", challengeId: "cx" })));
  });

  it("S1: the first decision takes the check-in's ID, so there is only one", async () => {
    await assertFails(create("mert", input(), "r1"));
    await assertSucceeds(create("mert", input()));
    await assertFails(create("mert", input({ decision: "reject", newStatus: "rejected", reason: REASON })));
    await assertFails(create("mert", input({ decision: "reject", newStatus: "rejected", reason: REASON }), "r2"));
  });

  it("S1: later decisions use their own IDs", async () => {
    await assertSucceeds(create("mert", input()));
    await patch(`dailyCheckIns/${ID}`, { status: "appealed", lastReviewId: ID });
    await assertSucceeds(
      create("mert", input({ decision: "appeal_approve", previousStatus: "appealed" }), "r2"),
    );
  });

  it("not while the challenge is frozen", async () => {
    await patch("challenges/c1", { status: "frozen" });
    await assertFails(create("mert", input()));
  });
});

describe("read", () => {
  beforeEach(() => seed("checkInReviews/r1", reviewDoc()));
  const list = (uid: string | null) =>
    query(collection(as(uid), "checkInReviews"), where("challengeId", "==", "c1"), where("checkInId", "==", ID));

  it.each(["alice", "bob", "mert", "root"])("%s reads the decision log", async (uid) => {
    await assertSucceeds(getDoc(doc(as(uid), "checkInReviews/r1")));
    await assertSucceeds(getDocs(list(uid)));
  });

  it.each([null, "zed", "lena", "bora"])("%s cannot", async (uid) => {
    await assertFails(getDoc(doc(as(uid), "checkInReviews/r1")));
    await assertFails(getDocs(list(uid)));
  });
});

it.each(["mert", "alice", "root"])("FR-RV-08: %s cannot rewrite or delete a decision", async (uid) => {
  await seed("checkInReviews/r1", reviewDoc());
  await assertFails(updateDoc(doc(as(uid), "checkInReviews/r1"), { reason: "changed my mind", ...touch() }));
  await assertFails(deleteDoc(doc(as(uid), "checkInReviews/r1")));
});
