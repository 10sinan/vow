import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { dayKeyOf, minuteOfDay } from "./calendar";
import {
  Actor,
  CheckIn,
  CheckInChallenge,
  CheckInStatus,
  Decision,
  EXPIRES,
  isWeekComplete,
  isWindowOpen,
  MODERATOR_DECISIONS,
  NewPhoto,
  outcomeOf,
  requireCanAddProof,
  requireCanAppeal,
  requireCanEdit,
  requireCanReview,
  requireCanSubmit,
  requireValidContent,
  weekOf,
} from "./checkIn";
import { CheckInError } from "./checkInError";

/** Also run by the app's check_in_rules_test.dart: app and server must agree. */
const shared = <T>(name: string) =>
  JSON.parse(readFileSync(resolve(__dirname, `../../../test/fixtures/${name}.json`), "utf8")) as T[];

const HOUR = 3_600_000;
const NOW = Date.parse("2027-01-12T09:00:00Z"); // 12:00 in Istanbul
const challenge = (change: Partial<CheckInChallenge> = {}): CheckInChallenge => ({
  status: "active",
  startMs: Date.parse("2027-01-10T21:00:00Z"),
  endMs: Date.parse("2027-01-17T21:00:00Z"),
  timezone: "Europe/Istanbul",
  frequency: { type: "daily" },
  checkInWindow: { startMinute: 300, endMinute: 1380 },
  proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
  moderatorId: "mod",
  moderatorAccepted: true,
  ...change,
});
const checkIn = (change: Partial<CheckIn> = {}): CheckIn => ({
  challengeId: "c1",
  userId: "ali",
  dayKey: "20270112",
  note: null,
  mediaIds: ["m1"],
  status: "pending_review",
  deadlineMs: NOW + HOUR,
  revision: "r1",
  extraProofUsed: false,
  appealUsed: false,
  appealReason: null,
  lastReviewId: null,
  ...change,
});
const ali: Actor = { uid: "ali", isPlayer: true };
const mod: Actor = { uid: "mod", isPlayer: false };
const ALL: CheckInStatus[] = [
  "pending_review",
  "needs_more_proof",
  "approved",
  "auto_approved",
  "rejected",
  "appealed",
  "missed",
];

const codeOf = (action: () => void): string | null => {
  try {
    action();
    return null;
  } catch (error) {
    if (error instanceof CheckInError) return error.code;
    throw error;
  }
};

describe("time", () => {
  type Window = Record<"why" | "zone" | "at" | "day", string> &
    Record<"startMinute" | "endMinute" | "minute", number> & { open: boolean };
  it.each(shared<Window>("check_in_windows").map((c) => [c.zone, c.why, c] as const))("%s: %s", (zone, _why, c) => {
    const at = Date.parse(c.at);
    expect(minuteOfDay(at, zone)).toBe(c.minute);
    expect(dayKeyOf(at, zone)).toBe(c.day);
    const checkInWindow = { startMinute: c.startMinute, endMinute: c.endMinute };
    expect(isWindowOpen({ timezone: zone, checkInWindow }, at)).toBe(c.open);
  });

  type Week = Record<"why" | "firstDay" | "day" | "weekFirst" | "weekLast", string>;
  it.each(shared<Week>("check_in_weeks").map((c) => [c.why, c] as const))("week: %s", (_why, c) => {
    expect(weekOf(c.firstDay, c.day)).toEqual({ first: c.weekFirst, last: c.weekLast });
  });

  it("BR-05: rejected check-ins do not count towards the week", () => {
    const weekly = { type: "weekly", timesPerWeek: 2 } as const;
    expect(isWeekComplete(weekly, ["approved"])).toBe(false);
    expect(isWeekComplete(weekly, ["approved", "rejected", "missed"])).toBe(false);
    for (const status of ["pending_review", "needs_more_proof", "auto_approved", "appealed"] as const) {
      expect(isWeekComplete(weekly, ["approved", status])).toBe(true);
    }
    expect(isWeekComplete({ type: "daily" }, ["approved", "approved"])).toBe(false);
  });
});

describe("submit", () => {
  const submit = (c = challenge(), me = ali, day = "20270112", now = NOW) =>
    codeOf(() => requireCanSubmit(c, me, day, now));

  it("an active player, today, in the window", () => {
    expect(submit()).toBeNull();
    expect(submit(challenge(), { uid: "ali", isPlayer: false })).toBe("not-allowed");
    expect(submit(challenge(), ali, "20270111")).toBe("day-changed");
    expect(submit(challenge(), ali, "20270112", Date.parse("2027-01-12T01:59:59Z"))).toBe("window-closed");
  });

  it.each(["pending", "completed", "cancelled", "frozen"])("not while the challenge is %s", (status) => {
    expect(submit(challenge({ status }))).toBe("challenge-not-active");
  });

  it("only from the first to the last day", () => {
    const allDay = challenge({ checkInWindow: { startMinute: 0, endMinute: 1439 } });
    expect(submit(allDay, ali, "20270110", allDay.startMs - 1)).toBe("challenge-not-active");
    expect(submit(allDay, ali, "20270111", allDay.startMs)).toBeNull();
    expect(submit(allDay, ali, "20270117", allDay.endMs - 1)).toBeNull();
    expect(submit(allDay, ali, "20270118", allDay.endMs)).toBe("challenge-not-active");
  });
});

describe("edit and delete", () => {
  const edit = (entry = checkIn(), c = challenge(), me = ali, revision = "r1", now = NOW) =>
    codeOf(() => requireCanEdit(c, entry, me, revision, now));

  it("only one's own, as a player, in an active challenge", () => {
    expect(edit()).toBeNull();
    expect(edit(checkIn({ userId: "bob" }))).toBe("not-allowed");
    expect(edit(checkIn(), challenge(), { uid: "ali", isPlayer: false })).toBe("not-allowed");
    expect(edit(checkIn(), challenge({ status: "frozen" }))).toBe("challenge-not-active");
  });

  it.each(ALL)("while %s", (status) => {
    expect(edit(checkIn({ status }))).toBe(status === "pending_review" ? null : "check-in-closed");
  });

  it("not after any decision, not another version, not later", () => {
    expect(edit(checkIn({ lastReviewId: "x" }))).toBe("check-in-closed");
    expect(edit(checkIn({ revision: "r2" }))).toBe("check-in-changed");
    expect(edit(checkIn(), challenge(), ali, "r1", Date.parse("2027-01-12T20:01:00Z"))).toBe("window-closed");
    expect(edit(checkIn(), challenge(), ali, "r1", NOW + 24 * HOUR)).toBe("window-closed");
  });
});

describe("extra proof and appeal", () => {
  const actions = [
    ["extra proof", requireCanAddProof, "needs_more_proof"],
    ["appeal", requireCanAppeal, "rejected"],
  ] as const;

  it.each(actions)("%s: every status", (_name, require, from) => {
    for (const status of ALL) {
      const code = codeOf(() => require(challenge(), checkIn({ status }), ali, NOW));
      expect([status, code]).toEqual([status, status === from ? null : "check-in-closed"]);
    }
  });

  it.each(actions)("%s: who, when, and whatever the window says", (_name, require, status) => {
    const run = (entry: Partial<CheckIn>, c = challenge(), me = ali, now = NOW) =>
      codeOf(() => require(c, checkIn({ status, ...entry }), me, now));
    expect(run({ userId: "bob" })).toBe("not-allowed");
    expect(run({}, challenge(), { uid: "ali", isPlayer: false })).toBe("not-allowed");
    expect(run({}, challenge({ status: "frozen" }))).toBe("challenge-not-active");
    expect(run({ deadlineMs: NOW + 1 })).toBeNull();
    expect(run({ deadlineMs: NOW })).toBe("deadline-passed");
    expect(run({ dayKey: "20270111" }, challenge({ checkInWindow: { startMinute: 0, endMinute: 1 } }))).toBeNull();
  });

  it("BR-07: a final rejection cannot be appealed, though it has no deadline", () => {
    const entry = checkIn({ status: "rejected", deadlineMs: null });
    expect(codeOf(() => requireCanAppeal(challenge(), entry, ali, NOW))).toBe("deadline-passed");
  });

  it("appeals once", () => {
    const entry = checkIn({ status: "rejected", appealUsed: true, deadlineMs: null });
    expect(codeOf(() => requireCanAppeal(challenge(), entry, ali, NOW))).toBe("check-in-closed");
  });
});

describe("review", () => {
  const review = (entry = checkIn(), decision: (typeof MODERATOR_DECISIONS)[number] = "approve", c = challenge(), me = mod) =>
    codeOf(() => requireCanReview(c, entry, me, decision, "r1", NOW));

  it("every decision in every status", () => {
    for (const status of ALL) {
      for (const decision of MODERATOR_DECISIONS) {
        const from = decision.startsWith("appeal_") ? "appealed" : "pending_review";
        const code = review(checkIn({ status }), decision);
        expect([status, decision, code]).toEqual([status, decision, status === from ? null : "check-in-closed"]);
      }
    }
  });

  it("only by the accepted moderator, never their own", () => {
    expect(review(checkIn(), "approve", challenge(), ali)).toBe("not-allowed");
    expect(review(checkIn(), "approve", challenge({ moderatorAccepted: false }))).toBe("not-allowed");
    expect(review(checkIn({ userId: "mod" }), "approve", challenge(), { uid: "mod", isPlayer: true })).toBe("not-allowed");
    expect(review(checkIn(), "approve", challenge({ status: "frozen" }))).toBe("challenge-not-active");
  });

  it("only what they saw, in time, and extra proof once", () => {
    expect(review(checkIn({ revision: "r2" }))).toBe("check-in-changed");
    expect(review(checkIn({ deadlineMs: NOW }))).toBe("deadline-passed");
    expect(review(checkIn({ deadlineMs: NOW + 1 }))).toBeNull();
    expect(review(checkIn({ extraProofUsed: true }), "request_more_proof")).toBe("check-in-closed");
    expect(review(checkIn({ extraProofUsed: true }), "reject")).toBeNull();
  });
});

describe("outcomes (BR-13)", () => {
  it.each([
    ["approve", "approved", null],
    ["reject", "rejected", 24],
    ["request_more_proof", "needs_more_proof", 12],
    ["appeal", "appealed", 48],
    ["appeal_approve", "approved", null],
    ["appeal_reject", "rejected", null],
    ["auto_approve", "auto_approved", null],
    ["auto_reject", "rejected", 24],
    ["remove", "rejected", null],
  ] as [Decision, CheckInStatus, number | null][])("%s leads to %s for %p hours", (decision, status, hours) => {
    expect(outcomeOf(decision, NOW)).toEqual({ status, deadlineMs: hours === null ? null : NOW + hours * HOUR });
  });

  it("three statuses end by themselves", () => {
    expect(EXPIRES).toEqual({
      pending_review: "auto_approve",
      needs_more_proof: "auto_reject",
      appealed: "auto_approve",
    });
  });
});

describe("content (BR-04)", () => {
  const photo = (source: "camera" | "gallery"): NewPhoto => ({
    mediaId: "m1",
    width: 1,
    height: 1,
    source,
    capturedAtMs: null,
  });
  const requirements = { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false };
  const check = (content: Partial<Parameters<typeof requireValidContent>[1]>, change = {}) =>
    codeOf(() =>
      requireValidContent(
        { proofRequirements: { ...requirements, ...change } },
        { note: null, mediaIds: ["m1"], added: [photo("gallery")], ...content },
      ),
    );

  it("follows the challenge's requirements", () => {
    expect(check({})).toBeNull();
    expect(check({ mediaIds: [] })).toBe("invalid-content");
    expect(check({ mediaIds: ["a", "b", "c", "d"] })).toBe("invalid-content");
    expect(check({}, { noteRequired: true })).toBe("note-required");
    expect(check({ note: "x" }, { noteRequired: true })).toBeNull();
    expect(check({}, { cameraOnly: true })).toBe("camera-required");
    expect(check({ added: [photo("camera")] }, { cameraOnly: true })).toBeNull();
  });
});
