import { addDays } from "./calendar";
import { addApprovedDay, currentOf, EMPTY_STREAK, GlobalStreak } from "./globalStreak";

const add = (...days: string[]): GlobalStreak => days.reduce(addApprovedDay, EMPTY_STREAK);

describe("global streak (BR-24)", () => {
  it("counts consecutive days, a gap starts anew", () => {
    const streak = add("20270101", "20270102", "20270104");
    expect(currentOf(streak)).toBe(1);
    expect(streak).toEqual({
      runs: [
        { first: "20270101", last: "20270102" },
        { first: "20270104", last: "20270104" },
      ],
      longest: 2,
    });
  });

  it("a late approval joins two runs", () => {
    const streak = add("20270101", "20270102", "20270104", "20270103");
    expect(currentOf(streak)).toBe(4);
    expect(streak.longest).toBe(4);
  });

  it("the same day twice changes nothing", () => {
    const streak = add("20270101", "20270102");
    expect(addApprovedDay(streak, "20270101")).toEqual(streak);
    expect(addApprovedDay(streak, "20270102")).toEqual(streak);
  });

  it("forgets runs that ended more than 30 days before the last day, but keeps the longest", () => {
    const old = add("20270101", "20270102", "20270103");
    expect(addApprovedDay(old, addDays("20270103", 30)).runs).toHaveLength(2);
    expect(addApprovedDay(old, addDays("20270103", 31))).toEqual({
      runs: [{ first: "20270203", last: "20270203" }],
      longest: 3,
    });
  });

  it("never cuts a long run", () => {
    let streak = EMPTY_STREAK;
    for (let i = 0; i < 45; i++) streak = addApprovedDay(streak, addDays("20270101", i));
    expect(streak.runs).toEqual([{ first: "20270101", last: "20270214" }]);
    expect(currentOf(streak)).toBe(45);
  });

  it("is 0 without any day", () => expect(currentOf(EMPTY_STREAK)).toBe(0));
});
