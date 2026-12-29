import { DocumentData, DocumentSnapshot, Firestore, Transaction } from "firebase-admin/firestore";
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

/** The part of a user document others are shown. */
export const profileOf = (user: DocumentData): UserSnapshot => ({
  username: (user.username as string | null | undefined) ?? null,
  displayName: (user.displayName as string | undefined) ?? "",
  photoUrl: (user.photoUrl as string | null | undefined) ?? null,
});

export const snapshotOf = (user: DocumentSnapshot): UserSnapshot => profileOf(user.data() ?? {});

/** Exists, is neither suspended nor banned, and finished the profile setup. */
export const isUsable = (user: DocumentSnapshot): boolean =>
  user.get("status") === "active" && user.get("username") != null;

/** Everything that can be checked before the transaction. */
export function requireAuth(auth: AuthContext | undefined): string {
  if (!auth) throw new HttpsError("unauthenticated", "sign-in-required");
  if (auth.token.email_verified !== true) throw new HttpsError("failed-precondition", "email-not-verified");
  return auth.uid;
}

/** Throws unless the account exists, is active and finished the profile setup. */
async function loadCaller(tx: Transaction, db: Firestore, uid: string): Promise<DocumentSnapshot> {
  const user = await tx.get(db.doc(userPath(uid)));
  if (!user.exists) throw new HttpsError("permission-denied", "account-missing");
  if (user.get("status") !== "active") throw new HttpsError("permission-denied", "account-blocked");
  if (user.get("username") == null) throw new HttpsError("failed-precondition", "profile-incomplete");
  return user;
}

/**
 * Reads the caller's account inside the transaction. onUserDelete removes the
 * user document first, so nothing can be written for an account that is going.
 */
export const requireCaller = async (tx: Transaction, db: Firestore, uid: string): Promise<UserSnapshot> =>
  snapshotOf(await loadCaller(tx, db, uid));

/**
 * `requireCaller`, and whether they are an admin: the claim and the role
 * together, because a token keeps its claim for up to an hour after the role is
 * gone (modules/admin BR-01).
 */
export async function requireCallerRole(
  tx: Transaction,
  db: Firestore,
  auth: AuthContext | undefined,
): Promise<{ uid: string; isAdmin: boolean }> {
  const uid = requireAuth(auth);
  const user = await loadCaller(tx, db, uid);
  return { uid, isAdmin: auth?.token.role === "admin" && user.get("globalRole") === "admin" };
}

/** Returns the uid of the admin who is calling. */
export async function requireAdmin(tx: Transaction, db: Firestore, auth: AuthContext | undefined): Promise<string> {
  const { uid, isAdmin } = await requireCallerRole(tx, db, auth);
  if (!isAdmin) throw new HttpsError("permission-denied", "not-allowed");
  return uid;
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
