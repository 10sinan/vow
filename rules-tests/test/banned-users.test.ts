/**
 * K2 / docs/06 §6: a banned or suspended user can do nothing, not even with
 * their own records. Every denial is paired with the same operation by the
 * user while active, so it fails for the right reason only.
 */
import { assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc } from "firebase/firestore";
import { as, checkInDoc, checkInId, Data, mediaDoc, patch, penaltyDoc, seed, stamps, touch, useWorld } from "./helpers/world";

useWorld();

const invite = { challengeId: "c3", inviterId: "olivia", inviteeId: "bob", role: "player", status: "pending" };
const friendship = { userIds: ["alice", "bob"], requesterId: "alice", addresseeId: "bob", status: "pending" };
const comment = { challengeId: "c1", checkInId: "x", authorId: "bob", text: "Hi", status: "visible" };

type Case = [label: string, uid: string, fixture: [string, Data] | null, run: (db: ReturnType<typeof as>) => Promise<unknown>];
const cases: Case[] = [
  ["read an invite", "bob", ["challengeInvites/i", invite], (db) => getDoc(doc(db, "challengeInvites/i"))],
  ["answer an invite", "bob", ["challengeInvites/i", invite], (db) =>
    updateDoc(doc(db, "challengeInvites/i"), { status: "accepted", ...touch() })],
  ["withdraw an invite", "olivia", ["challengeInvites/i", invite], (db) => deleteDoc(doc(db, "challengeInvites/i"))],
  ["leave a challenge", "bob", null, (db) =>
    updateDoc(doc(db, "challengeParticipants/c1_bob"), { status: "left", ...touch() })],
  ["edit a challenge", "olivia", null, (db) => updateDoc(doc(db, "challenges/c3"), { title: "New title", ...touch() })],
  ["delete a check-in", "bob", [`dailyCheckIns/${checkInId("bob")}`, checkInDoc("bob")], (db) =>
    deleteDoc(doc(db, `dailyCheckIns/${checkInId("bob")}`))],
  ["delete a photo", "bob", ["proofMedia/m", mediaDoc("bob", "m")], (db) => deleteDoc(doc(db, "proofMedia/m"))],
  ["resolve a penalty", "mert", ["penalties/p", penaltyDoc("alice")], (db) =>
    updateDoc(doc(db, "penalties/p"), {
      status: "completed",
      resolvedBy: "mert",
      resolvedAt: serverTimestamp(),
      ...touch(),
    })],
  ["remove a comment", "bob", ["comments/k", comment], (db) =>
    updateDoc(doc(db, "comments/k"), { status: "deleted", ...touch() })],
  ["look up a missing friendship", "bob", null, (db) => getDoc(doc(db, "friendships/alice_bob"))],
  ["read a friendship", "bob", ["friendships/alice_bob", friendship], (db) => getDoc(doc(db, "friendships/alice_bob"))],
  ["answer a friend request", "bob", ["friendships/alice_bob", friendship], (db) =>
    updateDoc(doc(db, "friendships/alice_bob"), { status: "accepted", respondedAt: serverTimestamp(), ...touch() })],
  ["end a friendship", "bob", ["friendships/alice_bob", friendship], (db) => deleteDoc(doc(db, "friendships/alice_bob"))],
  ["mark a notification read", "bob", ["notifications/n", { userId: "bob", isRead: false }], (db) =>
    updateDoc(doc(db, "notifications/n"), { isRead: true, ...touch() })],
  ["delete a notification", "bob", ["notifications/n", { userId: "bob", isRead: false }], (db) =>
    deleteDoc(doc(db, "notifications/n"))],
  ["report", "bob", null, (db) =>
    setDoc(doc(db, "reports/r"), {
      reporterId: "bob",
      targetType: "user",
      targetId: "zed",
      reason: "Spam",
      status: "open",
      ...stamps(),
    })],
];

it.each(cases)("a blocked account cannot %s", async (_label, uid, fixture, run) => {
  if (fixture) await seed(...fixture);
  for (const status of ["banned", "suspended"]) {
    await patch(`users/${uid}`, { status });
    await assertFails(run(as(uid)));
  }
  await patch(`users/${uid}`, { status: "active" });
  await assertSucceeds(run(as(uid)));
});
