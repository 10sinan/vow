/**
 * The one place that writes notifications (modules/notifications §6). Nothing
 * is taken from the event that led here: what should be there is read in the
 * same transaction, so triggers may run late, twice or in any order (BR-02).
 */
import { Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { latestSource, NotificationState, refreshOf, RETENTION_MS } from "../domain/notification";
import { notificationPath, userPath } from "../paths";
import { inTransaction } from "./challengeStore";

export interface NotificationDraft extends NotificationState {
  userId: string;
  actorId?: string;
  challengeId?: string;
  checkInId?: string;
}

/**
 * `null`: there is nothing to report (any more), so it goes. `leave`: no new
 * one, but what is there stays, as for somebody who left the challenge (§11).
 */
export type Wanted = NotificationDraft | null | "leave";

/** Firestore refuses `undefined`, and a trigger that fails is tried again for days. The app skips what is incomplete. */
const complete = (params: Record<string, unknown>) =>
  Object.fromEntries(Object.entries(params).map(([key, value]) => [key, value ?? null]));

/** Brings one notification in line with the records. `load` only reads. */
export async function syncNotification(
  db: Firestore,
  id: string,
  load: (tx: Transaction) => Promise<Wanted>,
): Promise<void> {
  const ref = db.doc(notificationPath(id));
  await inTransaction(db, async (tx) => {
    const wanted = await load(tx);
    if (wanted === "leave") return;
    const stored = await tx.get(ref);
    // onUserDelete removes the user first, so nothing is left behind (BR-09).
    if (wanted === null || !(await tx.get(db.doc(userPath(wanted.userId)))).exists) {
      if (stored.exists) tx.delete(ref);
      return;
    }

    const at = Timestamp.now();
    const before = stored.exists ? (stored.data() as NotificationState) : null;
    const refresh = before ? refreshOf(before, wanted) : "renew";
    if (refresh === "keep") return;
    if (refresh === "count") {
      tx.update(ref, { "params.count": wanted.params.count, updatedAt: at });
      return;
    }
    tx.set(ref, {
      userId: wanted.userId,
      type: wanted.type,
      actorId: wanted.actorId ?? null,
      challengeId: wanted.challengeId ?? null,
      checkInId: wanted.checkInId ?? null,
      params: complete(wanted.params),
      source: before && wanted.type === "review_pending" ? latestSource(before.source, wanted.source) : wanted.source,
      isRead: false,
      expiresAt: Timestamp.fromMillis(at.toMillis() + RETENTION_MS),
      createdAt: at,
      updatedAt: at,
    });
  });
}
