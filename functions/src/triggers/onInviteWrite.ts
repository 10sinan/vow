import { DocumentData, getFirestore } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { syncInvite } from "../data/notificationSources";
import { differs } from "./fields";

/** An open invite is also written when the title of the challenge changes, which is no new invite (BR-13). */
export const changesInvite = (before: DocumentData | undefined, after: DocumentData | undefined): boolean =>
  differs(before, after, "status", "role");

export const onInviteWrite = onDocumentWritten(
  { document: "challengeInvites/{inviteId}", region: REGION, retry: true },
  async (event) => {
    const [before, after] = [event.data?.before.data(), event.data?.after.data()];
    if (!changesInvite(before, after)) return;
    const { challengeId, inviteeId } = (after ?? before) as { challengeId: string; inviteeId: string };
    await syncInvite(getFirestore(), challengeId, inviteeId);
  },
);
