import { addDays, dayCount, dayKeyOf, isDayKey, startOfDay } from "./calendar";
import { ChallengeError } from "./challengeError";
import zones from "./timezones.json";

export type Frequency = { type: "daily" } | { type: "weekly"; timesPerWeek: number };
export interface PenaltyRule {
  type: "points" | "social" | "both";
  points: number;
  socialText?: string;
  escalation: false;
}

/** Everything the owner decides (BR-01…04). Days are in the challenge time zone. */
export interface ChallengeSettings {
  title: string;
  description: string | null;
  categoryId: string;
  rules: string;
  moderatorId: string;
  allowModeratorAsPlayer: boolean;
  firstDay: string;
  lastDay: string;
  timezone: string;
  frequency: Frequency;
  checkInWindow: { startMinute: number; endMinute: number };
  proofRequirements: { minPhotos: 1; maxPhotos: 3; noteRequired: boolean; cameraOnly: boolean };
  penaltyRule: PenaltyRule;
  maxParticipants: number;
}

export const MIN_DAYS = 3;
export const MAX_DAYS = 90;
/** The first day is at most this many days from today. */
export const MAX_LEAD_DAYS = 90;

/** Changing one of these does not change what people agreed to (BR-15). */
const COSMETIC: ReadonlySet<string> = new Set(["title", "description", "categoryId", "maxParticipants"]);

/**
 * The zones in the app's data. Intl also takes offsets, old names and any
 * capitalization, which the app cannot look up. The app's
 * test/core/time_zones_test.dart keeps the file up to date.
 */
const ZONES: ReadonlySet<unknown> = new Set(zones);
const isZone = (value: unknown): value is string => ZONES.has(value);

type Input = Record<string, unknown>;

const asObject = (value: unknown): Input =>
  typeof value === "object" && value !== null && !Array.isArray(value) ? (value as Input) : {};

/** User, category and challenge IDs become part of document paths. */
export function isId(value: unknown): value is string {
  return typeof value === "string" && /^[^/]{1,128}$/.test(value) && value !== "." && value !== "..";
}

/**
 * Checks every rule again, whatever the client did, and returns the settings
 * trimmed and without unknown fields. Never looser than `validSettings` in
 * firestore.rules, and narrower where BR-01…04 are. Lengths are UTF-16 units,
 * as in the rules and the app.
 */
export function parseSettings(raw: unknown, now: number): ChallengeSettings {
  const input = asObject(raw);
  const fail = (field: string): never => {
    throw new ChallengeError("invalid-settings", { field });
  };
  const text = (field: string, value: unknown, min: number, max: number): string => {
    if (typeof value !== "string") return fail(field);
    const trimmed = value.trim();
    return trimmed.length >= min && trimmed.length <= max ? trimmed : fail(field);
  };
  const int = (field: string, value: unknown, min: number, max: number): number =>
    typeof value === "number" && Number.isInteger(value) && value >= min && value <= max ? value : fail(field);
  const bool = (field: string, value: unknown): boolean => (typeof value === "boolean" ? value : fail(field));
  const id = (field: string, value: unknown): string => (isId(value) ? value : fail(field));

  const frequency = (): Frequency => {
    const f = asObject(input.frequency);
    if (f.type === "daily") return { type: "daily" };
    if (f.type !== "weekly") return fail("frequency");
    return { type: "weekly", timesPerWeek: int("frequency", f.timesPerWeek, 1, 6) };
  };

  const checkInWindow = () => {
    const w = asObject(input.checkInWindow);
    const startMinute = int("checkInWindow", w.startMinute, 0, 1439);
    const endMinute = int("checkInWindow", w.endMinute, 0, 1439);
    return startMinute < endMinute ? { startMinute, endMinute } : fail("checkInWindow");
  };

  const proofRequirements = (): ChallengeSettings["proofRequirements"] => {
    const p = asObject(input.proofRequirements);
    if (p.minPhotos !== 1 || p.maxPhotos !== 3) fail("proofRequirements");
    return {
      minPhotos: 1,
      maxPhotos: 3,
      noteRequired: bool("proofRequirements", p.noteRequired),
      cameraOnly: bool("proofRequirements", p.cameraOnly),
    };
  };

  const penaltyRule = (): PenaltyRule => {
    const p = asObject(input.penaltyRule);
    if (p.escalation !== false) fail("penaltyRule");
    if (p.type !== "points" && p.type !== "social" && p.type !== "both") return fail("penaltyRule");
    const points = int("penaltyRule", p.points, 0, p.type === "social" ? 0 : 100);
    if (p.type === "points") return { type: "points", points, escalation: false };
    return { type: p.type, points, socialText: text("penaltyRule", p.socialText, 1, 200), escalation: false };
  };

  const settings: ChallengeSettings = {
    title: text("title", input.title, 3, 60),
    description: input.description == null ? null : text("description", input.description, 0, 500) || null,
    categoryId: id("categoryId", input.categoryId),
    rules: text("rules", input.rules, 1, 1000),
    moderatorId: id("moderatorId", input.moderatorId),
    allowModeratorAsPlayer: bool("allowModeratorAsPlayer", input.allowModeratorAsPlayer),
    timezone: isZone(input.timezone) ? input.timezone : fail("timezone"),
    firstDay: "",
    lastDay: "",
    frequency: frequency(),
    checkInWindow: checkInWindow(),
    proofRequirements: proofRequirements(),
    penaltyRule: penaltyRule(),
    maxParticipants: int("maxParticipants", input.maxParticipants, 2, 20),
  };

  const { firstDay, lastDay } = input;
  if (!isDayKey(firstDay) || !isDayKey(lastDay)) throw new ChallengeError("invalid-dates");
  const today = dayKeyOf(now, settings.timezone);
  const days = dayCount(firstDay, lastDay);
  if (
    firstDay <= today ||
    firstDay > addDays(today, MAX_LEAD_DAYS) ||
    days < MIN_DAYS ||
    days > MAX_DAYS ||
    (settings.frequency.type === "weekly" && days % 7 !== 0)
  ) {
    throw new ChallengeError("invalid-dates");
  }
  return { ...settings, firstDay, lastDay };
}

/** The instants stored as `startDate` and `endDate`; the end is exclusive (BR-02). */
export function scheduleOf(s: Pick<ChallengeSettings, "firstDay" | "lastDay" | "timezone">) {
  return {
    startMs: startOfDay(s.firstDay, s.timezone),
    endMs: startOfDay(addDays(s.lastDay, 1), s.timezone),
  };
}

/** Back from stored instants to days; `null` unless both are the start of a day. */
export function daysOf(startMs: number, endMs: number, timezone: string) {
  if (!isZone(timezone)) return null;
  const firstDay = dayKeyOf(startMs, timezone);
  const afterLast = dayKeyOf(endMs, timezone);
  // The rules only compare the two dates, so they can be in any century.
  if (!isDayKey(firstDay) || !isDayKey(afterLast)) return null;
  const exact = startOfDay(firstDay, timezone) === startMs && startOfDay(afterLast, timezone) === endMs;
  return exact ? { firstDay, lastDay: addDays(afterLast, -1) } : null;
}

export type SettingField = keyof ChallengeSettings;

export function changedFields(before: ChallengeSettings, after: ChallengeSettings): SettingField[] {
  return (Object.keys(after) as SettingField[]).filter(
    // Both sides come from parseSettings, so the key order is the same.
    (key) => JSON.stringify(before[key]) !== JSON.stringify(after[key]),
  );
}

/** Whether people who already joined should be told (BR-15). */
export const changesTerms = (fields: readonly SettingField[]) => fields.some((f) => !COSMETIC.has(f));
