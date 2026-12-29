import { DocumentData, Firestore, getFirestore } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { QUEUE_STATUSES, syncDecision, syncReviewQueue } from "../data/notificationSources";
import { runAll } from "../data/runAll";
import { differs } from "./fields";

type Written = DocumentData | undefined;

/** Something came to the moderator, or was taken from there (modules/notifications BR-14). */
export const changesQueue = (before: Written, after: Written): boolean =>
  differs(before, after, "status", "statusDeadline") &&
  [before, after].some((checkIn) => QUEUE_STATUSES.includes(checkIn?.status));

/** Something was decided, or the proof that was asked for has arrived (BR-15). */
export const changesDecision = (before: Written, after: Written): boolean =>
  differs(before, after, "lastReviewId") || (before?.status === "needs_more_proof" && after?.status === "pending_review");

/**
 * Check-ins are written often: reactions, the number of comments and points
 * also end up here. Those, and days that were missed, read nothing.
 */
export async function handleCheckInWrite(
  db: Firestore,
  checkInId: string,
  before: Written,
  after: Written,
  { queue = syncReviewQueue, decide = syncDecision } = {},
): Promise<void> {
  const challengeId = (after ?? before)?.challengeId as string;
  await runAll("check-in", [
    ...(changesQueue(before, after) ? [() => queue(db, challengeId)] : []),
    ...(changesDecision(before, after) ? [() => decide(db, checkInId)] : []),
  ]);
}

export const onCheckInWrite = onDocumentWritten(
  { document: "dailyCheckIns/{checkInId}", region: REGION, retry: true },
  (event) =>
    handleCheckInWrite(getFirestore(), event.params.checkInId, event.data?.before.data(), event.data?.after.data()),
);
