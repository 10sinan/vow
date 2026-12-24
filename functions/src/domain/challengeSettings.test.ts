import { startOfDay } from "./calendar";
import { ChallengeError } from "./challengeError";
import { changedFields, changesTerms, daysOf, parseSettings, scheduleOf } from "./challengeSettings";
import timezones from "./timezones.json";

const now = Date.parse("2027-01-10T12:00:00Z");
const base = {
  title: "Morning run",
  description: "Every day",
  categoryId: "fitness",
  rules: "Show the app",
  moderatorId: "mert",
  allowModeratorAsPlayer: false,
  firstDay: "20270111",
  lastDay: "20270117",
  timezone: "Europe/Istanbul",
  frequency: { type: "daily" },
  checkInWindow: { startMinute: 300, endMinute: 1439 },
  proofRequirements: { minPhotos: 1, maxPhotos: 3, noteRequired: false, cameraOnly: false },
  penaltyRule: { type: "both", points: 5, socialText: "Coffee", escalation: false },
  maxParticipants: 10,
};
const parse = (change: object = {}) => parseSettings({ ...base, ...change }, now);
const errorOf = (change: object) => {
  try {
    parse(change);
  } catch (error) {
    if (error instanceof ChallengeError) return [error.code, error.details.field];
    throw error;
  }
  return null;
};

it("returns valid settings unchanged and drops unknown fields", () => {
  expect(parse({ status: "active", ownerId: "x" })).toEqual(base);
});

it("trims texts, and an empty description becomes null", () => {
  const s = parse({ title: "  Run  ", rules: " r ", description: "  ", penaltyRule: { ...base.penaltyRule, socialText: " x " } });
  expect([s.title, s.rules, s.description, s.penaltyRule.socialText]).toEqual(["Run", "r", null, "x"]);
});

it.each([
  ["title of 60", { title: "x".repeat(60) }],
  ["30 emoji, which are 60 units", { title: "🏃".repeat(30) }],
  ["description of 500", { description: "x".repeat(500) }],
  ["no description", { description: undefined }],
  ["rules of 1000", { rules: "x".repeat(1000) }],
  ["2 players", { maxParticipants: 2 }],
  ["20 players", { maxParticipants: 20 }],
  ["whole day", { checkInWindow: { startMinute: 0, endMinute: 1439 } }],
  ["once a week", { frequency: { type: "weekly", timesPerWeek: 1 } }],
  ["six times a week", { frequency: { type: "weekly", timesPerWeek: 6 } }],
  ["100 points", { penaltyRule: { type: "points", points: 100, escalation: false } }],
  ["3 days", { lastDay: "20270113" }],
  ["90 days", { lastDay: "20270410" }],
  ["the latest start", { firstDay: "20270410", lastDay: "20270412" }],
])("accepts %s", (_label, change) => {
  expect(errorOf(change)).toBeNull();
});

it.each([
  ["title of 2", { title: " ab " }, "title"],
  ["title of 61", { title: "x".repeat(61) }, "title"],
  ["31 emoji", { title: "🏃".repeat(31) }, "title"],
  ["missing title", { title: undefined }, "title"],
  ["long description", { description: "x".repeat(501) }, "description"],
  ["blank rules", { rules: "  " }, "rules"],
  ["long rules", { rules: "x".repeat(1001) }, "rules"],
  ["category path", { categoryId: "a/b" }, "categoryId"],
  ["moderator path", { moderatorId: "a/b" }, "moderatorId"],
  ["no moderator", { moderatorId: "" }, "moderatorId"],
  ["mode", { allowModeratorAsPlayer: "yes" }, "allowModeratorAsPlayer"],
  ["1 player", { maxParticipants: 1 }, "maxParticipants"],
  ["21 players", { maxParticipants: 21 }, "maxParticipants"],
  ["half a player", { maxParticipants: 2.5 }, "maxParticipants"],
  ["unknown zone", { timezone: "Mars/Base" }, "timezone"],
  ["offset zone", { timezone: "+03:00" }, "timezone"],
  ["zone in small letters, which Intl accepts", { timezone: "europe/istanbul" }, "timezone"],
  ["old zone name, which Intl accepts", { timezone: "PST" }, "timezone"],
  ["description as a number", { description: 5 }, "description"],
  ["moderator '..'", { moderatorId: ".." }, "moderatorId"],
  ["window before midnight", { checkInWindow: { startMinute: -1, endMinute: 300 } }, "checkInWindow"],
  ["camera as a number", { proofRequirements: { ...base.proofRequirements, cameraOnly: 1 } }, "proofRequirements"],
  ["101 points without a text", { penaltyRule: { type: "points", points: 101, escalation: false } }, "penaltyRule"],
  ["hourly", { frequency: { type: "hourly" } }, "frequency"],
  ["0 times a week", { frequency: { type: "weekly", timesPerWeek: 0 } }, "frequency"],
  ["7 times a week, which the rules accept", { frequency: { type: "weekly", timesPerWeek: 7 } }, "frequency"],
  ["empty window", { checkInWindow: { startMinute: 300, endMinute: 300 } }, "checkInWindow"],
  ["window past midnight", { checkInWindow: { startMinute: 300, endMinute: 1440 } }, "checkInWindow"],
  ["two photos required", { proofRequirements: { ...base.proofRequirements, minPhotos: 2 } }, "proofRequirements"],
  ["two photos at most", { proofRequirements: { ...base.proofRequirements, maxPhotos: 2 } }, "proofRequirements"],
  ["note as text", { proofRequirements: { ...base.proofRequirements, noteRequired: 1 } }, "proofRequirements"],
  ["escalation, which the rules accept", { penaltyRule: { ...base.penaltyRule, escalation: true } }, "penaltyRule"],
  ["101 points", { penaltyRule: { ...base.penaltyRule, points: 101 } }, "penaltyRule"],
  ["negative points", { penaltyRule: { ...base.penaltyRule, points: -1 } }, "penaltyRule"],
  ["social with points", { penaltyRule: { ...base.penaltyRule, type: "social" } }, "penaltyRule"],
  ["social without text", { penaltyRule: { type: "social", points: 0, escalation: false } }, "penaltyRule"],
  ["long social text", { penaltyRule: { ...base.penaltyRule, socialText: "x".repeat(201) } }, "penaltyRule"],
  ["unknown penalty", { penaltyRule: { ...base.penaltyRule, type: "money" } }, "penaltyRule"],
])("rejects %s", (_label, change, field) => {
  expect(errorOf(change)).toEqual(["invalid-settings", field]);
});

it.each([
  ["today", { firstDay: "20270110" }],
  ["91 days ahead", { firstDay: "20270411", lastDay: "20270415" }],
  ["2 days", { lastDay: "20270112" }],
  ["91 days", { lastDay: "20270411" }],
  ["the end before the start", { lastDay: "20270101" }],
  ["8 days weekly", { lastDay: "20270118", frequency: { type: "weekly", timesPerWeek: 3 } }],
  ["no such day", { lastDay: "20270230" }],
  ["missing days", { firstDay: undefined }],
])("rejects these dates: %s", (_label, change) => {
  expect(errorOf(change)).toEqual(["invalid-dates", undefined]);
});

it("'tomorrow' is a day of the challenge time zone", () => {
  // Already the 11th in Kiritimati.
  expect(errorOf({ timezone: "Pacific/Kiritimati" })).toEqual(["invalid-dates", undefined]);
  expect(errorOf({ timezone: "Pacific/Kiritimati", firstDay: "20270112", lastDay: "20270114" })).toBeNull();
});

it("garbage is an error, not a crash", () => {
  for (const raw of [null, undefined, "x", 1, [], {}]) expect(() => parseSettings(raw, now)).toThrow(ChallengeError);
});

it("every zone of the app works here", () => {
  for (const timezone of timezones) expect(errorOf({ timezone, firstDay: "20270113", lastDay: "20270119" })).toBeNull();
});

describe("schedule", () => {
  it("ends when the day after the last one starts, and converts back", () => {
    const { startMs, endMs } = scheduleOf(parse());
    expect(new Date(startMs).toISOString()).toBe("2027-01-10T21:00:00.000Z");
    expect(new Date(endMs).toISOString()).toBe("2027-01-17T21:00:00.000Z");
    expect(daysOf(startMs, endMs, "Europe/Istanbul")).toEqual({ firstDay: "20270111", lastDay: "20270117" });
  });

  it("90 days across a clock change still fit the bound in the rules", () => {
    const { startMs, endMs } = scheduleOf({ firstDay: "20270901", lastDay: "20271129", timezone: "Europe/Berlin" });
    expect((endMs - startMs) / 3_600_000).toBe(90 * 24 + 1);
  });

  it("rejects instants that are not the start of a day", () => {
    const start = startOfDay("20270111", "Europe/Istanbul");
    const end = startOfDay("20270118", "Europe/Istanbul");
    expect(daysOf(start + 1, end, "Europe/Istanbul")).toBeNull();
    expect(daysOf(start, end - 1, "Europe/Istanbul")).toBeNull();
    expect(daysOf(start, end, "Europe/Berlin")).toBeNull();
    expect(daysOf(start, end, "Mars/Base")).toBeNull();
    // Day keys only count years from 100 on.
    expect(daysOf(Date.parse("0050-02-01T00:00:00Z"), Date.parse("0050-02-08T00:00:00Z"), "UTC")).toBeNull();
  });
});

describe("BR-15: which changes are new terms", () => {
  it.each([
    [{ title: "Other" }, false],
    [{ description: "Other" }, false],
    [{ categoryId: "reading" }, false],
    [{ maxParticipants: 5 }, false],
    [{ rules: "Other" }, true],
    [{ moderatorId: "bob" }, true],
    [{ allowModeratorAsPlayer: true }, true],
    [{ firstDay: "20270112" }, true],
    [{ lastDay: "20270118" }, true],
    [{ frequency: { type: "weekly", timesPerWeek: 3 } }, true],
    [{ timezone: "Europe/Berlin" }, true],
    [{ checkInWindow: { startMinute: 0, endMinute: 1 } }, true],
    [{ penaltyRule: { type: "points", points: 5, escalation: false } }, true],
    [{ proofRequirements: { ...base.proofRequirements, cameraOnly: true } }, true],
  ])("%p → %p", (change, expected) => {
    const fields = changedFields(parse(), parse(change));
    expect(fields).toEqual(Object.keys(change));
    expect(changesTerms(fields)).toBe(expected);
  });

  it("nothing changed", () => expect(changedFields(parse(), parse())).toEqual([]));
});
