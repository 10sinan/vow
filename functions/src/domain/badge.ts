/** Which badges somebody has earned (modules/badges-comments BR-13…15). */
export type CriteriaType = "streak" | "challenges_completed" | "perfect_challenge" | "wins" | "moderated";

export interface BadgeDefinition {
  id: string;
  criteria: { type: CriteriaType; threshold: number };
}

export interface BadgeProgress {
  /** Over all challenges; a type that is left out is not looked at. */
  counts: Partial<Record<CriteriaType, number>>;
  /** What was achieved in the challenge that has just ended. */
  here: readonly CriteriaType[];
}

/** BR-15: earned anew in every challenge. */
export const isRepeatable = ({ criteria: { type, threshold } }: BadgeDefinition): boolean =>
  (type === "wins" || type === "perfect_challenge") && threshold === 1;

export const earnedBadges = <T extends BadgeDefinition>(definitions: readonly T[], { counts, here }: BadgeProgress): T[] =>
  definitions.filter((d) =>
    isRepeatable(d) ? here.includes(d.criteria.type) : (counts[d.criteria.type] ?? 0) >= d.criteria.threshold,
  );

/** The same ID for the same achievement, so nobody gets it twice (docs/04 §3.12). */
export const userBadgeIdOf = (uid: string, badge: BadgeDefinition, challengeId: string | null): string =>
  isRepeatable(badge) ? `${uid}_${badge.id}_${challengeId}` : `${uid}_${badge.id}`;
