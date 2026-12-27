import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { RankedPlayer, resultOf } from "./result";

/**
 * Also run by the app's leaderboard test: app and server must agree on order
 * and ranks. `players` are in the order they joined, `expected` is the table
 * from top to bottom. There is no perfect bonus in these cases, only the
 * server adds it.
 */
const shared = JSON.parse(readFileSync(resolve(__dirname, "../../../test/fixtures/rankings.json"), "utf8")) as {
  why: string;
  players: { uid: string; joinedAt: string; score: number; longestStreak: number; approvedCount: number }[];
  expected: { uid: string; rank: number; isWinner: boolean }[];
}[];

const player = (uid: string, change: Partial<RankedPlayer> = {}): RankedPlayer => ({
  uid,
  score: 0,
  longestStreak: 0,
  approvedCount: 0,
  missedCount: 0,
  rejectedCount: 0,
  ...change,
});

describe("resultOf (BR-14, BR-15)", () => {
  it.each(shared.map((c) => [c.why, c] as const))("%s", (_why, { players, expected }) => {
    const result = resultOf(
      players.map((p) => player(p.uid, p)),
      0,
    );
    expect(result.map(({ uid, rank, isWinner }) => ({ uid, rank, isWinner }))).toEqual(expected);
  });

  it("adds the perfect bonus before ranking: no miss, no rejection, at least one approval", () => {
    const result = resultOf(
      [
        player("missed", { score: 30, approvedCount: 3, missedCount: 1 }),
        player("rejected", { score: 29, approvedCount: 3, rejectedCount: 1 }),
        player("idle", { score: 0 }),
        player("perfect", { score: 23, approvedCount: 2 }),
      ],
      50,
    );
    expect(result.map((r) => [r.uid, r.score, r.perfectBonus, r.rank, r.isWinner])).toEqual([
      ["perfect", 73, 50, 1, true],
      ["missed", 30, 0, 2, false],
      ["rejected", 29, 0, 3, false],
      ["idle", 0, 0, 4, false],
    ]);
  });

  it("nobody left, nothing to rank", () => expect(resultOf([], 50)).toEqual([]));
});
