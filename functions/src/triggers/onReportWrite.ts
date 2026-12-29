import { DocumentData, getFirestore } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { syncReport } from "../data/notificationSources";

/** Whoever reported is told once it is closed (modules/admin BR-11). */
export const closesReport = (before: DocumentData | undefined, after: DocumentData | undefined): boolean =>
  after !== undefined && after.status !== "open" && before?.status !== after.status;

export const onReportWrite = onDocumentWritten(
  { document: "reports/{reportId}", region: REGION, retry: true },
  async (event) => {
    if (!closesReport(event.data?.before.data(), event.data?.after.data())) return;
    await syncReport(getFirestore(), event.params.reportId);
  },
);
