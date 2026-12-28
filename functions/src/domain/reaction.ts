/** Emoji reactions to a check-in (modules/badges-comments BR-10, BR-11). */
import { CheckInError } from "./checkInError";

/** The names that are stored; the app knows the emojis. */
export const REACTIONS = ["fire", "clap", "strong", "laugh", "wow"] as const;
export type Reaction = (typeof REACTIONS)[number];

/** `null` takes the reaction back. */
export function reactionFrom(value: unknown): Reaction | null {
  if (value === null) return null;
  const reaction = REACTIONS.find((name) => name === value);
  if (!reaction) throw new CheckInError("invalid-content", { field: "reaction" });
  return reaction;
}

/** The person comes first: a stranger learns nothing about the challenge. */
export function requireCanReact(
  challenge: { status: string },
  ownerId: string,
  me: { uid: string; isMember: boolean },
): void {
  if (!me.isMember || me.uid === ownerId) throw new CheckInError("not-allowed");
  if (challenge.status !== "active" && challenge.status !== "completed") {
    throw new CheckInError("challenge-not-active");
  }
}
