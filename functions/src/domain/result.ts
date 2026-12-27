/** How a challenge ends (modules/leaderboard-penalties BR-14, BR-15). */
import { Standing } from "./scoring";

export type RankedPlayer = { uid: string } & Pick<
  Standing,
  "score" | "longestStreak" | "approvedCount" | "missedCount" | "rejectedCount"
>;

export interface PlayerResult {
  uid: string;
  /** With the bonus. */
  score: number;
  perfectBonus: number;
  rank: number;
  isWinner: boolean;
}

/**
 * The final table from top to bottom. `players` come in the order they joined,
 * which decides who is listed first among equals but not the rank.
 */
export function resultOf(players: readonly RankedPlayer[], perfectBonus: number): PlayerResult[] {
  const compare = (a: RankedPlayer, b: RankedPlayer) =>
    b.score - a.score || b.longestStreak - a.longestStreak || b.approvedCount - a.approvedCount;
  const table = players
    .map((p) => {
      const isPerfect = p.missedCount === 0 && p.rejectedCount === 0 && p.approvedCount > 0;
      const bonus = isPerfect ? perfectBonus : 0;
      return { ...p, score: p.score + bonus, bonus };
    })
    .sort(compare);
  const ranks: number[] = [];
  table.forEach((row, i) => ranks.push(i > 0 && compare(table[i - 1], row) === 0 ? ranks[i - 1] : i + 1));
  // D12: without an approval nobody wins; the best ranked one who has one does.
  const winning = ranks[table.findIndex((row) => row.approvedCount > 0)];
  return table.map((row, i) => ({
    uid: row.uid,
    score: row.score,
    perfectBonus: row.bonus,
    rank: ranks[i],
    isWinner: row.approvedCount > 0 && ranks[i] === winning,
  }));
}
