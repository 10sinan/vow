/** challenges (docs/02 §3, docs/06 §2.2 "Düello"). */
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { collection, deleteDoc, deleteField, doc, getDoc, getDocs, limit, orderBy, query, setDoc, updateDoc, where } from "firebase/firestore";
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

describe("read through memberIds (prompt 05 D2)", () => {
  const mine = (uid: string | null, member: string, statuses = ["pending", "active", "frozen"]) =>
    query(
      collection(as(uid), "challenges"),
      where("memberIds", "array-contains", member),
      where("status", "in", statuses),
      orderBy("startDate"),
    );

  // zed has no participant document, so only memberIds lets them in.
  beforeEach(() => patch("challenges/c3", { memberIds: ["olivia", "zed"] }));

  it("a member reads the challenge and lists it", async () => {
    await assertSucceeds(getDoc(doc(as("zed"), "challenges/c3")));
    const page = await assertSucceeds(getDocs(mine("zed", "zed")));
    expect(page.docs.map((d) => d.id)).toEqual(["c3"]);
  });

  it("lists the finished ones by end date", async () => {
    await patch("challenges/c3", { status: "cancelled" });
    const finished = query(
      collection(as("zed"), "challenges"),
      where("memberIds", "array-contains", "zed"),
      where("status", "in", ["completed", "cancelled"]),
      orderBy("endDate", "desc"),
      limit(20),
    );
    expect((await assertSucceeds(getDocs(finished))).size).toBe(1);
  });

  it("nobody lists through somebody else's membership", async () => {
    await assertFails(getDocs(mine("bob", "zed")));
    await assertFails(getDocs(mine(null, "zed")));
    await assertFails(getDoc(doc(as("bob"), "challenges/c3")));
  });

  it("a former member and a banned member are out", async () => {
    await patch("users/zed", { status: "banned" });
    await assertFails(getDocs(mine("zed", "zed")));
    await patch("users/zed", { status: "active" });
    await patch("challenges/c3", { memberIds: ["olivia"] });
    await assertFails(getDoc(doc(as("zed"), "challenges/c3")));
    expect((await assertSucceeds(getDocs(mine("zed", "zed")))).size).toBe(0);
  });

  it("the owner lists their drafts", async () => {
    const drafts = query(
      collection(as("olivia"), "challenges"),
      where("ownerId", "==", "olivia"),
      where("status", "==", "draft"),
    );
    expect((await assertSucceeds(getDocs(drafts))).docs.map((d) => d.id)).toEqual(["c2"]);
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
    ["D2: memberIds", { memberIds: ["olivia"] }],
    ["D7: termsVersion", { termsVersion: 1 }],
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
  it("edits the settings of a draft", async () => {
    await assertSucceeds(update("olivia", "c2", { title: "Evening run", maxParticipants: 5 }));
  });

  it.each([
    ["title", { title: "Evening run" }],
    ["description", { description: "Other" }],
    ["rules", { rules: "Other" }],
    ["moderator", { moderatorId: "bob", moderatorAccepted: false }],
    ["player-moderator mode", { allowModeratorAsPlayer: true }],
    ["dates", { startDate: daysFromNow(2) }],
    ["window", { checkInWindow: { startMinute: 0, endMinute: 1439 } }],
    ["penalty", { penaltyRule: { type: "points", points: 1, escalation: false } }],
    ["seats", { maxParticipants: 5 }],
  ] as [string, Data][])("D1: cannot edit the %s once published", async (_label, change) => {
    await assertFails(update("olivia", "c3", change));
    await assertFails(update("olivia", "c3", { ...change, status: "cancelled" }));
    // The same edit is fine while it is a draft.
    await assertSucceeds(update("olivia", "c2", change));
  });

  it("FR-CH-10: nothing changes once it is active", async () => {
    await assertFails(update("olivia", "c1", { title: "Evening run" }));
    await assertFails(update("olivia", "c1", { status: "cancelled" }));
  });

  it.each(["mert", "alice", "zed", "root", null])("%s cannot edit settings", async (uid) => {
    await assertFails(update(uid, "c2", { title: "Hacked" }));
    await assertFails(update(uid, "c3", { title: "Hacked" }));
  });

  it.each(["c2", "c3"])("cancels %s", async (id) => {
    await assertFails(updateDoc(doc(as("olivia"), `challenges/${id}`), { status: "cancelled" }));
    await assertSucceeds(update("olivia", id, { status: "cancelled" }));
    // ... and that is final.
    await assertFails(update("olivia", id, { status: "draft" }));
    await assertFails(update("olivia", id, { title: "Evening run" }));
  });

  it.each(["mert", "alice", "zed", null])("%s cannot cancel", async (uid) => {
    await assertFails(update(uid, "c2", { status: "cancelled" }));
    await assertFails(update(uid, "c3", { status: "cancelled" }));
  });

  it.each([
    ["cancelReason", { cancelReason: "owner_deleted" }],
    ["memberIds", { memberIds: [] }],
    ["termsVersion", { termsVersion: 9 }],
    ["startedAt", { startedAt: new Date(0) }],
  ] as [string, Data][])("%s is server-only", async (_label, change) => {
    for (const id of ["c2", "c3"]) {
      await assertFails(update("olivia", id, change));
      await assertFails(update("olivia", id, { ...change, status: "cancelled" }));
    }
  });

  it.each([
    ["c2", "pending"],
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
    await assertSucceeds(update("olivia", "c2", { status: "cancelled" }));
    await assertSucceeds(update("olivia", "c3", { status: "cancelled" }));
  });

  it("cannot switch to a retired category", async () => {
    await seed("challengeCategories/old", { name: { tr: "E", en: "O" }, icon: "x", isActive: false });
    const change = { categoryId: "old", categorySnapshot: { name: { tr: "E", en: "O" }, icon: "x" } };
    await assertFails(update("olivia", "c2", change));
    await patch("challengeCategories/old", { isActive: true });
    await assertSucceeds(update("olivia", "c2", change));
  });

  it("FR-SOC-03: somebody with a block between them cannot be made moderator", async () => {
    await seed("friendships/bob_olivia", { userIds: ["bob", "olivia"], status: "blocked", blockedBy: "bob" });
    await assertFails(update("olivia", "c2", { moderatorId: "bob" }));
    await assertFails(create("olivia", { ...challengeInput({ moderatorId: "bob" }), ...stamps() }));
    await patch("friendships/bob_olivia", { status: "accepted" });
    await assertSucceeds(update("olivia", "c2", { moderatorId: "bob" }));
    await assertSucceeds(create("olivia", { ...challengeInput({ moderatorId: "bob" }), ...stamps() }));
  });

  it("K13: a new moderator resets the acceptance; the owner cannot accept", async () => {
    await assertFails(update("olivia", "c2", { moderatorAccepted: true }));
    await patch("challenges/c2", { moderatorAccepted: true });
    await assertFails(update("olivia", "c2", { moderatorId: "bob" }));
    await assertFails(update("olivia", "c2", { moderatorId: "ghost", moderatorAccepted: false }));
    await assertSucceeds(update("olivia", "c2", { moderatorId: "bob", moderatorAccepted: false }));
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
    ["a removed required field", { rules: deleteField() }],
    ["K14: forged categorySnapshot", { categorySnapshot: { name: { tr: "X", en: "X" }, icon: "x" } }],
  ] as [string, Data][])("cannot write %s", async (_label, change) => {
    await assertFails(update("olivia", "c2", change));
  });

  it("K15: updatedAt is required", async () => {
    await assertFails(updateDoc(doc(as("olivia"), "challenges/c2"), { title: "Evening run" }));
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

describe("the draft the app writes", () => {
  // challenges_data_test.dart checks that the app writes exactly this file.
  const file = resolve(__dirname, "../../test/fixtures/challenge_draft.json");
  const written = JSON.parse(readFileSync(file, "utf8")) as Data;
  const draft = {
    ...written,
    startDate: new Date(written.startDate as string),
    endDate: new Date(written.endDate as string),
  };

  it("is created, saved again and deleted", async () => {
    await assertSucceeds(create("olivia", { ...draft, ...stamps() }));
    // What an update sends: no ownerId, status, scoring, visibility.
    const again = omit(draft, "ownerId", "status", "moderatorAccepted", "scoring", "visibility");
    await assertSucceeds(update("olivia", "new1", { ...again, title: "Evening run", moderatorId: "alice" }));
    await assertSucceeds(update("olivia", "new1", { status: "cancelled" }));
  });
});
