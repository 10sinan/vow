/** Stable names the app maps to messages (modules/admin §11). */
export type ModerationErrorCode =
  | "not-allowed"
  | "target-not-found"
  | "content-changed"
  | "target-is-admin"
  | "state-changed"
  | "invalid-content";

/** A business rule said no. Callables turn it into an HttpsError. */
export class ModerationError extends Error {
  constructor(
    readonly code: ModerationErrorCode,
    /** Which input the error is about. */
    readonly details: { field?: string } = {},
  ) {
    super(code);
  }
}
