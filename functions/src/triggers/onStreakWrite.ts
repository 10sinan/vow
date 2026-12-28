import { getFirestore } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { awardStreakBadges } from "../data/badgeStore";

export const raisesLongest = (before: number | undefined, after: number | undefined): boolean =>
  (after ?? 0) > (before ?? 0);

/** Global streaks are the only ones (docs/04 §3.10). */
export const onStreakWrite = onDocumentWritten(
  { document: "streaks/{streakId}", region: REGION, retry: true },
  async (event) => {
    const { before, after } = event.data ?? {};
    if (!raisesLongest(before?.get("longest"), after?.get("longest"))) return;
    await awardStreakBadges(getFirestore(), after?.get("userId"));
  },
);
