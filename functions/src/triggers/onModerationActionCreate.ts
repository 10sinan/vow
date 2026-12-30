import { DocumentData, Firestore, getFirestore, Timestamp } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { syncWarning } from "../data/notificationSources";
import { BucketSource, deleteFilesUntil } from "../data/proofFiles";
import { runAll } from "../data/runAll";
import { avatarPrefix, checkInFilesPrefix } from "../paths";

/** The files of what was removed (modules/admin BR-13, BR-14). */
async function deleteFiles(bucket: BucketSource, action: DocumentData): Promise<void> {
  if (action.content !== "remove") return;
  if (action.targetType === "user") {
    // They may have picked a new avatar since.
    await deleteFilesUntil(bucket, avatarPrefix(action.targetId), (action.createdAt as Timestamp).toMillis());
  } else if (action.targetType === "checkin") {
    // By folder: also the photos that were replaced earlier.
    const prefix = checkInFilesPrefix(action.targetId);
    if (prefix) await bucket().deleteFiles({ prefix });
  }
}

/** What the callable cannot do in its transaction. Safe to run twice. */
export const handleModerationAction = (
  db: Firestore,
  bucket: BucketSource,
  actionId: string,
  action: DocumentData,
): Promise<void> =>
  runAll("moderation", [
    ...(action.account === "warn" ? [() => syncWarning(db, actionId)] : []),
    () => deleteFiles(bucket, action),
  ]);

export const onModerationActionCreate = onDocumentCreated(
  { document: "moderationActions/{actionId}", region: REGION, retry: true },
  async (event) => {
    if (!event.data) return;
    await handleModerationAction(getFirestore(), () => getStorage().bucket(), event.params.actionId, event.data.data());
  },
);
