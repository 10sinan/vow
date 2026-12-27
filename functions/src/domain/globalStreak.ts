/**
 * Days in a row with an approved check-in in any challenge
 * (modules/leaderboard-penalties BR-24). Kept as runs of days, so that a late
 * approval can join what came before and after it.
 */
import { addDays, dayCount } from "./calendar";

export interface GlobalStreak {
  /** In order, never touching each other. */
  runs: readonly { first: string; last: string }[];
  longest: number;
}

export const EMPTY_STREAK: GlobalStreak = { runs: [], longest: 0 };

/** Runs that ended longer ago than this, before the last day, are forgotten (§5). */
const KEPT_DAYS = 30;

export function addApprovedDay(streak: GlobalStreak, dayKey: string): GlobalStreak {
  const runs: { first: string; last: string }[] = [];
  const all = [...streak.runs, { first: dayKey, last: dayKey }].sort((a, b) => a.first.localeCompare(b.first));
  for (const run of all) {
    const before = runs.at(-1);
    if (before && run.first <= addDays(before.last, 1)) {
      if (run.last > before.last) before.last = run.last;
    } else {
      runs.push({ ...run });
    }
  }
  const cutoff = addDays(runs[runs.length - 1].last, -KEPT_DAYS);
  return {
    runs: runs.filter((run) => run.last >= cutoff),
    longest: Math.max(streak.longest, ...runs.map((run) => dayCount(run.first, run.last))),
  };
}

/** The length of the run that ends with the last approved day. */
export function currentOf(streak: GlobalStreak): number {
  const last = streak.runs.at(-1);
  return last ? dayCount(last.first, last.last) : 0;
}
