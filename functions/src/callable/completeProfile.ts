import { FieldValue, Firestore, getFirestore } from "firebase-admin/firestore";
import { CallableRequest, HttpsError, onCall } from "firebase-functions/v2/https";
import { isEmulator, REGION } from "../config";
import { isValidDisplayName, isValidTimezone } from "../domain/profile";
import { isValidUsername, normalizeUsername } from "../domain/username";
import { userPath, usernamePath } from "../paths";

export interface CompleteProfileInput {
  username: string;
  displayName: string;
  timezone: string;
}

/** Stable messages the app maps on (see UserRepositoryImpl). */
export const ERR_EMAIL_NOT_VERIFIED = "email-not-verified";
export const ERR_PROFILE_COMPLETED = "profile-already-completed";

type AuthContext = Pick<NonNullable<CallableRequest["auth"]>, "uid" | "token">;

/**
 * BR-04: claims `usernames/{username}` and fills in the profile in a single
 * transaction. The username can be set only once.
 */
export async function completeProfileHandler(
  db: Firestore,
  auth: AuthContext | undefined,
  data: unknown,
): Promise<{ username: string }> {
  if (!auth) throw new HttpsError("unauthenticated", "sign-in-required");
  if (auth.token.email_verified !== true) {
    throw new HttpsError("failed-precondition", ERR_EMAIL_NOT_VERIFIED);
  }

  const input = (data ?? {}) as Partial<Record<keyof CompleteProfileInput, unknown>>;
  const username = typeof input.username === "string" ? normalizeUsername(input.username) : null;
  if (!isValidUsername(username)) {
    throw new HttpsError("invalid-argument", "invalid-username");
  }
  if (!isValidDisplayName(input.displayName)) {
    throw new HttpsError("invalid-argument", "invalid-display-name");
  }
  if (!isValidTimezone(input.timezone)) {
    throw new HttpsError("invalid-argument", "invalid-timezone");
  }
  const displayName = input.displayName.trim();
  const timezone = input.timezone;

  const userRef = db.doc(userPath(auth.uid));
  const nameRef = db.doc(usernamePath(username));
  await db.runTransaction(async (tx) => {
    const [user, name] = await Promise.all([tx.get(userRef), tx.get(nameRef)]);
    if (!user.exists) throw new HttpsError("not-found", "user-not-found");
    if (user.get("status") !== "active") {
      throw new HttpsError("permission-denied", "account-blocked");
    }
    if (user.get("username") != null) {
      throw new HttpsError("failed-precondition", ERR_PROFILE_COMPLETED);
    }
    if (name.exists) throw new HttpsError("already-exists", "username-taken");

    const now = FieldValue.serverTimestamp();
    tx.create(nameRef, { uid: auth.uid, createdAt: now });
    tx.update(userRef, { username, displayName, timezone, updatedAt: now });
  });
  return { username };
}

export const completeProfile = onCall(
  // The emulator has no App Check tokens (the app skips App Check there).
  { region: REGION, enforceAppCheck: !isEmulator },
  (request) => completeProfileHandler(getFirestore(), request.auth, request.data),
);
