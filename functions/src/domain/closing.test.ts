import { addDays, startOfDay } from "./calendar";
import { Frequency } from "./challengeSettings";
import { CLOSE_GRACE_MS, ClosingChallenge, firstCountedDay, lastClosedDay, missedDays, weekTarget } from "./closing";

const ZONE = "Europe/Istanbul";
const HOUR = 3_600_000;
const MINUTE = 60_000;

const challenge = (change: Partial<ClosingChallenge> = {}, days = 14, zone = ZONE, first = "20270111"): ClosingChallenge => ({
  startMs: startOfDay(first, zone),
  endMs: startOfDay(addDays(first, days), zone),
  startedAtMs: startOfDay(first, zone),
  timezone: zone,
  frequency: { type: "daily" },
  checkInWindow: { startMinute: 300, endMinute: 1380 },
  ...change,
});
const at = (day: string, hour: number, minute = 0, zone = ZONE) =>
  startOfDay(day, zone) + hour * HOUR + minute * MINUTE;
const on = (...days: string[]) => days.map((dayKey) => ({ dayKey }));

describe("lastClosedDay (BR-08)", () => {
  it.each([
    ["Europe/Istanbul", "20270111"],
    // The clock moves forward on the 28th of March.
    ["Europe/Berlin", "20270328"],
    ["Europe/Berlin", "20271031"],
  ])("%s %s: closes 5 minutes after the day is over", (zone, day) => {
    const c = challenge({}, 3, zone, day);
    const midnight = startOfDay(addDays(day, 1), zone);
    expect(CLOSE_GRACE_MS).toBe(5 * MINUTE);
    expect(lastClosedDay(c, midnight + CLOSE_GRACE_MS - 1)).toBeNull();
    expect(lastClosedDay(c, midnight + CLOSE_GRACE_MS)).toBe(day);
  });

  it("does not go past the last day", () => {
    expect(lastClosedDay(challenge({}, 3), at("20270301", 12))).toBe("20270113");
  });

  it("is nothing before the start", () => {
    expect(lastClosedDay(challenge(), at("20270101", 12))).toBeNull();
  });
});

describe("firstCountedDay (BR-09, D10, D15)", () => {
  it.each([
    ["at the start", at("20270111", 0), "20270111"],
    ["an hour after the window opened", at("20270111", 6, 0), "20270111"],
    ["more than an hour after", at("20270111", 6, 1), "20270112"],
    ["days late, in time that day", at("20270114", 4, 0), "20270114"],
    ["days late, too late that day", at("20270114", 12, 0), "20270115"],
  ])("started %s", (_why, startedAtMs, day) => {
    expect(firstCountedDay(challenge({ startedAtMs }))).toBe(day);
  });

  it.each([[14, "20260308"], [61, "20260309"]])(
    "%i minutes into a day that begins at 01:00 with the window already open",
    (minutes, day) => {
      const zone = "America/Havana";
      const c = challenge({ checkInWindow: { startMinute: 0, endMinute: 1439 } }, 7, zone, "20260308");
      expect(firstCountedDay({ ...c, startedAtMs: c.startMs + minutes * MINUTE })).toBe(day);
    },
  );

  it("a day whose window was already over does not count", () => {
    const short = { startMinute: 300, endMinute: 330 };
    expect(firstCountedDay(challenge({ startedAtMs: at("20270111", 5, 30), checkInWindow: short }))).toBe("20270111");
    expect(firstCountedDay(challenge({ startedAtMs: at("20270111", 5, 31), checkInWindow: short }))).toBe("20270112");
  });
});

describe("weekTarget (D15)", () => {
  const week = { first: "20270111", last: "20270117" };
  it.each([
    ["20270101", 6],
    ["20270111", 6],
    ["20270113", 5],
    ["20270117", 1],
    ["20270118", 0],
    ["20270125", 0],
  ])("counted from %s: %p", (countedFrom, target) => {
    expect(weekTarget(6, week, countedFrom)).toBe(target);
  });
});

describe("missedDays, daily", () => {
  it("every closed day without a check-in, however long the scheduler was away", () => {
    expect(missedDays(challenge(), null, "20270113", on())).toEqual(["20270111", "20270112", "20270113"]);
    expect(missedDays(challenge(), null, "20270114", on("20270112", "20270114"))).toEqual(["20270111", "20270113"]);
  });

  it("only what was not closed before", () => {
    expect(missedDays(challenge(), "20270112", "20270113", on())).toEqual(["20270113"]);
    expect(missedDays(challenge(), "20270113", "20270113", on())).toEqual([]);
  });

  it("nothing before the first counted day", () => {
    const late = challenge({ startedAtMs: at("20270113", 12) });
    expect(missedDays(late, null, "20270115", on())).toEqual(["20270114", "20270115"]);
    expect(missedDays(late, null, "20270112", on())).toEqual([]);
  });
});

describe("missedDays, weekly (D2)", () => {
  const weekly = (timesPerWeek: number): Frequency => ({ type: "weekly", timesPerWeek });
  const c = challenge({ frequency: weekly(3) });

  it("waits for the week to end", () => {
    expect(missedDays(c, null, "20270116", on())).toEqual([]);
  });

  it("the last empty days, as many as are missing", () => {
    // Whatever became of them, two were sent.
    expect(missedDays(c, "20270116", "20270117", on("20270111", "20270117"))).toEqual(["20270116"]);
    expect(missedDays(c, null, "20270117", on())).toEqual(["20270115", "20270116", "20270117"]);
    expect(missedDays(c, null, "20270117", on("20270111", "20270112", "20270113"))).toEqual([]);
  });

  it("several weeks at once", () => {
    expect(missedDays(c, "20270113", "20270124", on("20270111", "20270112"))).toEqual([
      "20270117",
      "20270122",
      "20270123",
      "20270124",
    ]);
  });

  it("a week is not looked at again", () => {
    expect(missedDays(c, "20270117", "20270120", on())).toEqual([]);
  });

  it("D15: the target is not more than the counted days, which alone can be missed", () => {
    const late = challenge({ frequency: weekly(6), startedAtMs: at("20270113", 0) });
    expect(missedDays(late, null, "20270117", on())).toEqual([
      "20270113",
      "20270114",
      "20270115",
      "20270116",
      "20270117",
    ]);
    // Sent on the start day, which does not count: still one of the five.
    const uncounted = challenge({ frequency: weekly(6), startedAtMs: at("20270112", 12) });
    expect(missedDays(uncounted, null, "20270117", on("20270112"))).toEqual([
      "20270114",
      "20270115",
      "20270116",
      "20270117",
    ]);
  });
});
