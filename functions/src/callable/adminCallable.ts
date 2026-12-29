import { FunctionsErrorCode, HttpsError } from "firebase-functions/v2/https";
import { AuthContext } from "../data/accounts";
import { isId } from "../domain/challengeSettings";
import { ModerationError, ModerationErrorCode } from "../domain/moderationError";
import { inputOf } from "./challengeCallable";

/** The message is what the app looks at; the status only has to be sensible. */
const STATUS: Record<ModerationErrorCode, FunctionsErrorCode> = {
  "not-allowed": "permission-denied",
  "target-not-found": "not-found",
  "content-changed": "aborted",
  "target-is-admin": "failed-precondition",
  "state-changed": "failed-precondition",
  "invalid-content": "invalid-argument",
};

/** Takes the current time and what it writes to, so that tests can replace them. */
export type AdminHandler<B, T> = (backend: B, auth: AuthContext | undefined, data: unknown, now: number) => Promise<T>;

/** Reports rule violations as HttpsErrors with a stable message (modules/admin §11). */
export function adminHandler<B, T>(handler: AdminHandler<B, T>): AdminHandler<B, T> {
  return async (backend, auth, data, now) => {
    try {
      return await handler(backend, auth, data, now);
    } catch (error) {
      if (!(error instanceof ModerationError)) throw error;
      throw new HttpsError(STATUS[error.code], error.code, error.details);
    }
  };
}

/** An ID the app made up or read somewhere. */
export function idIn(data: unknown, field: string): string {
  const value = inputOf(data)[field];
  if (!isId(value)) throw new ModerationError("invalid-content", { field });
  return value;
}

export function oneOf<T extends string>(data: unknown, field: string, values: readonly T[]): T {
  const value = inputOf(data)[field];
  if (!values.includes(value as T)) throw new ModerationError("invalid-content", { field });
  return value as T;
}
