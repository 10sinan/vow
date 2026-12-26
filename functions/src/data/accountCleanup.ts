import { FieldValue, Firestore, Transaction } from "firebase-admin/firestore";
import { forgetAccount, isMember, memberIdsOf, playersOf } from "../domain/membership";
import { participantPath } from "../paths";
import { ANONYMOUS } from "./accounts";
import { Challenge, inTransaction, loadChallenge, saveMembership } from "./challengeStore";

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
  if ((c.status === "active" || c.status === "frozen") && isMember(m, uid)) {
    const participants = new Map(m.participants).set(uid, { ...record, status: "left" as const });
    tx.update(recordRef, { status: "left", userSnapshot: ANONYMOUS, updatedAt });
    tx.update(c.data.ref, {
      // Lets the owner ask somebody else (checkins-review BR-17).
      ...(m.moderatorId === uid ? { moderatorAccepted: false } : {}),
      memberIds: memberIdsOf({ participants }),
      participantCount: playersOf({ participants }).length,
      updatedAt,
    });
  } else {
    tx.update(recordRef, { userSnapshot: ANONYMOUS, updatedAt });
  }
}

/** BR-20: challenges the user owns, moderates or takes part in. */
export async function detachFromChallenges(db: Firestore, uid: string): Promise<void> {
  const [owned, moderated, records] = await Promise.all([
    db.collection("challenges").where("ownerId", "==", uid).select().get(),
    db.collection("challenges").where("moderatorId", "==", uid).where("status", "==", "pending").select().get(),
    db.collection("challengeParticipants").where("userId", "==", uid).select("challengeId").get(),
  ]);
  const ids = new Set([
    ...[...owned.docs, ...moderated.docs].map((d) => d.id),
    ...records.docs.map((d) => d.get("challengeId") as string),
  ]);
  const errors: unknown[] = [];
  for (const id of ids) {
    try {
      await inTransaction(db, async (tx) => {
        const challenge = await loadChallenge(tx, db, id);
        if (challenge) await detach(tx, db, challenge, uid);
        else tx.delete(db.doc(participantPath(id, uid)));
      });
    } catch (error) {
      errors.push(error);
    }
  }
  if (errors.length > 0) throw new AggregateError(errors, `challenges: ${errors.map(String).join("; ")}`);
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
