/** challengeParticipants, challengeInvites (docs/06 §3.3). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { collection, deleteDoc, doc, getDoc, getDocs, orderBy, query, setDoc, updateDoc, where, writeBatch } from "firebase/firestore";
import { as, Data, participantDoc, patch, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld();

describe("challengeParticipants", () => {
  const participants = (uid: string | null) => collection(as(uid), "challengeParticipants");
  const update = (uid: string | null, id: string, data: Data) =>
    updateDoc(doc(as(uid), `challengeParticipants/${id}`), { ...data, ...touch() });

  it.each(["alice", "bob", "mert", "olivia", "root"])("%s reads a fellow member", async (uid) => {
    await assertSucceeds(getDoc(doc(as(uid), "challengeParticipants/c1_bob")));
  });

  it.each([null, "zed", "lena", "bora"])("%s cannot read members", async (uid) => {
    await assertFails(getDoc(doc(as(uid), "challengeParticipants/c1_bob")));
  });

  it("owner and moderator read members without a participant document", async () => {
    await assertSucceeds(getDoc(doc(as("olivia"), "challengeParticipants/c3_alice")));
    await assertSucceeds(getDoc(doc(as("mert"), "challengeParticipants/c3_alice")));
  });

  it("K12: a user reads and lists their own records, whatever the status", async () => {
    await assertSucceeds(getDoc(doc(as("lena"), "challengeParticipants/c1_lena")));
    await assertSucceeds(
      getDocs(query(participants("lena"), where("userId", "==", "lena"), where("status", "==", "left"))),
    );
    await assertFails(getDocs(query(participants("zed"), where("userId", "==", "alice"))));
    await assertFails(getDocs(query(participants("bora"), where("userId", "==", "bora"))));
  });

  it("leaderboard query: members only", async () => {
    const board = (uid: string | null) =>
      query(
        participants(uid),
        where("challengeId", "==", "c1"),
        where("role", "==", "player"),
        orderBy("score", "desc"),
        orderBy("longestStreak", "desc"),
      );
    const result = await assertSucceeds(getDocs(board("alice")));
    expect(result.size).toBe(5);
    await assertSucceeds(getDocs(board("mert")));
    for (const uid of [null, "zed", "lena", "bora"]) await assertFails(getDocs(board(uid)));
  });

  it("FR-CH-11: a player leaves an active or pending challenge", async () => {
    await assertSucceeds(update("alice", "c1_alice", { status: "left" }));
    await assertSucceeds(update("alice", "c3_alice", { status: "left" }));
  });

  it("nobody leaves for someone else, twice, or after the end", async () => {
    await assertFails(update("bob", "c1_alice", { status: "left" }));
    await assertFails(update("olivia", "c1_alice", { status: "removed" }));
    await assertFails(update("lena", "c1_lena", { status: "active" }));
    await assertFails(update("bora", "c1_bora", { status: "left" }));
    await patch("challenges/c1", { status: "completed" });
    await assertFails(update("alice", "c1_alice", { status: "left" }));
  });

  it.each(["invited", "removed", "left"])("%s is not a state to leave from", async (status) => {
    await patch("challengeParticipants/c1_alice", { status });
    await assertFails(update("alice", "c1_alice", { status: "left" }));
  });

  it("nobody leaves a frozen challenge, or without updatedAt (K15)", async () => {
    await assertFails(updateDoc(doc(as("alice"), "challengeParticipants/c1_alice"), { status: "left" }));
    await patch("challenges/c1", { status: "frozen" });
    await assertFails(update("alice", "c1_alice", { status: "left" }));
  });

  it("moderators cannot leave, even as player-moderators (K6)", async () => {
    await assertFails(update("mert", "c1_mert", { status: "left" }));
    await patch("challengeParticipants/c1_mert", { role: "player" });
    await assertFails(update("mert", "c1_mert", { status: "left" }));
    // A moderator record counts even if the challenge names someone else.
    await patch("challengeParticipants/c1_bob", { role: "moderator" });
    await assertFails(update("bob", "c1_bob", { status: "left" }));
  });

  it.each([
    ["score", { score: 999 }],
    ["currentStreak", { currentStreak: 99 }],
    ["longestStreak", { longestStreak: 99 }],
    ["approvedCount", { approvedCount: 99 }],
    ["rejectedCount", { rejectedCount: 0.5 }],
    ["missedCount", { missedCount: 9 }],
    ["penaltyCount", { penaltyCount: 9 }],
    ["rank", { rank: 1 }],
    ["role", { role: "moderator" }],
  ])("%s is server-only, for players and admins", async (_label, change) => {
    await assertFails(update("alice", "c1_alice", change));
    await assertFails(update("alice", "c1_alice", { ...change, status: "left" }));
    await assertFails(update("root", "c1_alice", change));
  });

  it("nobody creates or deletes records", async () => {
    for (const uid of ["zed", "olivia", "root"]) {
      await assertFails(
        setDoc(doc(as(uid), "challengeParticipants/c1_zed"), { ...participantDoc("c1", "zed"), ...stamps() }),
      );
      await assertFails(deleteDoc(doc(as(uid), "challengeParticipants/c1_alice")));
    }
  });
});

describe("challengeInvites", () => {
  const invite = (overrides: Data = {}): Data => ({
    challengeId: "c3",
    inviterId: "olivia",
    inviteeId: "zed",
    role: "player",
    status: "pending",
    ...overrides,
  });
  const create = (uid: string | null, data: Data) =>
    setDoc(doc(as(uid), "challengeInvites/i1"), { ...data, ...stamps() });
  const respond = (uid: string | null, data: Data) =>
    updateDoc(doc(as(uid), "challengeInvites/i1"), { ...data, ...touch() });

  it("the owner invites before the start", async () => {
    await assertSucceeds(create("olivia", invite()));
    await assertSucceeds(
      setDoc(doc(as("olivia"), "challengeInvites/i2"), { ...invite({ challengeId: "c2" }), ...stamps() }),
    );
  });

  it("the moderator invite goes to the assigned moderator only", async () => {
    await assertFails(create("olivia", invite({ role: "moderator" })));
    await assertSucceeds(create("olivia", invite({ role: "moderator", inviteeId: "mert" })));
  });

  it.each([
    ["a started challenge", { challengeId: "c1" }],
    ["an unknown challenge", { challengeId: "ghost" }],
    ["themselves", { inviteeId: "olivia" }],
    ["an unknown user", { inviteeId: "ghost" }],
    ["a pre-accepted invite", { status: "accepted" }],
    ["an unknown role", { role: "admin" }],
    ["a forged inviter", { inviterId: "mert" }],
    ["an unknown field", { extra: 1 }],
  ] as [string, Data][])("the owner cannot create: %s", async (_label, change) => {
    await assertFails(create("olivia", invite(change)));
  });

  it("needs server timestamps (K15)", async () => {
    const ref = doc(as("olivia"), "challengeInvites/i1");
    await assertFails(setDoc(ref, { ...invite(), ...stamps(), createdAt: new Date(0) }));
    await seed("challengeInvites/i1", invite());
    await assertFails(updateDoc(doc(as("zed"), "challengeInvites/i1"), { status: "accepted" }));
  });

  it("FR-SOC-03: a block between them stops invites, whoever blocked", async () => {
    const block = { userIds: ["olivia", "zed"], status: "blocked" };
    for (const blockedBy of ["olivia", "zed"]) {
      await seed("friendships/olivia_zed", { ...block, blockedBy });
      await assertFails(create("olivia", invite()));
    }
    await patch("friendships/olivia_zed", { status: "accepted" });
    await assertSucceeds(create("olivia", invite()));
  });

  it("a replaced moderator can decline the old invite but not accept it", async () => {
    await seed("challengeInvites/i1", invite({ role: "moderator", inviteeId: "mert" }));
    await patch("challenges/c3", { moderatorId: "bob" });
    await assertFails(respond("mert", { status: "accepted" }));
    await assertSucceeds(respond("mert", { status: "declined" }));
    await seed("challengeInvites/i1", invite({ role: "moderator", inviteeId: "bob" }));
    await assertSucceeds(respond("bob", { status: "accepted" }));
  });

  it("switching the moderator and inviting in one batch counts the new one", async () => {
    const batch = (inviteeId: string) => {
      const db = as("olivia");
      return writeBatch(db)
        .update(doc(db, "challenges/c3"), { moderatorId: "bob", ...touch() })
        .set(doc(db, "challengeInvites/i1"), { ...invite({ role: "moderator", inviteeId }), ...stamps() })
        .commit();
    };
    await assertFails(batch("mert"));
    await assertSucceeds(batch("bob"));
  });

  it("non-owners cannot invite", async () => {
    await assertFails(create("alice", invite({ inviterId: "alice" })));
    await assertFails(create("mert", invite({ inviterId: "mert" })));
    await assertFails(create(null, invite()));
    await patch("users/olivia", { status: "banned" });
    await assertFails(create("olivia", invite()));
  });

  it("only the two sides read it, one by one or as a list", async () => {
    await seed("challengeInvites/i1", invite());
    const mine = (uid: string, owner = uid) =>
      query(collection(as(uid), "challengeInvites"), where("inviteeId", "==", owner), where("status", "==", "pending"));
    await assertSucceeds(getDoc(doc(as("zed"), "challengeInvites/i1")));
    await assertSucceeds(getDoc(doc(as("olivia"), "challengeInvites/i1")));
    await assertSucceeds(getDocs(mine("zed")));
    for (const uid of [null, "alice", "mert"]) await assertFails(getDoc(doc(as(uid), "challengeInvites/i1")));
    await assertFails(getDocs(mine("alice", "zed")));
  });

  it.each(["accepted", "declined"])("the invitee answers: %s", async (status) => {
    await seed("challengeInvites/i1", invite());
    await assertSucceeds(respond("zed", { status }));
  });

  it("invalid answers are rejected", async () => {
    await seed("challengeInvites/i1", invite());
    await assertFails(respond("olivia", { status: "accepted" }));
    await assertFails(respond("alice", { status: "accepted" }));
    await assertFails(respond("zed", { status: "expired" }));
    await assertFails(respond("zed", { status: "accepted", role: "moderator" }));
    await patch("challengeInvites/i1", { status: "declined" });
    await assertFails(respond("zed", { status: "accepted" }));
    await seed("challengeInvites/i1", invite({ challengeId: "c1" }));
    await assertFails(respond("zed", { status: "accepted" }));
  });

  it("only the challenge owner deletes it", async () => {
    await seed("challengeInvites/i1", invite());
    await assertFails(deleteDoc(doc(as("zed"), "challengeInvites/i1")));
    await assertFails(deleteDoc(doc(as("alice"), "challengeInvites/i1")));
    await assertSucceeds(deleteDoc(doc(as("olivia"), "challengeInvites/i1")));
  });
});
