import { FieldValue, Firestore, getFirestore } from "firebase-admin/firestore";
import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import { REGION } from "../config";
import { awardChallengeBadges } from "../data/badgeStore";
import { inTransaction } from "../data/challengeStore";
import { runAll } from "../data/runAll";
import { challengePath, inviteCodePath } from "../paths";

/**
 * Invites close when a challenge stops being pending, and once more when it is
 * over: a moderator may still be asked then (leaderboard-penalties BR-17). Not
 * when it freezes, the invite to a new moderator stays open.
 */
export const closesInvites = (before: unknown, after: unknown): boolean =>
  (before === "pending" && after !== "pending") || (before === "active" && after === "completed");

/**
 * BR-18: once a challenge is no longer pending, its open invites expire and
 * the code is free again. Safe to run twice, and next to onUserDelete, which
 * may be deleting the same invites.
 */
export async function closeInvites(db: Firestore, challengeId: string, inviteCode: string | null): Promise<void> {
  await inTransaction(db, async (tx) => {
    const codeRef = inviteCode ? db.doc(inviteCodePath(inviteCode)) : null;
    const code = codeRef && (await tx.get(codeRef));
    const open = await tx.get(
      db.collection("challengeInvites").where("challengeId", "==", challengeId).where("status", "==", "pending"),
    );
    const challenge = await tx.get(db.doc(challengePath(challengeId)));
    // This may run late, when a deleted moderator is already being replaced
    // (checkins-review BR-17); that invite is not left over from before.
    const isReplacement = (inviteeId: string) =>
      challenge.get("status") === "active" &&
      challenge.get("moderatorAccepted") === false &&
      challenge.get("moderatorId") === inviteeId;
    for (const invite of open.docs) {
      if (invite.get("role") === "moderator" && isReplacement(invite.get("inviteeId"))) continue;
      tx.update(invite.ref, { status: "expired", updatedAt: FieldValue.serverTimestamp() });
    }
    // The code may already belong to another challenge.
    if (codeRef && code?.get("challengeId") === challengeId) tx.delete(codeRef);
  });
}

export interface StatusFields {
  status?: unknown;
  inviteCode?: string | null;
}

/** Invites and badges have nothing to do with each other, so neither waits for the other to work. */
export async function handleStatusChange(
  db: Firestore,
  id: string,
  before: StatusFields,
  after: StatusFields,
  { close = closeInvites, award = awardChallengeBadges } = {},
): Promise<void> {
  await runAll("status change", [
    ...(closesInvites(before.status, after.status) ? [() => close(db, id, before.inviteCode ?? null)] : []),
    ...(before.status === "active" && after.status === "completed" ? [() => award(db, id)] : []),
  ]);
}

export const onChallengeStatusChange = onDocumentUpdated(
  { document: "challenges/{challengeId}", region: REGION, retry: true },
  async (event) => {
    if (!event.data) return;
    const { before, after } = event.data;
    await handleStatusChange(getFirestore(), event.params.challengeId, before.data(), after.data());
  },
);
