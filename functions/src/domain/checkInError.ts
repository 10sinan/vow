/** Stable names the app maps to messages (modules/checkins-review §11). */
export type CheckInErrorCode =
  | "window-closed"
  | "day-changed"
  | "challenge-not-active"
  | "already-submitted"
  | "week-complete"
  | "photo-missing"
  | "camera-required"
  | "note-required"
  | "invalid-content"
  | "check-in-not-found"
  | "check-in-changed"
  | "check-in-closed"
  | "deadline-passed"
  | "penalty-not-found"
  | "penalty-closed"
  | "not-allowed";

/** Which photo or input the error is about. */
export interface CheckInErrorDetails {
  mediaId?: string;
  field?: string;
}

/** A business rule said no. Callables turn it into an HttpsError. */
export class CheckInError extends Error {
  constructor(
    readonly code: CheckInErrorCode,
    readonly details: CheckInErrorDetails = {},
  ) {
    super(code);
  }
}
