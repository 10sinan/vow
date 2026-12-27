/**
 * Which days are over and which of them were missed
 * (modules/leaderboard-penalties BR-08, BR-09). Also decides what counts in a
 * challenge that started late, for scoring.ts as much as for itself.
 */
import { addDays, dayCount, dayKeyOf, minuteOfDay, startOfDay } from "./calendar";
import { CheckInChallenge, weekOf } from "./checkIn";

/** Lets a submission that reached the server in the last second be saved (BR-08). */
export const CLOSE_GRACE_MS = 5 * 60_000;
/** Started later than this after the window opened, a day does not count (D10). */
const LATE_START_MINUTES = 60;

export type ClosingChallenge = Pick<
  CheckInChallenge,
  "startMs" | "endMs" | "timezone" | "frequency" | "checkInWindow"
> & { startedAtMs: number };

/** The first day that can be missed and that counts for a weekly target (BR-09). */
export function firstCountedDay(c: ClosingChallenge): string {
  const first = dayKeyOf(c.startMs, c.timezone);
  const started = dayKeyOf(c.startedAtMs, c.timezone);
  if (started < first) return first;
  const { startMinute, endMinute } = c.checkInWindow;
  // Where the clock moves forward at midnight the day begins at 01:00, and so may the window.
  const opened = Math.max(startMinute, minuteOfDay(startOfDay(started, c.timezone), c.timezone));
  const inTime = minuteOfDay(c.startedAtMs, c.timezone) <= Math.min(opened + LATE_START_MINUTES, endMinute);
  return inTime ? started : addDays(started, 1);
}

/** A week cannot ask for more days than it has counted ones (D15). */
export function weekTarget(timesPerWeek: number, week: { first: string; last: string }, countedFrom: string): number {
  const from = countedFrom > week.first ? countedFrom : week.first;
  return Math.min(timesPerWeek, Math.max(0, dayCount(from, week.last)));
}

/** The last day that is over for good at `now`; `null` while none is. */
export function lastClosedDay(c: ClosingChallenge, now: number): string | null {
  const over = addDays(dayKeyOf(now - CLOSE_GRACE_MS, c.timezone), -1);
  const last = dayKeyOf(c.endMs - 1, c.timezone);
  const through = over < last ? over : last;
  return through >= dayKeyOf(c.startMs, c.timezone) ? through : null;
}

/**
 * The days up to `through`, not closed before, that become `missed`. In a
 * weekly challenge a week is looked at once it is over: every check-in was
 * sent, whatever became of it, and what is missing falls on the last empty
 * days (D2).
 */
export function missedDays(
  c: ClosingChallenge,
  closedThrough: string | null,
  through: string,
  checkIns: readonly { dayKey: string }[],
): string[] {
  const firstDay = dayKeyOf(c.startMs, c.timezone);
  const countedFrom = firstCountedDay(c);
  const open = closedThrough === null ? firstDay : addDays(closedThrough, 1);
  const sent = new Set(checkIns.map((checkIn) => checkIn.dayKey));
  const missed: string[] = [];

  if (c.frequency.type === "daily") {
    for (let day = open > countedFrom ? open : countedFrom; day <= through; day = addDays(day, 1)) {
      if (!sent.has(day)) missed.push(day);
    }
    return missed;
  }

  for (
    let week = weekOf(firstDay, open);
    week.last <= through;
    week = weekOf(firstDay, addDays(week.last, 1))
  ) {
    const inWeek = checkIns.filter(({ dayKey }) => dayKey >= week.first && dayKey <= week.last);
    let missing = weekTarget(c.frequency.timesPerWeek, week, countedFrom) - inWeek.length;
    const days: string[] = [];
    for (let day = week.last; missing > 0 && day >= week.first && day >= countedFrom; day = addDays(day, -1)) {
      if (sent.has(day)) continue;
      days.unshift(day);
      missing--;
    }
    missed.push(...days);
  }
  return missed;
}
