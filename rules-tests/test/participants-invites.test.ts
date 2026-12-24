/** challengeParticipants, challengeInvites, inviteCodes (docs/06 §3.3). */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { collection, deleteDoc, doc, getDoc, getDocs, orderBy, query, setDoc, updateDoc, where } from "firebase/firestore";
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

  it.each([
    ["alice", "c1_alice", "active"],
    ["alice", "c3_alice", "pending"],
    ["olivia", "c1_olivia", "active, as its owner"],
    ["root", "c1_alice", "active, as an admin"],
  ])("D1: %s cannot write %s (%s); leaving is leaveChallenge", async (uid, id) => {
    for (const status of ["left", "removed", "active"]) await assertFails(update(uid, id, { status }));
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
  const invites = (uid: string | null) => collection(as(uid), "challengeInvites");

  it("D1: no client creates one, whatever the challenge, role or ID", async () => {
    for (const id of ["c3_zed", "i1"]) {
      for (const change of [{}, { challengeId: "c2" }, { role: "moderator", inviteeId: "mert" }]) {
        for (const uid of ["olivia", "zed", "root", null]) {
          await assertFails(setDoc(doc(as(uid), `challengeInvites/${id}`), { ...invite(change), ...stamps() }));
        }
      }
    }
  });

  it("D1: no client answers, changes or deletes one", async () => {
    await seed("challengeInvites/c3_zed", invite());
    for (const uid of ["zed", "olivia", "alice", "root", null]) {
      const ref = doc(as(uid), "challengeInvites/c3_zed");
      for (const status of ["accepted", "declined", "expired"]) {
        await assertFails(updateDoc(ref, { status, ...touch() }));
      }
      await assertFails(deleteDoc(ref));
    }
  });

  it("only the two sides read it, one by one or as a list", async () => {
    await seed("challengeInvites/c3_zed", invite());
    const mine = (uid: string, owner = uid) =>
      query(invites(uid), where("inviteeId", "==", owner), where("status", "==", "pending"));
    await assertSucceeds(getDoc(doc(as("zed"), "challengeInvites/c3_zed")));
    await assertSucceeds(getDoc(doc(as("olivia"), "challengeInvites/c3_zed")));
    expect((await assertSucceeds(getDocs(mine("zed")))).size).toBe(1);
    for (const uid of [null, "alice", "mert"]) await assertFails(getDoc(doc(as(uid), "challengeInvites/c3_zed")));
    await assertFails(getDocs(mine("alice", "zed")));
    await patch("users/zed", { status: "banned" });
    await assertFails(getDocs(mine("zed")));
  });

  it("the owner lists the invites of a challenge only with inviterId in the query", async () => {
    await seed("challengeInvites/c3_zed", invite());
    const all = query(invites("olivia"), where("challengeId", "==", "c3"));
    await assertFails(getDocs(all));
    expect((await assertSucceeds(getDocs(query(all, where("inviterId", "==", "olivia"))))).size).toBe(1);
    await assertFails(
      getDocs(query(invites("mert"), where("challengeId", "==", "c3"), where("inviterId", "==", "olivia"))),
    );
  });
});

describe("inviteCodes", () => {
  it("nobody reads, lists or writes them", async () => {
    await seed("inviteCodes/ABC234", { challengeId: "c3" });
    for (const uid of [null, "olivia", "alice", "zed", "root"]) {
      const ref = doc(as(uid), "inviteCodes/ABC234");
      await assertFails(getDoc(ref));
      await assertFails(getDocs(collection(as(uid), "inviteCodes")));
      await assertFails(setDoc(doc(as(uid), "inviteCodes/XYZ789"), { challengeId: "c3", ...stamps() }));
      await assertFails(updateDoc(ref, { challengeId: "c1" }));
      await assertFails(deleteDoc(ref));
    }
  });
});
