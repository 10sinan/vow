import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { addDays, dayCount, dayKeyOf, isDayKey, startOfDay } from "./calendar";

/** Also run by challenge_schedule_test.dart: app and server must agree. */
const shared = JSON.parse(readFileSync(resolve(__dirname, "../../../test/fixtures/day_starts.json"), "utf8")) as {
  zone: string;
  day: string;
  start: string;
  why: string;
}[];

describe("startOfDay", () => {
  it.each(shared.map((c) => [c.zone, c.day, c.why, c.start]))("%s %s: %s", (zone, day, _why, start) => {
    const ms = startOfDay(day, zone);
    expect(new Date(ms).toISOString()).toBe(new Date(start).toISOString());
    expect(dayKeyOf(ms, zone)).toBe(day);
    expect(dayKeyOf(ms - 1, zone)).toBe(addDays(day, -1));
  });

  it("holds for every day of a year in zones with odd changes", () => {
    for (const zone of ["America/Santiago", "Africa/Cairo", "America/Havana", "Asia/Beirut", "Atlantic/Azores"]) {
      for (let day = "20270101"; day < "20280101"; day = addDays(day, 1)) {
        const ms = startOfDay(day, zone);
        expect([dayKeyOf(ms - 1, zone), dayKeyOf(ms, zone)]).toEqual([addDays(day, -1), day]);
      }
    }
  });
});

describe("days", () => {
  it("counts calendar days, both ends included", () => {
    expect(dayCount("20270328", "20270328")).toBe(1);
    expect(dayCount("20270327", "20270329")).toBe(3);
    expect(dayCount("20270101", "20270331")).toBe(90);
    expect(dayCount("20270102", "20270101")).toBe(0);
  });

  it("adds days across months and years", () => {
    expect(addDays("20271231", 1)).toBe("20280101");
    expect(addDays("20280228", 1)).toBe("20280229");
    expect(addDays("20270301", -1)).toBe("20270228");
  });

  it.each(["20270229", "20271301", "2027010", "202701011", "2027-1-1", "", null, 20270101])("%p is not a day", (v) => {
    expect(isDayKey(v)).toBe(false);
  });
});
