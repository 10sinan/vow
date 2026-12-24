import { DocumentSnapshot, Firestore, Transaction } from "firebase-admin/firestore";
import { CallableRequest, HttpsError } from "firebase-functions/v2/https";
import { friendshipPath, userPath } from "../paths";

export type AuthContext = Pick<NonNullable<CallableRequest["auth"]>, "uid" | "token">;

export interface UserSnapshot {
  username: string | null;
  displayName: string;
  photoUrl: string | null;
}

/** What is left of a deleted account; the app shows a localized name (BR-20). */
export const ANONYMOUS: UserSnapshot = { username: null, displayName: "", photoUrl: null };

export const snapshotOf = (user: DocumentSnapshot): UserSnapshot => ({
  username: (user.get("username") as string | null | undefined) ?? null,
  displayName: (user.get("displayName") as string | undefined) ?? "",
  photoUrl: (user.get("photoUrl") as string | null | undefined) ?? null,
});

/** Exists, is neither suspended nor banned, and finished the profile setup. */
export const isUsable = (user: DocumentSnapshot): boolean =>
  user.get("status") === "active" && user.get("username") != null;

/** Everything that can be checked before the transaction. */
export function requireAuth(auth: AuthContext | undefined): string {
  if (!auth) throw new HttpsError("unauthenticated", "sign-in-required");
  if (auth.token.email_verified !== true) throw new HttpsError("failed-precondition", "email-not-verified");
  return auth.uid;
}

/**
 * Reads the caller's account inside the transaction. onUserDelete removes the
 * user document first, so nothing can be written for an account that is going.
 */
export async function requireCaller(tx: Transaction, db: Firestore, uid: string): Promise<UserSnapshot> {
  const user = await tx.get(db.doc(userPath(uid)));
  if (!user.exists) throw new HttpsError("permission-denied", "account-missing");
  if (user.get("status") !== "active") throw new HttpsError("permission-denied", "account-blocked");
  if (user.get("username") == null) throw new HttpsError("failed-precondition", "profile-incomplete");
  return snapshotOf(user);
}

export async function isBlockedBetween(tx: Transaction, db: Firestore, a: string, b: string): Promise<boolean> {
  return a !== b && (await tx.get(db.doc(friendshipPath(a, b)))).get("status") === "blocked";
}

/** Those of `others` who are friends of `uid` and have a usable account (D5). */
export async function usableFriends(
  tx: Transaction,
  db: Firestore,
  uid: string,
  others: readonly string[],
): Promise<Set<string>> {
  if (others.length === 0) return new Set();
  const [users, friendships] = await Promise.all([
    tx.getAll(...others.map((other) => db.doc(userPath(other)))),
    tx.getAll(...others.map((other) => db.doc(friendshipPath(uid, other)))),
  ]);
  return new Set(
    others.filter((other, i) => isUsable(users[i]) && other !== uid && friendships[i].get("status") === "accepted"),
  );
}
