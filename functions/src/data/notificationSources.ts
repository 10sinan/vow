/**
 * Which records call for which notification (modules/notifications BR-11…18).
 * Each function brings the notifications of one subject in line with what is
 * stored now, so it can run late, twice, or next to itself.
 */
import { DocumentSnapshot, Firestore, Transaction } from "firebase-admin/firestore";
import {
  challengeNotificationId,
  FriendNotification,
  friendNotificationId,
  inviteNotificationId,
  MemberNotification,
} from "../domain/notification";
import { challengePath, friendshipPath, invitePath, participantPath } from "../paths";
import { syncNotification, Wanted } from "./notificationStore";
import { runAll } from "./runAll";

const isActive = (record: DocumentSnapshot): boolean => record.get("status") === "active";

// ---- Friends (BR-12) --------------------------------------------------------

/** Both directions: whoever asked before may be the one who is asked now. */
export async function syncFriendship(db: Firestore, a: string, b: string): Promise<void> {
  const sync = (type: FriendNotification, uid: string, otherId: string) =>
    syncNotification(db, friendNotificationId(type, uid, otherId), async (tx) => {
      const friendship = await tx.get(db.doc(friendshipPath(uid, otherId)));
      const [status, recipient] = type === "friend_request" ? ["pending", "addresseeId"] : ["accepted", "requesterId"];
      if (friendship.get("status") !== status || friendship.get(recipient) !== uid) return null;
      return { userId: uid, type, actorId: otherId, source: null, params: {} };
    });
  await runAll(
    "friendship",
    (["friend_request", "friend_accepted"] as const).flatMap((type) => [() => sync(type, a, b), () => sync(type, b, a)]),
  );
}

// ---- Invites (BR-13) --------------------------------------------------------

export const syncInvite = (db: Firestore, challengeId: string, uid: string): Promise<void> =>
  syncNotification(db, inviteNotificationId(challengeId, uid), async (tx) => {
    const invite = await tx.get(db.doc(invitePath(challengeId, uid)));
    if (invite.get("status") !== "pending") return null;
    const role = invite.get("role") as "player" | "moderator";
    return {
      userId: uid,
      type: role === "moderator" ? "moderator_invite" : "challenge_invite",
      actorId: invite.get("inviterId"),
      challengeId,
      source: role,
      params: { challengeTitle: invite.get("challengeSnapshot.title") },
    };
  });

// ---- Challenges (BR-11, BR-18) ----------------------------------------------

/** Where the news still holds: a late trigger may find the challenge further on. */
const HOLDS_IN: Record<MemberNotification, readonly string[]> = {
  challenge_started: ["active", "frozen", "completed"],
  challenge_ended: ["completed"],
  challenge_cancelled: ["cancelled"],
  terms_changed: ["pending"],
};

async function memberNews(
  tx: Transaction,
  db: Firestore,
  challengeId: string,
  type: MemberNotification,
  uid: string,
): Promise<Wanted> {
  const [challenge, record] = await tx.getAll(db.doc(challengePath(challengeId)), db.doc(participantPath(challengeId, uid)));
  // None of these is ever taken back, so what is there stays.
  if (!HOLDS_IN[type].includes(challenge.get("status")) || !isActive(record)) return "leave";
  const isOwner = challenge.get("ownerId") === uid;
  const news = { userId: uid, type, challengeId, source: null, params: { challengeTitle: challenge.get("title") } };

  if (type === "challenge_cancelled") {
    // Only the owner cancels without a reason, and knows about it (BR-05).
    const cancelReason = (challenge.get("cancelReason") as string | undefined) ?? null;
    if (cancelReason === null) return isOwner ? "leave" : news;
    return { ...news, params: { ...news.params, cancelReason } };
  }
  if (type === "terms_changed") {
    const termsVersion = challenge.get("termsVersion") as number;
    if (isOwner || (record.get("acceptedTermsVersion") ?? 0) >= termsVersion) return "leave";
    // A moderator who is asked again gets the invite instead (BR-18).
    const invite = await tx.get(db.doc(invitePath(challengeId, uid)));
    if (invite.get("role") === "moderator" && invite.get("status") === "pending") return "leave";
    return { ...news, source: String(termsVersion) };
  }
  return news;
}

/** One transaction per member, so a challenge with many of them does not get in its own way. */
export async function syncMemberNews(db: Firestore, challengeId: string, type: MemberNotification): Promise<void> {
  const members = await db
    .collection("challengeParticipants")
    .where("challengeId", "==", challengeId)
    .where("status", "==", "active")
    .select("userId")
    .get();
  await runAll(
    type,
    members.docs.map((d) => () => {
      const uid = d.get("userId") as string;
      return syncNotification(db, challengeNotificationId(type, challengeId, uid), (tx) =>
        memberNews(tx, db, challengeId, type, uid),
      );
    }),
  );
}
