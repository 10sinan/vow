import { Firestore, getFirestore, Timestamp } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { inTransaction } from "../data/challengeStore";
import { visibleComments } from "../data/commentStore";
import { syncComment } from "../data/notificationSources";
import { runAll } from "../data/runAll";
import { checkInPath } from "../paths";

export const changesCount = (before: unknown, after: unknown): boolean => (before === "visible") !== (after === "visible");

/**
 * BR-08: counted anew each time, because triggers may run twice and in any
 * order. Leaves everything a decision depends on alone (BR-12).
 */
export async function recountComments(db: Firestore, checkInId: string): Promise<void> {
  await inTransaction(db, async (tx) => {
    const checkIn = await tx.get(db.doc(checkInPath(checkInId)));
    if (!checkIn.exists) return;
    const commentCount = (await tx.get(visibleComments(db, checkInId).count())).data().count;
    if ((checkIn.get("commentCount") ?? 0) === commentCount) return;
    tx.update(checkIn.ref, { commentCount, updatedAt: Timestamp.now() });
  });
}

/** The number under the check-in, and the notification of its player (modules/notifications BR-17). */
export const handleCommentWrite = (
  db: Firestore,
  commentId: string,
  checkInId: string,
  { recount = recountComments, notify = syncComment } = {},
): Promise<void> => runAll("comment", [() => recount(db, checkInId), () => notify(db, commentId)]);

export const onCommentWrite = onDocumentWritten(
  { document: "comments/{commentId}", region: REGION, retry: true },
  async (event) => {
    const { before, after } = event.data ?? {};
    if (!changesCount(before?.get("status"), after?.get("status"))) return;
    const checkInId = (after?.get("checkInId") ?? before?.get("checkInId")) as string;
    await handleCommentWrite(getFirestore(), event.params.commentId, checkInId);
  },
);
