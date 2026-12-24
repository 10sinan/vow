import { Firestore, getFirestore } from "firebase-admin/firestore";
import { FunctionsErrorCode, HttpsError, onCall } from "firebase-functions/v2/https";
import { isEmulator, REGION } from "../config";
import { AuthContext } from "../data/accounts";
import { ChallengeError, ChallengeErrorCode } from "../domain/challengeError";
import { isId } from "../domain/challengeSettings";
import { Role } from "../domain/membership";

/** The message is what the app looks at; the status only has to be sensible. */
const STATUS: Record<ChallengeErrorCode, FunctionsErrorCode> = {
  "invalid-code": "not-found",
  "invite-not-found": "not-found",
  "already-member": "already-exists",
  "challenge-full": "resource-exhausted",
  "invite-limit": "resource-exhausted",
  "challenge-not-open": "failed-precondition",
  "use-moderator-invite": "failed-precondition",
  "terms-changed": "failed-precondition",
  "invite-declined": "failed-precondition",
  "category-inactive": "failed-precondition",
  "moderator-unavailable": "failed-precondition",
  "not-friends": "failed-precondition",
  "removed-from-challenge": "permission-denied",
  "not-allowed": "permission-denied",
  "invalid-dates": "invalid-argument",
  "invalid-settings": "invalid-argument",
};

/** Takes the current time, so that tests can move the clock. */
export type ChallengeHandler<T> = (
  db: Firestore,
  auth: AuthContext | undefined,
  data: unknown,
  now: number,
) => Promise<T>;

/** Reports rule violations as HttpsErrors with a stable message (§11). */
export function challengeHandler<T>(handler: ChallengeHandler<T>): ChallengeHandler<T> {
  return async (db, auth, data, now) => {
    try {
      return await handler(db, auth, data, now);
    } catch (error) {
      if (!(error instanceof ChallengeError)) throw error;
      throw new HttpsError(STATUS[error.code], error.code, error.details);
    }
  };
}

export const challengeCallable = <T>(handler: ChallengeHandler<T>) =>
  onCall({ region: REGION, enforceAppCheck: !isEmulator }, (request) =>
    handler(getFirestore(), request.auth, request.data, Date.now()),
  );

// ---- Input ------------------------------------------------------------------

const invalid = (message: string) => new HttpsError("invalid-argument", message);

export const inputOf = (data: unknown): Record<string, unknown> =>
  typeof data === "object" && data !== null ? (data as Record<string, unknown>) : {};

export function idFrom(data: unknown, field: string): string {
  const value = inputOf(data)[field];
  if (!isId(value)) throw invalid(`invalid-${field}`);
  return value;
}

/** At most 20 people per call: a challenge has no more seats (§8.4). */
export function inviteeIdsFrom(data: unknown): string[] {
  const value = inputOf(data).inviteeIds;
  if (!Array.isArray(value) || value.length > 20 || !value.every(isId)) throw invalid("invalid-inviteeIds");
  return [...new Set(value)];
}

/** A decline is final for the role (BR-11), so nothing else may count as one. */
export function acceptFrom(data: unknown): boolean {
  const value = inputOf(data).accept;
  if (typeof value !== "boolean") throw invalid("invalid-accept");
  return value;
}

export function roleFrom(data: unknown): Role {
  const value = inputOf(data).role;
  if (value !== "player" && value !== "moderator") throw invalid("invalid-role");
  return value;
}

export function termsVersionFrom(data: unknown): number {
  const value = inputOf(data).termsVersion;
  if (typeof value !== "number" || !Number.isInteger(value)) throw invalid("invalid-termsVersion");
  return value;
}
