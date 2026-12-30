/**
 * Which records call for which notification (modules/notifications BR-11…18).
 * Each function brings the notifications of one subject in line with what is
 * stored now, so it can run late, twice, or next to itself.
 */
import { DocumentSnapshot, Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import {
  badgeNotificationId,
  challengeNotificationId,
  commentNotificationId,
  decisionNotificationId,
  decisionType,
  FriendNotification,
  friendNotificationId,
  inviteNotificationId,
  MemberNotification,
  penaltyNotificationId,
  reportNotificationId,
  warningNotificationId,
} from "../domain/notification";
import {
  challengePath,
  checkInPath,
  commentPath,
  dayKeyOfCheckIn,
  friendshipPath,
  invitePath,
  moderationActionPath,
  participantPath,
  penaltyPath,
  reportPath,
  reviewPath,
  userBadgePath,
} from "../paths";
import { isBlockedBetween } from "./accounts";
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

/** The title for the text, or `null` if `uid` is not an active member (any more) (BR-06). */
async function titleForMember(tx: Transaction, db: Firestore, challengeId: string, uid: string): Promise<string | null> {
  const [challenge, record] = await tx.getAll(db.doc(challengePath(challengeId)), db.doc(participantPath(challengeId, uid)));
  return isActive(record) ? challenge.get("title") : null;
}

// ---- The review queue (BR-14) -----------------------------------------------

/** What waits for the moderator; the other open status waits for the player. */
export const QUEUE_STATUSES = ["pending_review", "appealed"];

/** Counted anew each time, and in the transaction: the last one to run has seen everything. */
export async function syncReviewQueue(db: Firestore, challengeId: string): Promise<void> {
  const ref = db.doc(challengePath(challengeId));
  // Whoever accepts later has the queue looked at again.
  const { moderatorId: uid, moderatorAccepted } = (await ref.get()).data() ?? {};
  if (moderatorAccepted !== true) return;
  await syncNotification(db, challengeNotificationId("review_pending", challengeId, uid), async (tx) => {
    const challenge = await tx.get(ref);
    if (challenge.get("moderatorId") !== uid || challenge.get("moderatorAccepted") !== true) return null;
    const queue = await tx.get(
      db
        .collection("dailyCheckIns")
        .where("challengeId", "==", challengeId)
        .where("status", "in", QUEUE_STATUSES)
        .orderBy("statusDeadline")
        .select("userId", "statusDeadline"),
    );
    // Nobody reviews their own (checkins-review BR-09).
    const waiting = queue.docs.filter((d) => d.get("userId") !== uid);
    if (waiting.length === 0) return null;
    const latest = waiting[waiting.length - 1].get("statusDeadline") as Timestamp;
    return {
      userId: uid,
      type: "review_pending",
      challengeId,
      source: String(latest.toMillis()),
      params: { challengeTitle: challenge.get("title"), count: waiting.length },
    };
  });
}

// ---- Decisions (BR-15) ------------------------------------------------------

export const syncDecision = (db: Firestore, checkInId: string): Promise<void> =>
  syncNotification(db, decisionNotificationId(checkInId), async (tx) => {
    const checkIn = await tx.get(db.doc(checkInPath(checkInId)));
    const reviewId = checkIn.get("lastReviewId") as string | null | undefined;
    if (!reviewId) return null;
    // Not from the status: that does not tell who decided, nor what an appeal was about.
    const decision = (await tx.get(db.doc(reviewPath(reviewId)))).get("decision");
    const type = decisionType(decision, checkIn.get("status"));
    if (type === null) return null;
    const { challengeId, userId, dayKey } = checkIn.data() as Record<"challengeId" | "userId" | "dayKey", string>;
    const challengeTitle = await titleForMember(tx, db, challengeId, userId);
    if (challengeTitle === null) return "leave";
    return { userId, type, challengeId, checkInId, source: reviewId, params: { challengeTitle, dayKey, decision } };
  });

// ---- Penalties (BR-16) ------------------------------------------------------

export const syncPenalty = (db: Firestore, penaltyId: string): Promise<void> =>
  syncNotification(db, penaltyNotificationId(penaltyId), async (tx) => {
    const penalty = await tx.get(db.doc(penaltyPath(penaltyId)));
    if (!penalty.exists) return null;
    const { challengeId, userId } = penalty.data() as { challengeId: string; userId: string };
    const challengeTitle = await titleForMember(tx, db, challengeId, userId);
    if (challengeTitle === null) return "leave";
    const isWaived = penalty.get("status") === "waived";
    return {
      userId,
      type: isWaived ? "penalty_waived" : "penalty_created",
      challengeId,
      source: isWaived ? "waived" : "created",
      params: {
        challengeTitle,
        dayKey: dayKeyOfCheckIn(penaltyId),
        points: penalty.get("points"),
        hasTask: penalty.get("type") !== "points",
      },
    };
  });

// ---- Comments (BR-17) -------------------------------------------------------

export const syncComment = (db: Firestore, commentId: string): Promise<void> =>
  syncNotification(db, commentNotificationId(commentId), async (tx) => {
    const comment = await tx.get(db.doc(commentPath(commentId)));
    if (comment.get("status") !== "visible") return null;
    const { challengeId, checkInId, authorId } = comment.data() as Record<"challengeId" | "checkInId" | "authorId", string>;
    const userId = (await tx.get(db.doc(checkInPath(checkInId)))).get("userId") as string | undefined;
    if (userId === undefined || userId === authorId) return null;
    const challengeTitle = await titleForMember(tx, db, challengeId, userId);
    // The comment itself stays visible (badges-comments BR-06), so an earlier row does too.
    if (challengeTitle === null || (await isBlockedBetween(tx, db, userId, authorId))) return "leave";
    return { userId, type: "comment", actorId: authorId, challengeId, checkInId, source: null, params: { challengeTitle } };
  });

// ---- Badges -----------------------------------------------------------------

export const syncBadge = (db: Firestore, userBadgeId: string): Promise<void> =>
  syncNotification(db, badgeNotificationId(userBadgeId), async (tx) => {
    const badge = await tx.get(db.doc(userBadgePath(userBadgeId)));
    if (!badge.exists) return null;
    const { name, icon } = badge.get("badgeSnapshot") as { name: unknown; icon: unknown };
    return { userId: badge.get("userId"), type: "badge_awarded", source: null, params: { badgeName: name, icon } };
  });

// ---- Admins (BR-22). Never says which one it was. ---------------------------

export const syncWarning = (db: Firestore, actionId: string): Promise<void> =>
  syncNotification(db, warningNotificationId(actionId), async (tx) => {
    const action = await tx.get(db.doc(moderationActionPath(actionId)));
    if (action.get("account") !== "warn") return null;
    return { userId: action.get("subjectId"), type: "warning", source: null, params: { reason: action.get("reason") } };
  });

export const syncReport = (db: Firestore, reportId: string): Promise<void> =>
  syncNotification(db, reportNotificationId(reportId), async (tx) => {
    const report = await tx.get(db.doc(reportPath(reportId)));
    // Without `resolvedBy` it was closed because the account is gone.
    const reporterId = report.get("reporterId") as string | null | undefined;
    if (!reporterId || !report.get("resolvedBy")) return null;
    return { userId: reporterId, type: "report_reviewed", source: null, params: {} };
  });
