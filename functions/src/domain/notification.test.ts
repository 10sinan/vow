import {
  challengeNotificationId,
  commentNotificationId,
  badgeNotificationId,
  decisionNotificationId,
  decisionType,
  friendNotificationId,
  inviteNotificationId,
  penaltyNotificationId,
  refreshOf,
} from "./notification";
import { Decision } from "./checkIn";

describe("IDs (modules/notifications §5)", () => {
  it("one per subject and recipient", () => {
    expect(friendNotificationId("friend_request", "ali", "bob")).toBe("friend_request_ali_bob");
    expect(friendNotificationId("friend_accepted", "bob", "ali")).toBe("friend_accepted_bob_ali");
    expect(inviteNotificationId("c1", "ali")).toBe("invite_c1_ali");
    expect(challengeNotificationId("challenge_started", "c1", "ali")).toBe("challenge_started_c1_ali");
    expect(challengeNotificationId("review_pending", "c1", "mod")).toBe("review_pending_c1_mod");
    expect(decisionNotificationId("c1_ali_20270112")).toBe("decision_c1_ali_20270112");
    expect(penaltyNotificationId("c1_ali_20270112")).toBe("penalty_c1_ali_20270112");
    expect(commentNotificationId("k1")).toBe("comment_k1");
    expect(badgeNotificationId("ali_champion_c1")).toBe("badge_ali_champion_c1");
  });
});

describe("decisionType (BR-15)", () => {
  it.each([
    ["approve", "approved", "checkin_approved"],
    ["appeal_approve", "approved", "checkin_approved"],
    ["auto_approve", "auto_approved", "checkin_approved"],
    ["reject", "rejected", "checkin_rejected"],
    ["appeal_reject", "rejected", "checkin_rejected"],
    ["auto_reject", "rejected", "checkin_rejected"],
    ["remove", "rejected", "checkin_rejected"],
    ["request_more_proof", "needs_more_proof", "more_proof_requested"],
    // Is recorded in the log, but is not a decision.
    ["appeal", "appealed", null],
  ] as const)("%s", (decision, status, type) => {
    expect(decisionType(decision, status)).toBe(type);
  });

  it("a rejection stays until the appeal is decided", () => {
    expect(decisionType("reject", "appealed")).toBe("checkin_rejected");
    expect(decisionType("auto_reject", "appealed")).toBe("checkin_rejected");
  });

  it("the request for more proof ends when it arrives", () => {
    expect(decisionType("request_more_proof", "pending_review")).toBeNull();
  });

  it("nothing for a decision that is missing or unknown", () => {
    expect(decisionType(undefined, "approved")).toBeNull();
    expect(decisionType("frozen" as Decision, "approved")).toBeNull();
  });
});

describe("refreshOf (§6)", () => {
  const review = (source: string, count: number) => ({ type: "review_pending" as const, source, params: { count } });

  it("another source is something new, the same is not", () => {
    const at = (source: string | null) => ({ type: "checkin_approved" as const, source, params: {} });
    expect(refreshOf(at("r1"), at("r2"))).toBe("renew");
    expect(refreshOf(at("r1"), at("r1"))).toBe("keep");
    expect(refreshOf(at(null), at(null))).toBe("keep");
  });

  it("the queue is new when a later deadline shows up", () => {
    expect(refreshOf(review("1000", 1), review("2000", 2))).toBe("renew");
    // One was deleted, one was sent.
    expect(refreshOf(review("1000", 1), review("2000", 1))).toBe("renew");
    // As numbers: "999" is after "1000" as text.
    expect(refreshOf(review("1000", 1), review("999", 1))).toBe("keep");
  });

  it("only the count changes when some were decided", () => {
    expect(refreshOf(review("2000", 3), review("2000", 2))).toBe("count");
    expect(refreshOf(review("2000", 3), review("1000", 1))).toBe("count");
    expect(refreshOf(review("2000", 3), review("2000", 3))).toBe("keep");
  });

  it("one more is new, even if its deadline is not the latest", () => {
    // Two sent at nearly the same moment may be stored in the other order.
    expect(refreshOf(review("2000", 1), review("2000", 2))).toBe("renew");
  });
});
