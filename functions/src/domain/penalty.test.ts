import cases from "../../../test/fixtures/penalty_actions.json";
import { CheckInError } from "./checkInError";
import {
  Penalty,
  PenaltyAction,
  penaltyActions,
  PenaltyActor,
  PenaltyChallenge,
  requirePenaltyAction,
} from "./penalty";

interface Case {
  why: string;
  penalty: Penalty;
  challenge: PenaltyChallenge;
  me: PenaltyActor;
  actions: PenaltyAction[];
}

const ALL: PenaltyAction[] = ["submit_proof", "complete", "waive"];

describe("penaltyActions (§6.3)", () => {
  it.each(cases as Case[])("$why", ({ penalty, challenge, me, actions }) => {
    expect([...penaltyActions(penalty, challenge, me)].sort()).toEqual([...actions].sort());
    for (const action of ALL) {
      const run = () => requirePenaltyAction(action, penalty, challenge, me);
      if (actions.includes(action)) expect(run).not.toThrow();
      else expect(run).toThrow(CheckInError);
    }
  });
});

describe("requirePenaltyAction (§11)", () => {
  const penalty: Penalty = { userId: "ali", type: "social", status: "pending" };
  const challenge: PenaltyChallenge = { status: "active", moderatorId: "mod", moderatorAccepted: true };
  const player = { uid: "ali", isPlayer: true, isAdmin: false };
  const moderator = { uid: "mod", isPlayer: false, isAdmin: false };

  it.each<[string, PenaltyAction, Penalty, PenaltyChallenge, PenaltyActor]>([
    ["not-allowed", "complete", penalty, challenge, player],
    ["not-allowed", "submit_proof", penalty, challenge, moderator],
    // The person comes first: a stranger learns nothing about the penalty.
    ["not-allowed", "waive", { ...penalty, status: "waived" }, challenge, player],
    ["penalty-closed", "complete", { ...penalty, status: "waived" }, challenge, moderator],
    ["penalty-closed", "submit_proof", { ...penalty, type: "points", status: "applied" }, challenge, player],
    ["penalty-closed", "waive", penalty, { ...challenge, status: "frozen" }, moderator],
  ])("%s for %s", (code, action, p, c, me) => {
    expect(() => requirePenaltyAction(action, p, c, me)).toThrow(code);
  });
});
