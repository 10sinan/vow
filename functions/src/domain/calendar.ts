/**
 * Calendar days in a time zone. A day key is `yyyyMMdd` (docs/04 §1). Only
 * Intl is used, and the app must reach the same instants: see
 * `ChallengeSchedule` and the shared cases in calendar.test.ts.
 */
const DAY_MS = 86_400_000;
const HOUR_MS = 3_600_000;

const formatters = new Map<string, Intl.DateTimeFormat>();
const clocks = new Map<string, Intl.DateTimeFormat>();

function formatter(timezone: string): Intl.DateTimeFormat {
  let format = formatters.get(timezone);
  if (!format) {
    format = new Intl.DateTimeFormat("en-US", {
      timeZone: timezone,
      calendar: "gregory",
      numberingSystem: "latn",
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
    });
    formatters.set(timezone, format);
  }
  return format;
}

/** The calendar day it is in `timezone` at the instant `ms`. */
export function dayKeyOf(ms: number, timezone: string): string {
  const parts = formatter(timezone).formatToParts(ms);
  const part = (type: string) => parts.find((p) => p.type === type)?.value ?? "";
  return part("year").padStart(4, "0") + part("month") + part("day");
}

/** What the clock shows in `timezone` at the instant `ms`, in minutes since 00:00. */
export function minuteOfDay(ms: number, timezone: string): number {
  let format = clocks.get(timezone);
  if (!format) {
    format = new Intl.DateTimeFormat("en-US", {
      timeZone: timezone,
      numberingSystem: "latn",
      hourCycle: "h23",
      hour: "2-digit",
      minute: "2-digit",
    });
    clocks.set(timezone, format);
  }
  const parts = format.formatToParts(ms);
  const part = (type: string) => Number(parts.find((p) => p.type === type)?.value);
  return part("hour") * 60 + part("minute");
}

/** Midnight UTC of the day, used only to count days; `null` if there is no such day. */
function toUtc(dayKey: string): number | null {
  if (!/^\d{8}$/.test(dayKey)) return null;
  const ms = Date.UTC(+dayKey.slice(0, 4), +dayKey.slice(4, 6) - 1, +dayKey.slice(6, 8));
  return fromUtc(ms) === dayKey ? ms : null;
}

const fromUtc = (ms: number) => new Date(ms).toISOString().slice(0, 10).replaceAll("-", "");

export function isDayKey(input: unknown): input is string {
  return typeof input === "string" && toUtc(input) !== null;
}

function utcOf(dayKey: string): number {
  const ms = toUtc(dayKey);
  if (ms === null) throw new RangeError(`not a day: ${dayKey}`);
  return ms;
}

export function addDays(dayKey: string, days: number): string {
  return fromUtc(utcOf(dayKey) + days * DAY_MS);
}

/** Days from `first` to `last`, both included. Not a difference in hours (BR-02). */
export function dayCount(first: string, last: string): number {
  return Math.round((utcOf(last) - utcOf(first)) / DAY_MS) + 1;
}

/**
 * The first instant of the day. Not always 00:00: some zones move the clock
 * forward at midnight. Searches for the point where the day changes, so clock
 * changes need no special handling.
 */
export function startOfDay(dayKey: string, timezone: string): number {
  const utc = utcOf(dayKey);
  // Offsets range from UTC-12 to UTC+14.
  let before = utc - 15 * HOUR_MS;
  let start = utc + 13 * HOUR_MS;
  while (start - before > 1) {
    const middle = Math.floor((before + start) / 2);
    if (dayKeyOf(middle, timezone) < dayKey) before = middle;
    else start = middle;
  }
  return start;
}
