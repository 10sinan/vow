import { addDays } from "./calendar";
import { CheckInStatus } from "./checkIn";
import { Frequency } from "./challengeSettings";
import { isFinalRejection, ScoredCheckIn, ScoringRules, standingOf } from "./scoring";

const FIRST = "20270101";
const rules = (frequency: Frequency = { type: "daily" }, firstCountedDay = FIRST): ScoringRules => ({
  firstDay: FIRST,
  firstCountedDay,
  frequency,
  scoring: { approvedPoints: 10, streakBonusCap: 10, perfectBonus: 50 },
});

/**
 * A approved, a automatically, M missed, R final rejection, O waiting, N needs more proof, P appealed,
 * r rejection that can still be appealed, - nothing.
 */
const KINDS: Record<string, [CheckInStatus, number | null]> = {
  A: ["approved", null],
  M: ["missed", null],
  R: ["rejected", null],
  O: ["pending_review", 1],
  r: ["rejected", 1],
  a: ["auto_approved", null],
  N: ["needs_more_proof", 1],
  P: ["appealed", 1],
};
const checkInsOf = (days: string): ScoredCheckIn[] =>
  days.split(" ").flatMap((kind, i) => {
    const known = KINDS[kind];
    return known ? [{ dayKey: addDays(FIRST, i), status: known[0], deadlineMs: known[1] }] : [];
  });
/** All the days are closed. */
const closed = (days: string) => addDays(FIRST, days.split(" ").length - 1);
const run = (days: string, penalties: { points: number; isWaived: boolean }[] = []) =>
  standingOf(rules(), checkInsOf(days), penalties, closed(days));
const weekly = (timesPerWeek: number, days: string, countedFrom = FIRST, closedThrough: string | null = closed(days)) =>
  standingOf(rules({ type: "weekly", timesPerWeek }, countedFrom), checkInsOf(days), [], closedThrough);

describe("isFinalRejection (BR-02)", () => {
  it("is a rejection without a deadline", () => {
    expect(isFinalRejection({ status: "rejected", deadlineMs: null })).toBe(true);
    expect(isFinalRejection({ status: "rejected", deadlineMs: 1 })).toBe(false);
    expect(isFinalRejection({ status: "approved", deadlineMs: null })).toBe(false);
  });
});

describe("standingOf, daily (BR-03, BR-04)", () => {
  it("adds the streak to every approved day", () => {
    const standing = run("A A A");
    expect(standing).toMatchObject({ score: 36, currentStreak: 3, longestStreak: 3, approvedCount: 3 });
    expect([...standing.pointsByDay.values()]).toEqual([11, 12, 13]);
  });

  it("an automatic approval counts like any other", () => {
    const one: ScoredCheckIn = { dayKey: FIRST, status: "auto_approved", deadlineMs: null };
    expect(standingOf(rules(), [one], [], null)).toMatchObject({ score: 11, approvedCount: 1 });
  });

  it("a missed day costs 5 and ends the streak", () =>
    expect(run("A M A")).toMatchObject({ score: 17, currentStreak: 1, longestStreak: 1, missedCount: 1 }));

  it.each(["A O A", "A r A", "A - A"])("what is not final or not there changes nothing: %s", (days) =>
    expect(run(days)).toMatchObject({ score: 23, currentStreak: 2, rejectedCount: 0, missedCount: 0 }),
  );

  it("a late rejection also corrects the days after it", () =>
    expect(run("A R A")).toMatchObject({ score: 17, currentStreak: 1, rejectedCount: 1 }));

  it("goes by the day, not by the order the check-ins come in", () =>
    expect(standingOf(rules(), checkInsOf("A M A").reverse(), [], null)).toMatchObject({ score: 17 }));

  it("caps the bonus at 10", () => {
    const standing = run("A ".repeat(12).trim());
    expect(standing.pointsByDay.get("20270112")).toBe(20);
    expect(standing).toMatchObject({ currentStreak: 12, longestStreak: 12 });
  });

  it("only penalties that were not waived count, and the score can be negative", () =>
    expect(
      run("M", [
        { points: 5, isWaived: false },
        { points: 7, isWaived: true },
      ]),
    ).toMatchObject({ score: -10, penaltyCount: 1 }));
});

describe("standingOf, weekly (BR-05)", () => {
  it("the approval that reaches the target gets the bonus", () => {
    const standing = weekly(3, "A - A - A - -");
    expect(standing).toMatchObject({ score: 31, currentStreak: 1, approvedCount: 3 });
    expect([...standing.pointsByDay.values()]).toEqual([10, 10, 11]);
  });

  it("more than the target earns nothing", () => {
    const standing = weekly(2, "A A A - - - -");
    expect(standing).toMatchObject({ score: 21, approvedCount: 2 });
    expect(standing.pointsByDay.get("20270103")).toBe(0);
  });

  it("the bonus grows with the weeks in a row", () =>
    expect(weekly(1, "A - - - - - - A - - - - - -")).toMatchObject({ score: 23, currentStreak: 2 }));

  it("a week ends the streak only when it is closed and nothing is open", () => {
    expect(weekly(1, "A - - - - - - O - - - - - -").currentStreak).toBe(1);
    expect(weekly(1, "A - - - - - - r - - - - - -").currentStreak).toBe(1);
    expect(weekly(1, "A - - - - - - R - - - - - -").currentStreak).toBe(0);
    expect(weekly(1, "A - - - - - - M - - - - - -").currentStreak).toBe(0);
    expect(weekly(1, "A - - - - - - N - - - - - -").currentStreak).toBe(1);
    expect(weekly(1, "A - - - - - - P - - - - - -").currentStreak).toBe(1);
    // The second week is not over yet.
    expect(weekly(1, "A - - - - - - R - - - - - -", FIRST, "20270113").currentStreak).toBe(1);
  });

  it("an automatic approval counts like any other", () =>
    expect(weekly(2, "A a - - - - -")).toMatchObject({ score: 21, currentStreak: 1, approvedCount: 2 }));

  it("a rejection in a week that reaches the target costs 5 but not the streak", () =>
    expect(weekly(1, "R A - - - - -")).toMatchObject({ score: 6, currentStreak: 1, rejectedCount: 1 }));

  it("D15: a late start shortens the target of that week", () =>
    expect(weekly(6, "- - A A A A A", "20270103")).toMatchObject({ score: 51, currentStreak: 1, approvedCount: 5 }));

  it("D15: with a target of 0 approvals earn 10 and leave the streak alone", () => {
    const standing = weekly(2, "A A - - - - - A - - - - - -", "20270108");
    // Week one: nothing counts. Week two: one of two, then over.
    expect(standing).toMatchObject({ score: 30, approvedCount: 3, currentStreak: 0, longestStreak: 0 });
  });

  it("D15: a proof sent on an uncounted day earns points and counts for the week", () =>
    expect(weekly(3, "A A - - - - -", "20270106")).toMatchObject({ score: 21, approvedCount: 2, currentStreak: 1 }));
});
