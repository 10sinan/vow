/** What admins did (modules/admin BR-21, §5). Only ever added to; account deletion clears the reason. */
import { DocumentSnapshot, Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import { ModerationError } from "../domain/moderationError";
import { moderationActionPath } from "../paths";

export type AccountAction = "none" | "warn" | "suspend" | "ban" | "reinstate";
export type ContentAction = "none" | "remove" | "restore";
export type TargetType = "user" | "checkin" | "comment";

export interface ModerationAction {
  adminId: string;
  /** The account it was done to. */
  subjectId: string | null;
  targetType: TargetType;
  targetId: string;
  content: ContentAction;
  account: AccountAction | "grant_admin" | "revoke_admin";
  days: number | null;
  reason: string | null;
  reportCount: number;
}

export function recordAction(
  tx: Transaction,
  db: Firestore,
  actionId: string,
  action: ModerationAction,
  now: number,
): void {
  const at = Timestamp.fromMillis(now);
  tx.create(db.doc(moderationActionPath(actionId)), { ...action, createdAt: at, updatedAt: at });
}

/**
 * Whether this very call was already carried out; its answer may have been
 * lost (modules/admin §8.4). The app makes up the ID, so it must not hit upon
 * somebody else's action, nor stand for a different one.
 */
export function isRepeat(stored: DocumentSnapshot, adminId: string, request: Partial<ModerationAction>): boolean {
  if (!stored.exists) return false;
  if (stored.get("adminId") !== adminId) throw new ModerationError("not-allowed");
  const isSame = Object.entries(request).every(([field, value]) => stored.get(field) === value);
  if (!isSame) throw new ModerationError("invalid-content", { field: "actionId" });
  return true;
}
