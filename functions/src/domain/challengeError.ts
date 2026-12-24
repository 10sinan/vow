/** Stable names the app maps to messages (modules/challenges §11). */
export type ChallengeErrorCode =
  | "invalid-code"
  | "challenge-full"
  | "challenge-not-open"
  | "already-member"
  | "removed-from-challenge"
  | "use-moderator-invite"
  | "invite-not-found"
  | "terms-changed"
  | "not-friends"
  | "invite-declined"
  | "invite-limit"
  | "invalid-dates"
  | "invalid-settings"
  | "category-inactive"
  | "moderator-unavailable"
  | "not-allowed";

/** What the error is about: a setting, a person or the challenge to open. */
export interface ChallengeErrorDetails {
  field?: string;
  userId?: string;
  challengeId?: string;
}

/** A business rule said no. Callables turn it into an HttpsError. */
export class ChallengeError extends Error {
  constructor(
    readonly code: ChallengeErrorCode,
    readonly details: ChallengeErrorDetails = {},
  ) {
    super(code);
  }
}
