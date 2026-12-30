import { FieldValue, Firestore, Transaction } from "firebase-admin/firestore";
import { forgetAccount, isMember, memberIdsOf, Participant, playersOf } from "../domain/membership";
import { participantPath, userPath } from "../paths";
import { ANONYMOUS } from "./accounts";
import { Challenge, inTransaction, loadChallenge, saveMembership } from "./challengeStore";
import { runAll } from "./runAll";

/** Out of a challenge that has started; `record` is their active one. */
function leaveStarted(tx: Transaction, db: Firestore, c: Challenge, uid: string, record: Participant, change: object): void {
  const m = c.membership;
  const updatedAt = FieldValue.serverTimestamp();
  const participants = new Map(m.participants).set(uid, { ...record, status: "left" as const });
  tx.update(db.doc(participantPath(c.id, uid)), { ...change, status: "left", updatedAt });
  tx.update(c.data.ref, {
    // Lets the owner ask somebody else (checkins-review BR-17).
    ...(m.moderatorId === uid ? { moderatorAccepted: false } : {}),
    memberIds: memberIdsOf({ participants }),
    participantCount: playersOf({ participants }).length,
    updatedAt,
  });
}

const hasStarted = (c: Challenge): boolean => c.status === "active" || c.status === "frozen";

/** What BR-20 asks for in one challenge. Running it again changes nothing. */
async function detach(tx: Transaction, db: Firestore, c: Challenge, uid: string): Promise<void> {
  const m = c.membership;
  const updatedAt = FieldValue.serverTimestamp();
  const record = m.participants.get(uid);
  const recordRef = db.doc(participantPath(c.id, uid));

  if (m.ownerId === uid) {
    // Never published: a draft, or one its owner deleted (which only cancels it).
    if (c.data.get("termsVersion") === undefined) {
      tx.delete(c.data.ref);
      return;
    }
    if (c.status === "pending") {
      tx.update(c.data.ref, { status: "cancelled", cancelReason: "owner_deleted", updatedAt });
      if (record) tx.update(recordRef, { userSnapshot: ANONYMOUS, updatedAt });
      return;
    }
  } else if (c.status === "pending") {
    await saveMembership(tx, db, c, forgetAccount(m, uid));
    return;
  }

  if (!record) return;
  if (hasStarted(c) && isMember(m, uid)) {
    leaveStarted(tx, db, c, uid, record, { userSnapshot: ANONYMOUS });
  } else {
    tx.update(recordRef, { userSnapshot: ANONYMOUS, updatedAt });
  }
}

/** Challenges the user owns, moderates or takes part in. */
async function challengesOf(db: Firestore, uid: string): Promise<Set<string>> {
  const [owned, moderated, records] = await Promise.all([
    db.collection("challenges").where("ownerId", "==", uid).select().get(),
    db.collection("challenges").where("moderatorId", "==", uid).where("status", "==", "pending").select().get(),
    db.collection("challengeParticipants").where("userId", "==", uid).select("challengeId").get(),
  ]);
  return new Set([
    ...[...owned.docs, ...moderated.docs].map((d) => d.id),
    ...records.docs.map((d) => d.get("challengeId") as string),
  ]);
}

/** BR-20 for all of them. */
export async function detachFromChallenges(db: Firestore, uid: string): Promise<void> {
  await inEach(db, await challengesOf(db, uid), async (tx, id) => {
    const challenge = await loadChallenge(tx, db, id);
    if (challenge) await detach(tx, db, challenge, uid);
    else tx.delete(db.doc(participantPath(id, uid)));
  });
}

/** One transaction per challenge; one that fails does not stop the others. */
const inEach = (db: Firestore, ids: Iterable<string>, body: (tx: Transaction, id: string) => Promise<void>): Promise<void> =>
  runAll(
    "challenges",
    [...ids].map((id) => () => inTransaction(db, (tx) => body(tx, id))),
  );

// ---- Bans (modules/admin BR-19) ---------------------------------------------

/** Read in every transaction: the ban may have been lifted since the event. */
const isBanned = async (tx: Transaction, db: Firestore, uid: string): Promise<boolean> =>
  (await tx.get(db.doc(userPath(uid)))).get("status") === "banned";

/**
 * What a ban does in one challenge. Unlike a deleted account, the person keeps
 * name, drafts and finished challenges. Writes only if there is something to
 * change, so running it again does nothing.
 */
async function expel(tx: Transaction, db: Firestore, c: Challenge, uid: string): Promise<void> {
  const m = c.membership;
  if (c.status === "pending" && m.ownerId === uid) {
    const updatedAt = FieldValue.serverTimestamp();
    tx.update(c.data.ref, { status: "cancelled", cancelReason: "moderation", updatedAt });
    return;
  }
  const record = m.participants.get(uid);
  // Somebody the owner removed stays removed, or the code would let them in again.
  if (!record || !isMember(m, uid)) return;
  if (c.status === "pending") await saveMembership(tx, db, c, forgetAccount(m, uid));
  else if (hasStarted(c)) leaveStarted(tx, db, c, uid, record, {});
}

/** Open invites the banned person sent or received. */
async function withdrawInvitesOf(db: Firestore, uid: string, batchSize = 400): Promise<void> {
  for (const side of ["inviterId", "inviteeId"]) {
    const open = db.collection("challengeInvites").where(side, "==", uid).where("status", "==", "pending").limit(batchSize);
    for (let isDone = false; !isDone; ) {
      isDone = await inTransaction(db, async (tx) => {
        if (!(await isBanned(tx, db, uid))) return true;
        const page = await tx.get(open);
        page.docs.forEach((doc) => tx.delete(doc.ref));
        return page.size < batchSize;
      });
    }
  }
}

export async function removeBanned(db: Firestore, uid: string): Promise<void> {
  await runAll("ban", [
    async () =>
      inEach(db, await challengesOf(db, uid), async (tx, id) => {
        if (!(await isBanned(tx, db, uid))) return;
        const challenge = await loadChallenge(tx, db, id);
        if (challenge) await expel(tx, db, challenge, uid);
      }),
    () => withdrawInvitesOf(db, uid),
  ]);
}

/** Invites the user sent or received, in batches. */
export async function deleteInvites(db: Firestore, uid: string, batchSize = 500): Promise<void> {
  for (const side of ["inviterId", "inviteeId"]) {
    const query = db.collection("challengeInvites").where(side, "==", uid).limit(batchSize);
    for (;;) {
      const page = await query.get();
      if (page.empty) break;
      const batch = db.batch();
      page.docs.forEach((doc) => batch.delete(doc.ref));
      await batch.commit();
    }
  }
}
