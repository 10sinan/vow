/**
 * What a player's check-ins and penalties are worth
 * (modules/leaderboard-penalties §4). Never adds to a stored score: everything
 * is computed from all of it each time, so a decision that comes late also
 * corrects the days after it (BR-01).
 */
import { addDays } from "./calendar";
import { CheckIn, CheckInStatus, weekOf } from "./checkIn";
import { Frequency } from "./challengeSettings";
import { weekTarget } from "./closing";

export interface ScoringRules {
  /** Weeks count from here. */
  firstDay: string;
  /** See `firstCountedDay`; later than `firstDay` in a late start. */
  firstCountedDay: string;
  frequency: Frequency;
  scoring: { approvedPoints: number; streakBonusCap: number; perfectBonus: number };
}

export type ScoredCheckIn = Pick<CheckIn, "dayKey" | "status" | "deadlineMs">;

export interface Standing {
  /** Without the bonus for a perfect challenge, which only the end gives (BR-14). */
  score: number;
  currentStreak: number;
  longestStreak: number;
  approvedCount: number;
  rejectedCount: number;
  missedCount: number;
  penaltyCount: number;
  /** What every check-in is worth, by its day. */
  pointsByDay: ReadonlyMap<string, number>;
}

/** A missed day or a final rejection (BR-03). */
const SETBACK_POINTS = -5;

export const isApproved = (status: CheckInStatus): boolean => status === "approved" || status === "auto_approved";

/** BR-02: nothing can change this rejection any more. */
export const isFinalRejection = (c: Pick<CheckIn, "status" | "deadlineMs">): boolean =>
  c.status === "rejected" && c.deadlineMs === null;

export function standingOf(
  rules: ScoringRules,
  checkIns: readonly ScoredCheckIn[],
  penalties: readonly { points: number; isWaived: boolean }[],
  closedThrough: string | null,
): Standing {
  const { approvedPoints, streakBonusCap } = rules.scoring;
  const sorted = [...checkIns].sort((a, b) => a.dayKey.localeCompare(b.dayKey));
  const pointsByDay = new Map<string, number>();
  let score = 0;
  let currentStreak = 0;
  let longestStreak = 0;
  let approvedCount = 0;
  let rejectedCount = 0;
  let missedCount = 0;

  const give = (c: ScoredCheckIn, points: number) => {
    pointsByDay.set(c.dayKey, points);
    score += points;
  };
  /** Lengthens the streak and returns the bonus for it. */
  const extend = (): number => {
    currentStreak++;
    longestStreak = Math.max(longestStreak, currentStreak);
    return Math.min(currentStreak, streakBonusCap);
  };
  const setback = (c: ScoredCheckIn) => {
    if (c.status === "missed") missedCount++;
    else rejectedCount++;
    give(c, SETBACK_POINTS);
  };
  const isSetback = (c: ScoredCheckIn) => c.status === "missed" || isFinalRejection(c);

  if (rules.frequency.type === "daily") {
    for (const c of sorted) {
      if (isApproved(c.status)) {
        approvedCount++;
        give(c, approvedPoints + extend());
      } else if (isSetback(c)) {
        setback(c);
        currentStreak = 0;
      } else {
        give(c, 0);
      }
    }
  } else {
    const { timesPerWeek } = rules.frequency;
    const lastSent = sorted.at(-1)?.dayKey ?? "";
    const lastDay = closedThrough !== null && closedThrough > lastSent ? closedThrough : lastSent;
    for (
      let week = weekOf(rules.firstDay, rules.firstDay);
      week.first <= lastDay;
      week = weekOf(rules.firstDay, addDays(week.last, 1))
    ) {
      const target = weekTarget(timesPerWeek, week, rules.firstCountedDay);
      let reached = 0;
      let isUnresolved = false;
      for (const c of sorted.filter(({ dayKey }) => dayKey >= week.first && dayKey <= week.last)) {
        if (isSetback(c)) {
          setback(c);
        } else if (!isApproved(c.status)) {
          isUnresolved = true;
          give(c, 0);
        } else if (target === 0) {
          // Nothing was asked for, so the streak is not involved (BR-05).
          approvedCount++;
          give(c, approvedPoints);
        } else if (reached < target) {
          reached++;
          approvedCount++;
          give(c, approvedPoints + (reached === target ? extend() : 0));
        } else {
          give(c, 0);
        }
      }
      const isClosed = closedThrough !== null && week.last <= closedThrough;
      if (isClosed && !isUnresolved && reached < target) currentStreak = 0;
    }
  }

  const counted = penalties.filter((p) => !p.isWaived);
  return {
    score: counted.reduce((sum, p) => sum - p.points, score),
    currentStreak,
    longestStreak,
    approvedCount,
    rejectedCount,
    missedCount,
    penaltyCount: counted.length,
    pointsByDay,
  };
}
