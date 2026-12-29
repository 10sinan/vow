/**
 * What a notification is called, which decision it reports and when it counts
 * as new (modules/notifications §4–6). Pure functions: reading and writing is
 * up to data/notificationStore.ts.
 */
import { CheckInStatus, Decision } from "./checkIn";

export type FriendNotification = "friend_request" | "friend_accepted";
export type InviteNotification = "challenge_invite" | "moderator_invite";
export type DecisionNotification = "checkin_approved" | "checkin_rejected" | "more_proof_requested";
export type MemberNotification = "challenge_started" | "challenge_ended" | "challenge_cancelled" | "terms_changed";
export type NotificationType =
  | FriendNotification
  | InviteNotification
  | MemberNotification
  | "review_pending"
  | DecisionNotification
  | "penalty_created"
  | "penalty_waived"
  | "comment"
  | "badge_awarded"
  | "warning"
  | "report_reviewed";

const DAY_MS = 86_400_000;
/** BR-09. */
export const RETENTION_MS = 90 * DAY_MS;

// ---- IDs (§5): one per subject and recipient (BR-01) ------------------------

export const friendNotificationId = (type: FriendNotification, uid: string, otherId: string) => `${type}_${uid}_${otherId}`;
export const inviteNotificationId = (challengeId: string, uid: string) => `invite_${challengeId}_${uid}`;
export const challengeNotificationId = (type: MemberNotification | "review_pending", challengeId: string, uid: string) =>
  `${type}_${challengeId}_${uid}`;
export const decisionNotificationId = (checkInId: string) => `decision_${checkInId}`;
export const penaltyNotificationId = (penaltyId: string) => `penalty_${penaltyId}`;
export const commentNotificationId = (commentId: string) => `comment_${commentId}`;
export const badgeNotificationId = (userBadgeId: string) => `badge_${userBadgeId}`;
/** Of admins (modules/admin §10). */
export const warningNotificationId = (actionId: string) => `warning_${actionId}`;
export const reportNotificationId = (reportId: string) => `report_${reportId}`;

// ---- Decisions (BR-15) ------------------------------------------------------

const DECISION_TYPE: Record<Decision, DecisionNotification | null> = {
  approve: "checkin_approved",
  appeal_approve: "checkin_approved",
  auto_approve: "checkin_approved",
  reject: "checkin_rejected",
  appeal_reject: "checkin_rejected",
  auto_reject: "checkin_rejected",
  remove: "checkin_rejected",
  request_more_proof: "more_proof_requested",
  appeal: null,
};

/**
 * What the last decision on a check-in is reported as. `status` only matters
 * for more proof, which is no longer asked for once it has arrived; an appeal
 * leaves the rejection as it is.
 */
export function decisionType(decision: Decision | undefined, status: CheckInStatus): DecisionNotification | null {
  if (decision === "request_more_proof" && status !== "needs_more_proof") return null;
  return (decision && DECISION_TYPE[decision]) ?? null;
}

// ---- Renewing (§6) ----------------------------------------------------------

export interface NotificationState {
  type: NotificationType;
  /** What the notification belongs to; the same again is not news (BR-02). */
  source: string | null;
  params: Record<string, unknown>;
}

/** For the queue, `source` is the latest deadline that was seen, in milliseconds. */
export const latestSource = (a: string | null, b: string | null): string => String(Math.max(Number(a), Number(b)));

/**
 * `renew`: unread again, and on top. `count`: some of the queue was decided,
 * which is no news (BR-14).
 *
 * New work starts a later deadline. It also raises the count, which is looked
 * at as well: of two check-ins sent at the same moment, the one with the
 * earlier deadline may be stored last.
 */
export function refreshOf(stored: NotificationState, next: NotificationState): "renew" | "count" | "keep" {
  if (next.type !== "review_pending") return stored.source === next.source ? "keep" : "renew";
  const [before, after] = [Number(stored.params.count), Number(next.params.count)];
  if (Number(next.source) > Number(stored.source) || after > before) return "renew";
  return after === before ? "keep" : "count";
}
