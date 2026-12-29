import { DocumentData, getFirestore } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { syncPenalty } from "../data/notificationSources";

/** Proof and a finished task are not reported (modules/notifications BR-16). */
export const changesPenalty = (before: DocumentData | undefined, after: DocumentData | undefined): boolean =>
  after !== undefined && (before === undefined || (before.status !== "waived" && after.status === "waived"));

export const onPenaltyWrite = onDocumentWritten(
  { document: "penalties/{penaltyId}", region: REGION, retry: true },
  async (event) => {
    if (!changesPenalty(event.data?.before.data(), event.data?.after.data())) return;
    await syncPenalty(getFirestore(), event.params.penaltyId);
  },
);
