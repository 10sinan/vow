import { Firestore, getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { FunctionsErrorCode, HttpsError, onCall } from "firebase-functions/v2/https";
import { isEmulator, REGION } from "../config";
import { AuthContext } from "../data/accounts";
import { BucketSource } from "../data/proofFiles";
import { MAX_NEW_PHOTOS, NewPhoto } from "../domain/checkIn";
import { CheckInError, CheckInErrorCode } from "../domain/checkInError";
import { inputOf } from "./challengeCallable";

/** The message is what the app looks at; the status only has to be sensible. */
const STATUS: Record<CheckInErrorCode, FunctionsErrorCode> = {
  "window-closed": "failed-precondition",
  "day-changed": "failed-precondition",
  "challenge-not-active": "failed-precondition",
  "already-submitted": "already-exists",
  "week-complete": "failed-precondition",
  "photo-missing": "failed-precondition",
  "camera-required": "invalid-argument",
  "note-required": "invalid-argument",
  "invalid-content": "invalid-argument",
  "check-in-not-found": "not-found",
  "check-in-changed": "aborted",
  "check-in-closed": "failed-precondition",
  "deadline-passed": "failed-precondition",
  "penalty-not-found": "not-found",
  "penalty-closed": "failed-precondition",
  "not-allowed": "permission-denied",
};

export interface Backend {
  db: Firestore;
  bucket: BucketSource;
}

/** Takes the current time and the bucket, so that tests can replace them. */
export type CheckInHandler<T> = (
  backend: Backend,
  auth: AuthContext | undefined,
  data: unknown,
  now: number,
) => Promise<T>;

/** Reports rule violations as HttpsErrors with a stable message (§11). */
export function checkInHandler<T>(handler: CheckInHandler<T>): CheckInHandler<T> {
  return async (backend, auth, data, now) => {
    try {
      return await handler(backend, auth, data, now);
    } catch (error) {
      if (!(error instanceof CheckInError)) throw error;
      throw new HttpsError(STATUS[error.code], error.code, error.details);
    }
  };
}

export const checkInCallable = <T>(handler: CheckInHandler<T>) =>
  onCall({ region: REGION, enforceAppCheck: !isEmulator }, (request) =>
    // The window is measured when the request arrives, not when it is done (BR-02).
    handler({ db: getFirestore(), bucket: () => getStorage().bucket() }, request.auth, request.data, Date.now()),
  );

// ---- Input ------------------------------------------------------------------

const invalid = (field: string) => new CheckInError("invalid-content", { field });

const MAX_TEXT = 500;
/** Random enough that nobody guesses it, and safe as a file name. */
const MEDIA_ID = /^[A-Za-z0-9_-]{16,64}$/;

/** Trimmed; blank counts as nothing. */
function textFrom(data: unknown, field: string): string | null {
  const value = inputOf(data)[field] ?? null;
  if (value === null) return null;
  if (typeof value !== "string" || value.trim().length > MAX_TEXT) throw invalid(field);
  return value.trim() || null;
}

export const noteFrom = (data: unknown): string | null => textFrom(data, "note");

export function reasonFrom(data: unknown, required: boolean): string | null {
  const reason = textFrom(data, "reason");
  if (required && (reason === null || reason.length < 10)) throw invalid("reason");
  return reason;
}

export function revisionFrom(data: unknown): string {
  const value = inputOf(data).revision;
  if (typeof value !== "string" || value === "") throw invalid("revision");
  return value;
}

const intBetween = (value: unknown, min: number, max: number): value is number =>
  typeof value === "number" && Number.isInteger(value) && value >= min && value <= max;

/** Year 9999, the end of what a Firestore timestamp can hold. */
const MAX_MS = 253_402_300_799_999;

function photoFrom(value: unknown): NewPhoto {
  const { mediaId, width, height, source, capturedAt } = inputOf(value);
  if (
    typeof mediaId !== "string" ||
    !intBetween(width, 1, 20_000) ||
    !intBetween(height, 1, 20_000) ||
    (source !== "camera" && source !== "gallery") ||
    (capturedAt != null && !intBetween(capturedAt, 0, MAX_MS))
  ) {
    throw invalid("photos");
  }
  // Only the camera knows when a photo was taken (BR-06).
  return { mediaId, width, height, source, capturedAtMs: source === "camera" ? (capturedAt ?? null) : null };
}

export interface PhotoInput {
  /** All photos in order. */
  mediaIds: string[];
  /** Those that come with their data, i.e. are not part of the check-in yet. */
  added: NewPhoto[];
}

/** 1 to 3 different photos. With `keep`, one may be named by its ID alone. */
export function photosFrom(data: unknown, options: { keep: boolean }): PhotoInput {
  const value = inputOf(data).photos;
  if (!Array.isArray(value) || value.length < 1 || value.length > MAX_NEW_PHOTOS) throw invalid("photos");
  const mediaIds = value.map((item) => {
    const id = inputOf(item).mediaId;
    if (typeof id !== "string" || !MEDIA_ID.test(id)) throw invalid("photos");
    return id;
  });
  if (new Set(mediaIds).size !== mediaIds.length) throw invalid("photos");
  const isKept = (item: unknown) => options.keep && inputOf(item).source === undefined;
  return { mediaIds, added: value.filter((item) => !isKept(item)).map(photoFrom) };
}
