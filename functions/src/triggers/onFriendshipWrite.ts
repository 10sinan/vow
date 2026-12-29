import { DocumentData, getFirestore } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { syncFriendship } from "../data/notificationSources";
import { differs } from "./fields";

export const changesFriendship = (before: DocumentData | undefined, after: DocumentData | undefined): boolean =>
  differs(before, after, "status", "requesterId");

export const onFriendshipWrite = onDocumentWritten(
  { document: "friendships/{friendshipId}", region: REGION, retry: true },
  async (event) => {
    const [before, after] = [event.data?.before.data(), event.data?.after.data()];
    if (!changesFriendship(before, after)) return;
    const [a, b] = (after ?? before)?.userIds as [string, string];
    await syncFriendship(getFirestore(), a, b);
  },
);
