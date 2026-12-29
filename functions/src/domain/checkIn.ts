/**
 * Who may do what with a check-in, and what follows (modules/checkins-review
 * §4, §6). Pure functions: reading and writing is up to data/checkInStore.ts.
 * The app has the same rules in features/checkins/domain; the cases in
 * test/fixtures/check_in_*.json are run by both.
 */
import { addDays, dayCount, dayKeyOf, minuteOfDay } from "./calendar";
import { Frequency } from "./challengeSettings";
import { CheckInError } from "./checkInError";

export type CheckInStatus =
  | "pending_review"
  | "needs_more_proof"
  | "approved"
  | "auto_approved"
  | "rejected"
  | "appealed"
  | "missed";

export interface CheckIn {
  challengeId: string;
  userId: string;
  dayKey: string;
  note: string | null;
  mediaIds: readonly string[];
  status: CheckInStatus;
  /** When the current step ends; `null` once the result is final (BR-13). */
  deadlineMs: number | null;
  /** Changes with the content, so a decision applies to what was seen (BR-11). */
  revision: string;
  extraProofUsed: boolean;
  appealUsed: boolean;
  appealReason: string | null;
  lastReviewId: string | null;
}

export interface CheckInChallenge {
  status: string;
  startMs: number;
  /** Exclusive: the start of the day after the last one. */
  endMs: number;
  timezone: string;
  frequency: Frequency;
  checkInWindow: { startMinute: number; endMinute: number };
  proofRequirements: { minPhotos: number; maxPhotos: number; noteRequired: boolean; cameraOnly: boolean };
  moderatorId: string;
  moderatorAccepted: boolean;
}

export interface Actor {
  uid: string;
  /** Has an active record with the role `player`. */
  isPlayer: boolean;
}

const HOUR_MS = 3_600_000;
export const REVIEW_MS = 48 * HOUR_MS;
export const EXTRA_PROOF_MS = 12 * HOUR_MS;
export const APPEAL_MS = 24 * HOUR_MS;
export const MAX_NEW_PHOTOS = 3;

// ---- Time -------------------------------------------------------------------

/** BR-02: the last minute belongs to the window. */
export function isWindowOpen(c: Pick<CheckInChallenge, "checkInWindow" | "timezone">, now: number): boolean {
  const minute = minuteOfDay(now, c.timezone);
  return c.checkInWindow.startMinute <= minute && minute <= c.checkInWindow.endMinute;
}

/** The first and last day of the week `dayKey` is in; weeks count from the first day (BR-05). */
export function weekOf(firstDay: string, dayKey: string): { first: string; last: string } {
  const first = addDays(firstDay, Math.floor((dayCount(firstDay, dayKey) - 1) / 7) * 7);
  return { first, last: addDays(first, 6) };
}

/** Whether these check-ins of a week leave no room for another (BR-05). */
export const isWeekComplete = (frequency: Frequency, statuses: readonly CheckInStatus[]): boolean =>
  frequency.type === "weekly" &&
  statuses.filter((s) => s !== "rejected" && s !== "missed").length >= frequency.timesPerWeek;

// ---- Actions (§6.2) ---------------------------------------------------------

function requireActive(c: CheckInChallenge): void {
  if (c.status !== "active") throw new CheckInError("challenge-not-active");
}

function requireOwnCheckIn(c: CheckInChallenge, checkIn: CheckIn, me: Actor): void {
  if (checkIn.userId !== me.uid || !me.isPlayer) throw new CheckInError("not-allowed");
  requireActive(c);
}

function requireBeforeDeadline(checkIn: CheckIn, now: number): void {
  if (checkIn.deadlineMs !== null && now >= checkIn.deadlineMs) throw new CheckInError("deadline-passed");
}

/** BR-01, BR-02. `dayKey` is the day the player thinks it is. */
export function requireCanSubmit(c: CheckInChallenge, me: Actor, dayKey: string, now: number): void {
  if (!me.isPlayer) throw new CheckInError("not-allowed");
  requireActive(c);
  if (now < c.startMs || now >= c.endMs) throw new CheckInError("challenge-not-active");
  if (dayKeyOf(now, c.timezone) !== dayKey) throw new CheckInError("day-changed");
  if (!isWindowOpen(c, now)) throw new CheckInError("window-closed");
}

/** BR-07: only while nobody has decided anything and today's window is open. */
export function requireCanEdit(c: CheckInChallenge, checkIn: CheckIn, me: Actor, revision: string, now: number): void {
  requireOwnCheckIn(c, checkIn, me);
  if (checkIn.status !== "pending_review" || checkIn.lastReviewId !== null) throw new CheckInError("check-in-closed");
  if (checkIn.revision !== revision) throw new CheckInError("check-in-changed");
  if (dayKeyOf(now, c.timezone) !== checkIn.dayKey || !isWindowOpen(c, now)) throw new CheckInError("window-closed");
}

/** BR-12: the window does not matter here. */
export function requireCanAddProof(c: CheckInChallenge, checkIn: CheckIn, me: Actor, now: number): void {
  requireOwnCheckIn(c, checkIn, me);
  if (checkIn.status !== "needs_more_proof") throw new CheckInError("check-in-closed");
  requireBeforeDeadline(checkIn, now);
}

/** BR-14. */
export function requireCanAppeal(c: CheckInChallenge, checkIn: CheckIn, me: Actor, now: number): void {
  requireOwnCheckIn(c, checkIn, me);
  if (checkIn.status !== "rejected" || checkIn.appealUsed) throw new CheckInError("check-in-closed");
  // A rejection without a deadline is final (leaderboard-penalties BR-07).
  if (checkIn.deadlineMs === null) throw new CheckInError("deadline-passed");
  requireBeforeDeadline(checkIn, now);
}

/** BR-09…11. */
export function requireCanReview(
  c: CheckInChallenge,
  checkIn: CheckIn,
  me: Actor,
  decision: ModeratorDecision,
  revision: string,
  now: number,
): void {
  if (c.moderatorId !== me.uid || !c.moderatorAccepted || checkIn.userId === me.uid) {
    throw new CheckInError("not-allowed");
  }
  requireActive(c);
  if (checkIn.status !== FROM[decision]) throw new CheckInError("check-in-closed");
  if (decision === "request_more_proof" && checkIn.extraProofUsed) throw new CheckInError("check-in-closed");
  if (checkIn.revision !== revision) throw new CheckInError("check-in-changed");
  requireBeforeDeadline(checkIn, now);
}

// ---- Decisions --------------------------------------------------------------

export const MODERATOR_DECISIONS = [
  "approve",
  "reject",
  "request_more_proof",
  "appeal_approve",
  "appeal_reject",
] as const;
export type ModeratorDecision = (typeof MODERATOR_DECISIONS)[number];
/** Everything that is recorded in `checkInReviews`. */
export type Decision = ModeratorDecision | "auto_approve" | "auto_reject" | "appeal" | "remove";

const FROM: Record<ModeratorDecision, CheckInStatus> = {
  approve: "pending_review",
  reject: "pending_review",
  request_more_proof: "pending_review",
  appeal_approve: "appealed",
  appeal_reject: "appealed",
};

/** Where a decision leads and how long the next step may take (§6.1, BR-13). */
const OUTCOME: Record<Decision, { status: CheckInStatus; ms: number | null }> = {
  approve: { status: "approved", ms: null },
  reject: { status: "rejected", ms: APPEAL_MS },
  request_more_proof: { status: "needs_more_proof", ms: EXTRA_PROOF_MS },
  appeal: { status: "appealed", ms: REVIEW_MS },
  appeal_approve: { status: "approved", ms: null },
  appeal_reject: { status: "rejected", ms: null },
  auto_approve: { status: "auto_approved", ms: null },
  auto_reject: { status: "rejected", ms: APPEAL_MS },
  // By an admin (modules/admin BR-13). Without a deadline there is no appeal.
  remove: { status: "rejected", ms: null },
};

export function outcomeOf(decision: Decision, now: number): { status: CheckInStatus; deadlineMs: number | null } {
  const { status, ms } = OUTCOME[decision];
  return { status, deadlineMs: ms === null ? null : now + ms };
}

/** The statuses that end by themselves, and how (BR-13). */
export const EXPIRES: Partial<Record<CheckInStatus, "auto_approve" | "auto_reject">> = {
  pending_review: "auto_approve",
  needs_more_proof: "auto_reject",
  appealed: "auto_approve",
};
export const OPEN_STATUSES = Object.keys(EXPIRES) as CheckInStatus[];

// ---- Content ----------------------------------------------------------------

export interface NewPhoto {
  mediaId: string;
  width: number;
  height: number;
  source: "camera" | "gallery";
  capturedAtMs: number | null;
}

/** BR-04, for the photos and note a check-in would have. */
export function requireValidContent(
  c: Pick<CheckInChallenge, "proofRequirements">,
  content: { note: string | null; mediaIds: readonly string[]; added: readonly NewPhoto[] },
): void {
  const { minPhotos, maxPhotos, noteRequired } = c.proofRequirements;
  if (content.mediaIds.length < minPhotos || content.mediaIds.length > maxPhotos) {
    throw new CheckInError("invalid-content", { field: "photos" });
  }
  requireSource(c, content.added);
  if (noteRequired && content.note === null) throw new CheckInError("note-required");
}

export function requireSource(c: Pick<CheckInChallenge, "proofRequirements">, added: readonly NewPhoto[]): void {
  const other = c.proofRequirements.cameraOnly && added.find((photo) => photo.source !== "camera");
  if (other) throw new CheckInError("camera-required", { mediaId: other.mediaId });
}
