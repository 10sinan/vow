import { getFirestore } from "firebase-admin/firestore";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { syncBadge } from "../data/notificationSources";

export const onUserBadgeCreate = onDocumentCreated(
  { document: "userBadges/{userBadgeId}", region: REGION, retry: true },
  (event) => syncBadge(getFirestore(), event.params.userBadgeId),
);
