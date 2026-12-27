/**
 * Who may do what with a penalty (modules/leaderboard-penalties §6.3). The app
 * has the same table; both run test/fixtures/penalty_actions.json.
 */
import { Actor } from "./checkIn";
import { CheckInError } from "./checkInError";

export type PenaltyType = "points" | "social" | "both";
export type PenaltyStatus = "applied" | "pending" | "proof_submitted" | "completed" | "waived";
export type PenaltyAction = "submit_proof" | "complete" | "waive";

export interface Penalty {
  userId: string;
  type: PenaltyType;
  status: PenaltyStatus;
}

export interface PenaltyChallenge {
  status: string;
  moderatorId: string;
  moderatorAccepted: boolean;
}

/** `isAdmin` is the token claim `role == "admin"`. */
export type PenaltyActor = Actor & { isAdmin: boolean };

/** The person, whatever state the penalty is in. */
function isEntitled(action: PenaltyAction, p: Penalty, c: PenaltyChallenge, me: PenaltyActor): boolean {
  if (action === "submit_proof") return me.uid === p.userId && me.isPlayer;
  const isModerator = c.moderatorId === me.uid && c.moderatorAccepted;
  // BR-22: nobody settles their own.
  return me.uid !== p.userId && (isModerator || me.isAdmin);
}

function isOpenFor(action: PenaltyAction, p: Penalty, c: PenaltyChallenge): boolean {
  // Nothing to do but to give the points back, which a finished challenge does not (BR-21).
  if (p.type === "points") return action === "waive" && p.status === "applied" && c.status === "active";
  if (c.status !== "active" && c.status !== "completed") return false;
  return p.status === "pending" || (action !== "submit_proof" && p.status === "proof_submitted");
}

const ACTIONS: readonly PenaltyAction[] = ["submit_proof", "complete", "waive"];

export function penaltyActions(p: Penalty, c: PenaltyChallenge, me: PenaltyActor): Set<PenaltyAction> {
  return new Set(ACTIONS.filter((action) => isEntitled(action, p, c, me) && isOpenFor(action, p, c)));
}

export function requirePenaltyAction(
  action: PenaltyAction,
  p: Penalty,
  c: PenaltyChallenge,
  me: PenaltyActor,
): void {
  if (!isEntitled(action, p, c, me)) throw new CheckInError("not-allowed");
  if (!isOpenFor(action, p, c)) throw new CheckInError("penalty-closed");
}
