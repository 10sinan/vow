/**
 * Giving and taking the admin role (modules/admin BR-01–BR-04). It lives in two
 * places that no transaction covers: the claim in Auth and `globalRole` in the
 * user document. Only both together count, so the order decides what an
 * interruption leaves behind: never somebody with power they should not have.
 */
import { getAuth } from "firebase-admin/auth";
import { DocumentSnapshot, Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { ModerationError } from "../domain/moderationError";
import { moderationActionPath, userPath } from "../paths";
import { AuthContext, isUsable, requireAdmin } from "./accounts";
import { inTransaction } from "./challengeStore";
import { isRepeat, recordAction } from "./moderationLog";

/** The part of Auth this needs; tests without an Auth emulator replace it. */
export interface AdminClaims {
  /** `false` also for an account that does not exist. */
  isVerified(uid: string): Promise<boolean>;
  write(uid: string, isAdmin: boolean): Promise<void>;
}

const isMissing = (error: unknown): boolean => (error as { code?: unknown } | null)?.code === "auth/user-not-found";

export const authClaims: AdminClaims = {
  async isVerified(uid) {
    try {
      return (await getAuth().getUser(uid)).emailVerified;
    } catch (error) {
      if (isMissing(error)) return false;
      throw error;
    }
  },
  async write(uid, isAdmin) {
    try {
      // Replaces all claims at once, so the others have to be sent along.
      const claims = { ...(await getAuth().getUser(uid)).customClaims };
      delete claims.role;
      await getAuth().setCustomUserClaims(uid, isAdmin ? { ...claims, role: "admin" } : claims);
    } catch (error) {
      if (!isMissing(error)) throw error;
    }
  },
};

const isAdminRole = (user: DocumentSnapshot): boolean => user.get("globalRole") === "admin";

/**
 * The claim follows the role, whatever an older or a late call wanted. Looks
 * again after writing: the role may have changed meanwhile, and this write may
 * be the one that ends up last.
 */
async function syncClaim(db: Firestore, claims: AdminClaims, uid: string): Promise<void> {
  const read = async () => isAdminRole(await db.doc(userPath(uid)).get());
  let role = await read();
  for (;;) {
    await claims.write(uid, role);
    const now = await read();
    if (now === role) return;
    role = now;
  }
}

async function loadTarget(tx: Transaction, db: Firestore, uid: string): Promise<DocumentSnapshot> {
  const target = await tx.get(db.doc(userPath(uid)));
  if (!target.exists) throw new ModerationError("target-not-found");
  return target;
}

function writeRole(tx: Transaction, target: DocumentSnapshot, isAdmin: boolean, now: number): void {
  tx.update(target.ref, { globalRole: isAdmin ? "admin" : "user", updatedAt: Timestamp.fromMillis(now) });
}

/** What the log says about it. */
const actionOf = (adminId: string, userId: string, isAdmin: boolean) => ({
  adminId,
  subjectId: userId,
  targetType: "user" as const,
  targetId: userId,
  content: "none" as const,
  account: isAdmin ? ("grant_admin" as const) : ("revoke_admin" as const),
  days: null,
  reason: null,
  reportCount: 0,
});

export async function changeAdminRole(
  db: Firestore,
  claims: AdminClaims,
  auth: AuthContext | undefined,
  { userId, isAdmin, actionId }: { userId: string; isAdmin: boolean; actionId: string },
  now: number,
): Promise<void> {
  const isVerified = !isAdmin || (await claims.isVerified(userId));
  /** `null`: already done. Caller and target are read together, so two admins cannot take each other's role at once. */
  const check = async (tx: Transaction): Promise<{ adminId: string; target: DocumentSnapshot } | null> => {
    const adminId = await requireAdmin(tx, db, auth);
    const stored = await tx.get(db.doc(moderationActionPath(actionId)));
    if (isRepeat(stored, adminId, actionOf(adminId, userId, isAdmin))) return null;
    // Whoever gave up the role would leave nobody behind who could give it back.
    if (userId === adminId) throw new ModerationError("not-allowed");
    const target = await loadTarget(tx, db, userId);
    if (isAdminRole(target) === isAdmin) throw new ModerationError("state-changed");
    if (isAdmin && !(isVerified && isUsable(target))) throw new ModerationError("state-changed");
    return { adminId, target };
  };
  const apply = () =>
    inTransaction(db, async (tx) => {
      const checked = await check(tx);
      if (checked === null) return;
      writeRole(tx, checked.target, isAdmin, now);
      recordAction(tx, db, actionId, actionOf(checked.adminId, userId, isAdmin), now);
    });

  if (isAdmin && (await inTransaction(db, check)) !== null) {
    // The claim first: without the role it gives nothing.
    await claims.write(userId, true);
    try {
      await apply();
    } catch (error) {
      await syncClaim(db, claims, userId);
      throw error;
    }
  } else {
    await apply();
  }
  // Also for a repeated call: the claim may be what failed the first time.
  await syncClaim(db, claims, userId);
}

/** BR-04: for scripts/grant-admin.mjs, when there is no admin (left) to ask. */
export async function grantFirstAdmin(db: Firestore, claims: AdminClaims, userId: string, now: number): Promise<void> {
  const isVerified = await claims.isVerified(userId);
  const check = async (tx: Transaction): Promise<DocumentSnapshot> => {
    const target = await loadTarget(tx, db, userId);
    if (!isVerified || !isUsable(target)) throw new ModerationError("state-changed");
    return target;
  };
  await inTransaction(db, check);
  await claims.write(userId, true);
  await inTransaction(db, async (tx) => {
    const target = await check(tx);
    if (isAdminRole(target)) return;
    writeRole(tx, target, true, now);
    const actionId = db.collection("moderationActions").doc().id;
    recordAction(tx, db, actionId, actionOf("system", userId, true), now);
  });
}
