import { AccountState, moderationOf, requireAccountAction, requireContentAction, suspensionEnd } from "./moderation";
import { ModerationError } from "./moderationError";

const codeOf = (action: () => unknown) => {
  try {
    action();
  } catch (error) {
    if (!(error instanceof ModerationError)) throw error;
    return error.details.field ? `${error.code}:${error.details.field}` : error.code;
  }
  return null;
};

describe("what an admin sends (BR-06)", () => {
  const REASON = "Insulting another member";
  const input = (change: object = {}) => ({
    targetType: "comment",
    content: "none",
    account: "none",
    ...change,
  });

  it("nothing at all is a decision too: the report was unfounded", () => {
    const dismissal = input({ reportsUntil: 5 });
    expect(moderationOf(dismissal)).toMatchObject({ content: "none", account: "none", days: null, reason: null });
    // A reason nobody asked for is not kept.
    expect(moderationOf({ ...dismissal, reason: REASON }).reason).toBeNull();
    // Without a report there is nothing to decide.
    expect(codeOf(() => moderationOf(input()))).toBe("invalid-content:account");
  });

  it("content and account together, with one reason, trimmed", () => {
    expect(moderationOf(input({ content: "remove", account: "suspend", days: 7, reason: `  ${REASON} ` }))).toEqual({
      targetType: "comment",
      content: "remove",
      account: "suspend",
      days: 7,
      reason: REASON,
      revision: null,
      reportsUntil: null,
    });
  });

  it.each([
    ["an unknown target", { targetType: "badge" }, "targetType"],
    ["an unknown content action", { content: "edit" }, "content"],
    ["an unknown account action", { account: "delete" }, "account"],
    // Has its own callable.
    ["the admin role", { account: "grant_admin", reason: REASON }, "account"],
    ["no reason", { content: "remove" }, "reason"],
    ["a blank reason", { account: "warn", reason: " ".repeat(20) }, "reason"],
    ["9 characters", { account: "warn", reason: "x".repeat(9) }, "reason"],
    ["501 characters", { account: "warn", reason: "x".repeat(501) }, "reason"],
    ["a reason that is no text", { account: "warn", reason: 12 }, "reason"],
    ["a suspension without days", { account: "suspend", reason: REASON }, "days"],
    ["a suspension of 2 days", { account: "suspend", days: 2, reason: REASON }, "days"],
    ["days as text", { account: "suspend", days: "7", reason: REASON }, "days"],
    ["days for a ban", { account: "ban", days: 7, reason: REASON }, "days"],
    ["restoring a check-in", { targetType: "checkin", content: "restore", reason: REASON }, "content"],
    ["restoring a profile", { targetType: "user", content: "restore", reason: REASON }, "content"],
    ["removing a check-in without what was seen", { targetType: "checkin", content: "remove", reason: REASON }, "revision"],
    ["a time that is none", { reportsUntil: "now" }, "reportsUntil"],
    ["a negative time", { reportsUntil: -1 }, "reportsUntil"],
  ])("refuses %s", (_label, change, field) => {
    expect(codeOf(() => moderationOf(input(change)))).toBe(`invalid-content:${field}`);
  });

  it.each([10, 500])("%i characters are fine", (length) => {
    expect(moderationOf(input({ account: "warn", reason: "x".repeat(length) })).reason).toHaveLength(length);
  });

  it.each([1, 7, 30])("%i days are fine", (days) => {
    expect(moderationOf(input({ account: "suspend", days, reason: REASON })).days).toBe(days);
  });

  it("nothing to go by", () => {
    expect(codeOf(() => moderationOf(null))).toBe("invalid-content:targetType");
  });
});

describe("accounts (BR-15, BR-16)", () => {
  const account = (status: string, change: Partial<AccountState> = {}): AccountState => ({
    uid: "ali",
    status,
    isAdmin: false,
    ...change,
  });

  it.each([
    ["warn", ["active"]],
    ["suspend", ["active", "suspended"]],
    ["ban", ["active", "suspended"]],
    ["reinstate", ["suspended", "banned"]],
  ] as const)("%s from %j only", (action, allowed) => {
    for (const status of ["active", "suspended", "banned"]) {
      const expected = (allowed as readonly string[]).includes(status) ? null : "state-changed";
      expect(codeOf(() => requireAccountAction(action, account(status), "root"))).toBe(expected);
    }
  });

  it("none fits every state", () => {
    for (const status of ["active", "suspended", "banned"]) {
      expect(codeOf(() => requireAccountAction("none", account(status), "root"))).toBeNull();
    }
  });

  it("nobody decides about themselves, not even that there is nothing to it", () => {
    for (const action of ["none", "warn", "ban"] as const) {
      expect(codeOf(() => requireAccountAction(action, account("active", { uid: "root" }), "root"))).toBe("not-allowed");
    }
  });

  it("an admin has to lose the role first", () => {
    const other = account("active", { isAdmin: true });
    for (const action of ["warn", "suspend", "ban"] as const) {
      expect(codeOf(() => requireAccountAction(action, other, "root"))).toBe("target-is-admin");
    }
    expect(codeOf(() => requireAccountAction("none", other, "root"))).toBeNull();
  });

  it("a suspension runs from the decision on", () => {
    expect(suspensionEnd(Date.parse("2027-01-12T09:00:00Z"), 7)).toBe(Date.parse("2027-01-19T09:00:00Z"));
  });
});

describe("content (BR-12, BR-13)", () => {
  const comment = (status: string) => () => requireContentAction("remove", { type: "comment", status });
  const restore = (status: string, change: object = {}) => () =>
    requireContentAction("restore", { type: "comment", status, createdMs: 200, checkInCreatedMs: 100, ...change });

  it("a comment is hidden while it is visible", () => {
    expect(["visible", "hidden", "deleted"].map((s) => codeOf(comment(s)))).toEqual([null, "state-changed", "state-changed"]);
  });

  it("only a hidden comment comes back, never one its author deleted", () => {
    expect(["visible", "hidden", "deleted"].map((s) => codeOf(restore(s)))).toEqual(["state-changed", null, "state-changed"]);
  });

  it("not under another check-in that took over the ID", () => {
    expect(codeOf(restore("hidden", { checkInCreatedMs: null }))).toBe("state-changed");
    expect(codeOf(restore("hidden", { checkInCreatedMs: 201 }))).toBe("state-changed");
    expect(codeOf(restore("hidden", { checkInCreatedMs: 200 }))).toBeNull();
  });

  const checkIn = (change: object = {}) => () =>
    requireContentAction("remove", { type: "checkin", status: "approved", revision: "r1", seen: "r1", isEmpty: false, ...change });

  it("a check-in as the admin saw it", () => {
    expect(codeOf(checkIn())).toBeNull();
    expect(codeOf(checkIn({ seen: "r0" }))).toBe("content-changed");
  });

  it("not a missed day, and not twice", () => {
    expect(codeOf(checkIn({ status: "missed" }))).toBe("state-changed");
    // Removing changes the revision: whoever comes second is told what happened.
    expect(codeOf(checkIn({ isEmpty: true, seen: "r0" }))).toBe("state-changed");
  });
});
