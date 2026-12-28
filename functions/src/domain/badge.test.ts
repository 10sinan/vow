import definitions from "../../scripts/badges.json";
import { BadgeDefinition, BadgeProgress, earnedBadges, isRepeatable, userBadgeIdOf } from "./badge";

const starters: BadgeDefinition[] = definitions.map((d) => ({
  id: d.slug,
  criteria: d.criteria as BadgeDefinition["criteria"],
}));
const progress = (counts: BadgeProgress["counts"], here: BadgeProgress["here"] = []): BadgeProgress => ({ counts, here });
const earned = (p: BadgeProgress, from = starters) => earnedBadges(from, p).map((d) => d.id);

describe("the starter badges (badges-comments BR-13)", () => {
  it("are the six of FR-BD-03", () => {
    expect(definitions.map((d) => [d.slug, d.criteria.type, d.criteria.threshold, d.tier, d.icon])).toEqual([
      ["first-challenge", "challenges_completed", 1, "bronze", "flag"],
      ["streak-7", "streak", 7, "bronze", "local_fire_department"],
      ["streak-30", "streak", 30, "gold", "whatshot"],
      ["perfect-challenge", "perfect_challenge", 1, "silver", "verified"],
      ["champion", "wins", 1, "gold", "emoji_events"],
      ["fair-moderator", "moderated", 10, "silver", "gavel"],
    ]);
  });

  it.each<[string, BadgeProgress, string[]]>([
    ["nothing yet", progress({ challenges_completed: 0, wins: 0, perfect_challenge: 0 }), []],
    ["the first challenge", progress({ challenges_completed: 1 }), ["first-challenge"]],
    ["6 days", progress({ streak: 6 }), []],
    ["7 days", progress({ streak: 7 }), ["streak-7"]],
    ["29 days", progress({ streak: 29 }), ["streak-7"]],
    ["30 days, also in one jump", progress({ streak: 30 }), ["streak-7", "streak-30"]],
    ["9 challenges moderated", progress({ moderated: 9 }), []],
    ["10 challenges moderated", progress({ moderated: 10 }), ["fair-moderator"]],
    ["won here", progress({ challenges_completed: 1, wins: 1 }, ["wins"]), ["first-challenge", "champion"]],
    ["perfect here", progress({ perfect_challenge: 2 }, ["perfect_challenge"]), ["perfect-challenge"]],
    // Earned there already; this challenge adds nothing.
    ["won before, not here", progress({ wins: 3 }), []],
  ])("%s", (_why, p, ids) => expect(earned(p)).toEqual(ids));
});

describe("what repeats (BR-15)", () => {
  const of = (type: BadgeDefinition["criteria"]["type"], threshold: number): BadgeDefinition => ({
    id: "b",
    criteria: { type, threshold },
  });

  it("wins and perfect challenges with threshold 1", () => {
    expect([of("wins", 1), of("perfect_challenge", 1)].map(isRepeatable)).toEqual([true, true]);
    expect(
      [of("wins", 5), of("perfect_challenge", 2), of("challenges_completed", 1), of("moderated", 1), of("streak", 1)].map(
        isRepeatable,
      ),
    ).toEqual([false, false, false, false, false]);
  });

  it("only those carry the challenge in their ID", () => {
    expect(userBadgeIdOf("ali", of("wins", 1), "c1")).toBe("ali_b_c1");
    expect(userBadgeIdOf("ali", of("wins", 5), "c1")).toBe("ali_b");
    expect(userBadgeIdOf("ali", of("streak", 7), null)).toBe("ali_b");
  });

  it("a higher threshold counts all challenges", () => {
    expect(earned(progress({ wins: 4 }, ["wins"]), [of("wins", 5)])).toEqual([]);
    expect(earned(progress({ wins: 5 }), [of("wins", 5)])).toEqual(["b"]);
  });
});
