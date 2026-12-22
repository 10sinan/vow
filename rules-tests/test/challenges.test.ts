/** challenges (docs/02 §3, docs/06 §2.2 "Düello"). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { collection, deleteDoc, deleteField, doc, getDoc, getDocs, query, setDoc, updateDoc, where } from "firebase/firestore";
import { as, challengeInput, Data, daysFromNow, hoursFromNow, omit, patch, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld();

const create = (uid: string | null, data: Data, id = "new1") => setDoc(doc(as(uid), `challenges/${id}`), data);
const update = (uid: string | null, id: string, data: Data) =>
  updateDoc(doc(as(uid), `challenges/${id}`), { ...data, ...touch() });

describe("read", () => {
  it.each(["olivia", "mert", "alice", "root"])("%s reads the active challenge", async (uid) => {
    await assertSucceeds(getDoc(doc(as(uid), "challenges/c1")));
  });

  it.each([null, "zed", "lena", "bora", "bannedroot"])("%s cannot read it", async (uid) => {
    await assertFails(getDoc(doc(as(uid), "challenges/c1")));
  });

  it("K11: owner and assigned moderator read a draft without participant documents", async () => {
    await assertSucceeds(getDoc(doc(as("olivia"), "challenges/c2")));
    await assertSucceeds(getDoc(doc(as("mert"), "challenges/c2")));
    await assertFails(getDoc(doc(as("alice"), "challenges/c2")));
  });

  it("lists only what the query proves", async () => {
    const all = (uid: string) => collection(as(uid), "challenges");
    await assertSucceeds(getDocs(query(all("olivia"), where("ownerId", "==", "olivia"))));
    await assertSucceeds(getDocs(query(all("mert"), where("moderatorId", "==", "mert"))));
    await assertSucceeds(getDocs(all("root")));
    await assertFails(getDocs(query(all("zed"), where("ownerId", "==", "olivia"))));
    await assertFails(getDocs(all("olivia")));
  });
});

describe("create", () => {
  const input = (overrides: Data = {}) => ({ ...challengeInput(overrides), ...stamps() });

  it("an active user creates a draft", async () => {
    await assertSucceeds(create("olivia", input()));
    await assertSucceeds(create("zed", input({ ownerId: "zed" }), "new2"));
  });

  it("optional fields may be left out", async () => {
    await assertSucceeds(create("olivia", omit(input(), "description", "categorySnapshot")));
  });

  it("weekly frequency and points-only penalty are valid", async () => {
    await assertSucceeds(
      create("olivia", input({
        frequency: { type: "weekly", timesPerWeek: 3 },
        penaltyRule: { type: "points", points: 5, escalation: true },
      })),
    );
  });

  it.each([
    ["title of 3", { title: "abc" }],
    ["title of 60", { title: "x".repeat(60) }],
    ["description of 500", { description: "x".repeat(500) }],
    ["rules of 1000", { rules: "x".repeat(1000) }],
    ["2 participants", { maxParticipants: 2 }],
    ["20 participants", { maxParticipants: 20 }],
    ["90 days", { startDate: hoursFromNow(24), endDate: hoursFromNow(24 + 90 * 24) }],
    ["once a week", { frequency: { type: "weekly", timesPerWeek: 1 } }],
    ["7 times a week", { frequency: { type: "weekly", timesPerWeek: 7 } }],
    ["the whole day", { checkInWindow: { startMinute: 0, endMinute: 1439 } }],
    ["exactly 3 photos", { proofRequirements: { minPhotos: 3, maxPhotos: 3, noteRequired: true, cameraOnly: true } }],
    ["a social penalty", { penaltyRule: { type: "social", points: 0, socialText: "Buy coffee", escalation: false } }],
  ] as [string, Data][])("accepts %s", async (_label, change) => {
    await assertSucceeds(create("olivia", input(change)));
  });

  it("guests, banned users and non-owners cannot create", async () => {
    await assertFails(create(null, input()));
    await assertFails(create("bora", input({ ownerId: "bora" })));
    await assertFails(create("zed", input()));
  });

  it.each([
    ["non-draft status", { status: "pending" }],
    ["active status", { status: "active" }],
    ["public visibility", { visibility: "public" }],
    ["K13: pre-accepted moderator", { moderatorAccepted: true }],
    ["K13: inviteCode", { inviteCode: "123456" }],
    ["K13: participantCount", { participantCount: 9 }],
    ["K13: winnerIds", { winnerIds: ["olivia"] }],
    ["custom scoring", { scoring: { approvedPoints: 999, streakBonusCap: 10, perfectBonus: 50 } }],
    ["unknown moderator", { moderatorId: "ghost" }],
    ["unknown category", { categoryId: "ghost" }],
    ["K14: forged categorySnapshot", { categorySnapshot: { name: { tr: "X", en: "X" }, icon: "x" } }],
    ["short title", { title: "ab" }],
    ["long title", { title: "x".repeat(61) }],
    ["blank title", { title: "    " }],
    ["long description", { description: "x".repeat(501) }],
    ["empty rules", { rules: "" }],
    ["long rules", { rules: "x".repeat(1001) }],
    ["1 participant", { maxParticipants: 1 }],
    ["21 participants", { maxParticipants: 21 }],
    ["end before start", { endDate: daysFromNow(0) }],
    ["more than 90 days", { endDate: daysFromNow(92) }],
    ["unknown frequency", { frequency: { type: "hourly" } }],
    ["weekly without a count", { frequency: { type: "weekly" } }],
    ["8 times per week", { frequency: { type: "weekly", timesPerWeek: 8 } }],
    ["inverted window", { checkInWindow: { startMinute: 600, endMinute: 300 } }],
    ["window past midnight", { checkInWindow: { startMinute: 600, endMinute: 1440 } }],
    ["zero photos", { proofRequirements: { minPhotos: 0, maxPhotos: 3, noteRequired: false, cameraOnly: false } }],
    ["four photos", { proofRequirements: { minPhotos: 1, maxPhotos: 4, noteRequired: false, cameraOnly: false } }],
    ["social penalty without text", { penaltyRule: { type: "social", points: 0, escalation: false } }],
    ["both penalty without text", { penaltyRule: { type: "both", points: 5, escalation: false } }],
    ["penalty above 100", { penaltyRule: { type: "points", points: 101, escalation: false } }],
    ["zero-length challenge", { startDate: daysFromNow(5), endDate: daysFromNow(5) }],
    ["0 times per week", { frequency: { type: "weekly", timesPerWeek: 0 } }],
    ["negative window start", { checkInWindow: { startMinute: -1, endMinute: 300 } }],
    ["empty window", { checkInWindow: { startMinute: 300, endMinute: 300 } }],
    ["max below min photos", { proofRequirements: { minPhotos: 3, maxPhotos: 2, noteRequired: false, cameraOnly: false } }],
    ["non-boolean allowModeratorAsPlayer", { allowModeratorAsPlayer: "yes" }],
    ["empty timezone", { timezone: "" }],
    ["negative penalty", { penaltyRule: { type: "points", points: -5, escalation: false } }],
    ["unknown field", { extra: true }],
  ] as [string, Data][])("rejects %s", async (_label, change) => {
    await assertFails(create("olivia", input(change)));
  });

  it("rejects an inactive category", async () => {
    await patch("challengeCategories/fitness", { isActive: false });
    await assertFails(create("olivia", input()));
  });

  it("rejects missing fields, client clocks and IDs with separators", async () => {
    await assertFails(create("olivia", omit(input(), "scoring")));
    await assertFails(create("olivia", { ...input(), createdAt: new Date(0) }));
    await assertFails(create("olivia", { ...input(), updatedAt: new Date(0) }));
    await assertFails(create("olivia", input(), "a_b"));
  });
});

describe("owner update", () => {
  it.each(["c2", "c3"])("edits settings of %s before the start", async (id) => {
    await assertSucceeds(update("olivia", id, { title: "Evening run", maxParticipants: 5 }));
  });

  it("FR-CH-10: nothing changes once it is active", async () => {
    await assertFails(update("olivia", "c1", { title: "Evening run" }));
    await assertFails(update("olivia", "c1", { status: "cancelled" }));
  });

  it.each(["mert", "alice", "zed", "root", null])("%s cannot edit settings", async (uid) => {
    await assertFails(update(uid, "c3", { title: "Hacked" }));
  });

  it.each([
    ["c2", "pending"],
    ["c2", "cancelled"],
    ["c3", "cancelled"],
  ])("moves %s to %s", async (id, status) => {
    await assertSucceeds(update("olivia", id, { status }));
  });

  it.each([
    ["c2", "active"],
    ["c2", "completed"],
    ["c2", "frozen"],
    ["c3", "active"],
    ["c3", "completed"],
    ["c3", "frozen"],
    ["c3", "draft"],
  ])("cannot move %s to %s", async (id, status) => {
    await assertFails(update("olivia", id, { status }));
  });

  it("can still cancel when the category was retired", async () => {
    await patch("challengeCategories/fitness", { isActive: false });
    await assertSucceeds(update("olivia", "c3", { status: "cancelled" }));
  });

  it("cannot switch to a retired category", async () => {
    await seed("challengeCategories/old", { name: { tr: "E", en: "O" }, icon: "x", isActive: false });
    const change = { categoryId: "old", categorySnapshot: { name: { tr: "E", en: "O" }, icon: "x" } };
    await assertFails(update("olivia", "c3", change));
    await patch("challengeCategories/old", { isActive: true });
    await assertSucceeds(update("olivia", "c3", change));
  });

  it("FR-SOC-03: somebody with a block between them cannot be made moderator", async () => {
    await seed("friendships/bob_olivia", { userIds: ["bob", "olivia"], status: "blocked", blockedBy: "bob" });
    await assertFails(update("olivia", "c3", { moderatorId: "bob" }));
    await assertFails(create("olivia", { ...challengeInput({ moderatorId: "bob" }), ...stamps() }));
    await patch("friendships/bob_olivia", { status: "accepted" });
    await assertSucceeds(update("olivia", "c3", { moderatorId: "bob" }));
    await assertSucceeds(create("olivia", { ...challengeInput({ moderatorId: "bob" }), ...stamps() }));
  });

  it("K13: a new moderator resets the acceptance; the owner cannot accept", async () => {
    await assertFails(update("olivia", "c3", { moderatorAccepted: true }));
    await patch("challenges/c3", { moderatorAccepted: true });
    await assertFails(update("olivia", "c3", { moderatorId: "bob" }));
    await assertFails(update("olivia", "c3", { moderatorId: "ghost", moderatorAccepted: false }));
    await assertSucceeds(update("olivia", "c3", { moderatorId: "bob", moderatorAccepted: false }));
  });

  it.each([
    ["ownerId", { ownerId: "zed" }],
    ["visibility", { visibility: "public" }],
    ["inviteCode", { inviteCode: "000000" }],
    ["participantCount", { participantCount: 1 }],
    ["winnerIds", { winnerIds: ["olivia"] }],
    ["scoring", { scoring: { approvedPoints: 999, streakBonusCap: 10, perfectBonus: 50 } }],
    ["createdAt", { createdAt: new Date(0) }],
    ["an invalid value", { title: "x" }],
    ["fewer seats than members", { maxParticipants: 2 }],
    ["a removed required field", { rules: deleteField() }],
    ["K14: forged categorySnapshot", { categorySnapshot: { name: { tr: "X", en: "X" }, icon: "x" } }],
  ] as [string, Data][])("cannot write %s", async (_label, change) => {
    await assertFails(update("olivia", "c3", change));
  });

  it("K15: updatedAt is required", async () => {
    await assertFails(updateDoc(doc(as("olivia"), "challenges/c3"), { title: "Evening run" }));
  });
});

describe("admin update", () => {
  it.each([
    ["draft", "cancelled"],
    ["pending", "cancelled"],
    ["active", "cancelled"],
    ["active", "frozen"],
    ["frozen", "active"],
    ["frozen", "cancelled"],
  ])("moves %s to %s", async (from, to) => {
    await patch("challenges/c1", { status: from });
    await assertSucceeds(update("root", "c1", { status: to }));
  });

  it.each([
    ["draft", "frozen"],
    ["pending", "frozen"],
    ["pending", "active"],
    ["active", "completed"],
    ["completed", "active"],
    ["completed", "cancelled"],
    ["cancelled", "active"],
  ])("cannot move %s to %s", async (from, to) => {
    await patch("challenges/c1", { status: from });
    await assertFails(update("root", "c1", { status: to }));
  });

  it("K15: needs updatedAt", async () => {
    await assertFails(updateDoc(doc(as("root"), "challenges/c1"), { status: "frozen" }));
  });

  it("changes nothing but the status; banned admins and members change nothing", async () => {
    await assertFails(update("root", "c1", { status: "frozen", title: "Hacked" }));
    await assertFails(update("bannedroot", "c1", { status: "frozen" }));
    await assertFails(update("mert", "c1", { status: "frozen" }));
  });
});

it("nobody deletes a challenge", async () => {
  await assertFails(deleteDoc(doc(as("olivia"), "challenges/c2")));
  await assertFails(deleteDoc(doc(as("root"), "challenges/c2")));
});
