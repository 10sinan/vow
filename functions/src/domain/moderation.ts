/**
 * What an admin may decide about a report, an account or its content
 * (modules/admin §4). Pure functions: reading and writing is up to
 * data/moderationStore.ts. The app has the same tables in features/admin/domain.
 */
import { ModerationError } from "./moderationError";

export const TARGET_TYPES = ["user", "checkin", "comment"] as const;
export type TargetType = (typeof TARGET_TYPES)[number];
export const CONTENT_ACTIONS = ["none", "remove", "restore"] as const;
export type ContentAction = (typeof CONTENT_ACTIONS)[number];
export const ACCOUNT_ACTIONS = ["none", "warn", "suspend", "ban", "reinstate"] as const;
export type AccountAction = (typeof ACCOUNT_ACTIONS)[number];

/** BR-15. */
export const SUSPENSION_DAYS: readonly number[] = [1, 7, 30];
const DAY_MS = 86_400_000;
const [MIN_REASON, MAX_REASON] = [10, 500];

export interface Moderation {
  targetType: TargetType;
  content: ContentAction;
  account: AccountAction;
  /** Only for a suspension. */
  days: number | null;
  /** `null` only if nothing is done but closing the reports. */
  reason: string | null;
  /** The content the admin saw; needed to remove a check-in (BR-09). */
  revision: string | null;
  /** The latest report on the admin's screen, in milliseconds (BR-07); `null` without a report. */
  reportsUntil: number | null;
}

const invalid = (field: string) => new ModerationError("invalid-content", { field });

function oneOf<T extends string>(value: unknown, field: string, values: readonly T[]): T {
  if (!values.includes(value as T)) throw invalid(field);
  return value as T;
}

function reasonOf(value: unknown): string {
  const reason = typeof value === "string" ? value.trim() : "";
  if (reason.length < MIN_REASON || reason.length > MAX_REASON) throw invalid("reason");
  return reason;
}

/** BR-06, and which combinations make sense. */
export function moderationOf(data: unknown): Moderation {
  const input = (typeof data === "object" && data !== null ? data : {}) as Record<string, unknown>;
  const targetType = oneOf(input.targetType, "targetType", TARGET_TYPES);
  const content = oneOf(input.content, "content", CONTENT_ACTIONS);
  const account = oneOf(input.account, "account", ACCOUNT_ACTIONS);
  if (content === "restore" && targetType !== "comment") throw invalid("content");

  const reportsUntil = input.reportsUntil ?? null;
  if (reportsUntil !== null && !(Number.isSafeInteger(reportsUntil) && (reportsUntil as number) >= 0)) {
    throw invalid("reportsUntil");
  }
  const days = input.days ?? null;
  if (account === "suspend" ? !SUSPENSION_DAYS.includes(days as number) : days !== null) throw invalid("days");

  const revision = input.revision ?? null;
  const needsRevision = targetType === "checkin" && content === "remove";
  if (needsRevision && (typeof revision !== "string" || revision === "")) throw invalid("revision");

  const doesNothing = content === "none" && account === "none";
  if (doesNothing && reportsUntil === null) throw invalid("account");
  return {
    targetType,
    content,
    account,
    days: days as number | null,
    reason: doesNothing ? null : reasonOf(input.reason),
    revision: needsRevision ? (revision as string) : null,
    reportsUntil: reportsUntil as number | null,
  };
}

// ---- Accounts (BR-15, BR-16) ------------------------------------------------

export interface AccountState {
  uid: string;
  status: string;
  isAdmin: boolean;
}

const FROM: Record<Exclude<AccountAction, "none">, readonly string[]> = {
  warn: ["active"],
  suspend: ["active", "suspended"],
  ban: ["active", "suspended"],
  reinstate: ["suspended", "banned"],
};

/** Also asked for `none`: nobody closes a report about themselves. */
export function requireAccountAction(action: AccountAction, account: AccountState, adminId: string): void {
  if (account.uid === adminId) throw new ModerationError("not-allowed");
  if (action === "none") return;
  if (account.isAdmin) throw new ModerationError("target-is-admin");
  if (!FROM[action].includes(account.status)) throw new ModerationError("state-changed");
}

export const suspensionEnd = (now: number, days: number): number => now + days * DAY_MS;

// ---- Content (BR-12–BR-14) --------------------------------------------------

export type ContentState =
  | { type: "comment"; status: string; createdMs?: number; checkInCreatedMs?: number | null }
  | { type: "checkin"; status: string; revision: string; seen: string | null; isEmpty: boolean }
  | { type: "user"; isClean: boolean };

export function requireContentAction(action: Exclude<ContentAction, "none">, content: ContentState): void {
  const stateChanged = new ModerationError("state-changed");
  switch (content.type) {
    case "comment": {
      if (content.status !== (action === "remove" ? "visible" : "hidden")) throw stateChanged;
      if (action === "remove") return;
      // The ID of a check-in is used again after it was deleted (BR-12).
      const { createdMs = 0, checkInCreatedMs = null } = content;
      if (checkInCreatedMs === null || checkInCreatedMs > createdMs) throw stateChanged;
      return;
    }
    case "checkin":
      // Before the revision, which the first removal has changed.
      if (content.status === "missed" || content.isEmpty) throw stateChanged;
      if (content.revision !== content.seen) throw new ModerationError("content-changed");
      return;
    case "user":
      if (content.isClean) throw stateChanged;
  }
}
