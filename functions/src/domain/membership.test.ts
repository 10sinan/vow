import { ChallengeError } from "./challengeError";
import {
  acceptInvite,
  changeModerator,
  declineInvite,
  forgetAccount,
  Invite,
  invitePlayer,
  joinByCode,
  leave,
  memberIdsOf,
  Membership,
  Participant,
  playersOf,
  publish,
  removePlayer,
  startBlocker,
  withdrawInvite,
  replaceModerator,
} from "./membership";

const draft = { ownerId: "own", moderatorId: "mod", allowModeratorAsPlayer: false, maxParticipants: 4 };
const record = (role: Participant["role"], status: Participant["status"] = "active"): Participant => ({
  role,
  status,
  acceptedTermsVersion: 1,
});
const invite = (status: Invite["status"], role: Invite["role"] = "player", extra: Partial<Invite> = {}): Invite => ({
  role,
  status,
  sendCount: 1,
  declinedRoles: status === "declined" ? [role] : [],
  ...extra,
});

/** A published challenge whose moderator accepted; `ali` plays. */
function world(change: Partial<Membership> = {}): Membership {
  return {
    ...draft,
    moderatorAccepted: true,
    termsVersion: 3,
    participants: new Map([
      ["own", record("player")],
      ["mod", record("moderator")],
      ["ali", record("player")],
    ]),
    invites: new Map([["mod", invite("accepted", "moderator")]]),
    ...change,
  };
}
const withRecords = (m: Membership, ...entries: [string, Participant][]): Membership => ({
  ...m,
  participants: new Map([...m.participants, ...entries]),
});
const withInvites = (m: Membership, ...entries: [string, Invite][]): Membership => ({
  ...m,
  invites: new Map([...m.invites, ...entries]),
});
const roles = (m: Membership) =>
  Object.fromEntries([...m.participants].map(([uid, p]) => [uid, p.status === "active" ? p.role : p.status]));
const codeOf = (run: () => unknown) => {
  try {
    run();
  } catch (error) {
    if (error instanceof ChallengeError) return error.code;
    throw error;
  }
  return null;
};

describe("publish (BR-07, BR-08, BR-09)", () => {
  it("the owner plays, the moderator and the players are invited", () => {
    const m = publish(draft, ["ali", "bob"]);
    expect(roles(m)).toEqual({ own: "player" });
    expect(m.moderatorAccepted).toBe(false);
    expect([...m.invites].map(([uid, i]) => [uid, i.role, i.status, i.sendCount])).toEqual([
      ["mod", "moderator", "pending", 1],
      ["ali", "player", "pending", 1],
      ["bob", "player", "pending", 1],
    ]);
  });

  it("an owner who moderates needs no invite and plays only in player-moderator mode", () => {
    const only = publish({ ...draft, moderatorId: "own" }, []);
    expect([only.moderatorAccepted, only.invites.size, roles(only)]).toEqual([true, 0, { own: "moderator" }]);
    expect([playersOf(only), memberIdsOf(only)]).toEqual([[], ["own"]]);
    const both = publish({ ...draft, moderatorId: "own", allowModeratorAsPlayer: true }, []);
    expect(roles(both)).toEqual({ own: "player" });
  });

  it("the assigned moderator and the owner cannot be invited as players", () => {
    expect(codeOf(() => publish(draft, ["mod"]))).toBe("already-member");
    expect(codeOf(() => publish(draft, ["own"]))).toBe("already-member");
  });
});

describe("invites (BR-11)", () => {
  it("inviting twice changes nothing", () => {
    const once = invitePlayer(world(), "bob");
    expect(invitePlayer(once, "bob")).toBe(once);
  });

  it("a withdrawn invite can be sent again, three times in total", () => {
    let m = world();
    for (let i = 1; i <= 3; i++) {
      m = invitePlayer(m, "bob");
      expect(m.invites.get("bob")).toMatchObject({ status: "pending", sendCount: i });
      m = withdrawInvite(m, "bob");
    }
    expect(codeOf(() => invitePlayer(m, "bob"))).toBe("invite-limit");
  });

  it("a declined invite is final for that role only", () => {
    const m = declineInvite(invitePlayer(world(), "bob"), "bob");
    expect(codeOf(() => invitePlayer(m, "bob"))).toBe("invite-declined");
    const asModerator = changeModerator(m, { moderatorId: "bob", allowModeratorAsPlayer: false });
    expect(asModerator.invites.get("bob")).toEqual({
      role: "moderator",
      status: "pending",
      sendCount: 2,
      declinedRoles: ["player"],
    });
    // ... and is still remembered after the other role.
    const back = changeModerator(asModerator, { moderatorId: "own", allowModeratorAsPlayer: false });
    expect(codeOf(() => invitePlayer(back, "bob"))).toBe("invite-declined");
  });

  it("at most 50 people", () => {
    const many = withInvites(world(), ...Array.from({ length: 49 }, (_, i): [string, Invite] => [`u${i}`, invite("expired")]));
    expect(codeOf(() => invitePlayer(many, "bob"))).toBe("invite-limit");
    // Sending an existing one again needs no new record.
    expect(codeOf(() => invitePlayer(many, "u1"))).toBeNull();
  });

  it("members cannot be invited; removed players can", () => {
    expect(codeOf(() => invitePlayer(world(), "ali"))).toBe("already-member");
    const m = invitePlayer(removePlayer(world(), "ali"), "ali");
    expect(roles(acceptInvite(m, "ali", 3))).toMatchObject({ ali: "player" });
  });

  it("withdrawing: twice is fine, answered and moderator invites are not", () => {
    const m = withInvites(world(), ["bob", invite("pending")], ["eve", invite("accepted")]);
    const once = withdrawInvite(m, "bob");
    expect(once.invites.get("bob")?.status).toBe("expired");
    expect(withdrawInvite(once, "bob")).toBe(once);
    expect(codeOf(() => withdrawInvite(m, "eve"))).toBe("invite-not-found");
    expect(codeOf(() => withdrawInvite(m, "nobody"))).toBe("invite-not-found");
    expect(codeOf(() => withdrawInvite(publish(draft, []), "mod"))).toBe("invite-not-found");
  });
});

describe("answering", () => {
  const invited = () => withInvites(world(), ["bob", invite("pending")]);

  it("accepting records the terms", () => {
    const m = acceptInvite(invited(), "bob", 3);
    expect(m.participants.get("bob")).toEqual({ role: "player", status: "active", acceptedTermsVersion: 3 });
    expect(m.invites.get("bob")?.status).toBe("accepted");
    expect(memberIdsOf(m)).toEqual(["ali", "bob", "mod", "own"]);
  });

  it("refuses old terms, a full challenge, and invites that are not open", () => {
    expect(codeOf(() => acceptInvite(invited(), "bob", 2))).toBe("terms-changed");
    expect(codeOf(() => acceptInvite({ ...invited(), maxParticipants: 2 }, "bob", 3))).toBe("challenge-full");
    expect(codeOf(() => acceptInvite(world(), "bob", 3))).toBe("invite-not-found");
    expect(codeOf(() => acceptInvite(withdrawInvite(invited(), "bob"), "bob", 3))).toBe("invite-not-found");
    expect(codeOf(() => acceptInvite(acceptInvite(invited(), "bob", 3), "bob", 3))).toBe("already-member");
  });

  it("a moderator who does not play needs no seat, one who plays does", () => {
    const full = { ...publish({ ...draft, maxParticipants: 2 }, []) };
    const m = withRecords(full, ["ali", record("player")]);
    expect(roles(acceptInvite(m, "mod", 1))).toEqual({ own: "player", ali: "player", mod: "moderator" });
    expect(codeOf(() => acceptInvite({ ...m, allowModeratorAsPlayer: true }, "mod", 1))).toBe("challenge-full");
  });

  it("a replaced moderator cannot accept", () => {
    const m = { ...publish(draft, []), moderatorId: "bob" };
    expect(codeOf(() => acceptInvite(m, "mod", 1))).toBe("invite-not-found");
  });

  it("declining twice is fine and remembers the role once", () => {
    const m = declineInvite(invited(), "bob");
    expect(m.invites.get("bob")).toMatchObject({ status: "declined", declinedRoles: ["player"] });
    expect(declineInvite(m, "bob")).toBe(m);
    expect(codeOf(() => declineInvite(world(), "bob"))).toBe("invite-not-found");
    expect(codeOf(() => declineInvite(world(), "mod"))).toBe("invite-not-found");
  });
});

describe("joining with the code (BR-13)", () => {
  it("uses up an open player invite", () => {
    const m = joinByCode(withInvites(world(), ["bob", invite("pending")]), "bob", 3);
    expect([roles(m).bob, m.invites.get("bob")?.status]).toEqual(["player", "accepted"]);
  });

  it("after declining, and after leaving", () => {
    expect(roles(joinByCode(withInvites(world(), ["bob", invite("declined")]), "bob", 3)).bob).toBe("player");
    expect(roles(joinByCode(leave(world(), "ali", "pending"), "ali", 3)).ali).toBe("player");
  });

  it("a moderator answers the invite first; after declining they may play", () => {
    const m = publish(draft, []);
    expect(codeOf(() => joinByCode(m, "mod", 1))).toBe("use-moderator-invite");
    const joined = joinByCode(declineInvite(m, "mod"), "mod", 1);
    expect([roles(joined).mod, joined.moderatorAccepted]).toEqual(["player", false]);
  });

  it("refuses members, removed players, old terms and a full challenge", () => {
    expect(codeOf(() => joinByCode(world(), "ali", 3))).toBe("already-member");
    expect(codeOf(() => joinByCode(removePlayer(world(), "ali"), "ali", 3))).toBe("removed-from-challenge");
    expect(codeOf(() => joinByCode(world(), "bob", 1))).toBe("terms-changed");
    expect(codeOf(() => joinByCode({ ...world(), maxParticipants: 2 }, "bob", 3))).toBe("challenge-full");
  });
});

describe("changing the moderator (modules/challenges §6.3)", () => {
  const to = (moderatorId: string, allowModeratorAsPlayer = false) => ({ moderatorId, allowModeratorAsPlayer });

  it("nothing changed", () => {
    const m = world();
    expect(changeModerator(m, to("mod"))).toBe(m);
  });

  it.each([
    [false, "moderator"],
    [true, "player"],
  ])("row 1: the owner takes over (player-moderator: %p) → accepted at once, role %s", (allow, role) => {
    const m = changeModerator(world(), to("own", allow));
    expect(m.moderatorAccepted).toBe(true);
    expect(roles(m).own).toBe(role);
  });

  it("row 2: somebody else → asked first; an owner who moderated plays from now on", () => {
    const owned = publish({ ...draft, moderatorId: "own" }, []);
    const m = changeModerator(owned, to("bob"));
    expect(m.moderatorAccepted).toBe(false);
    expect(m.invites.get("bob")).toMatchObject({ role: "moderator", status: "pending" });
    expect(roles(m)).toEqual({ own: "player" });
  });

  it("row 2: refused when there is no seat for the owner", () => {
    const owned = withRecords(
      publish({ ...draft, moderatorId: "own", maxParticipants: 2 }, []),
      ["ali", record("player")],
      ["eve", record("player")],
    );
    expect(codeOf(() => changeModerator(owned, to("bob")))).toBe("challenge-full");
  });

  it("row 3: a player who is asked plays until they accept", () => {
    const asked = changeModerator(world(), to("ali"));
    expect(roles(asked)).toEqual({ own: "player", ali: "player" });
    const m = acceptInvite(asked, "ali", 3);
    expect([roles(m).ali, playersOf(m), m.moderatorAccepted]).toEqual(["moderator", ["own"], true]);
    const both = acceptInvite(changeModerator(world(), to("ali", true)), "ali", 3);
    expect(roles(both).ali).toBe("player");
  });

  it("row 4: only the mode changed and the owner moderates → role changes at once, if there is a seat", () => {
    const owned = publish({ ...draft, moderatorId: "own", maxParticipants: 2 }, []);
    const m = changeModerator(owned, to("own", true));
    expect([roles(m).own, m.moderatorAccepted]).toEqual(["player", true]);
    expect(roles(changeModerator(m, to("own", false))).own).toBe("moderator");
    const full = withRecords(owned, ["ali", record("player")], ["eve", record("player")]);
    expect(codeOf(() => changeModerator(full, to("own", true)))).toBe("challenge-full");
  });

  it("row 4: only the mode changed → the moderator is asked again and stays meanwhile", () => {
    const m = changeModerator(withInvites(world(), ["mod", invite("accepted", "moderator", { sendCount: 3 })]), to("mod", true));
    expect(m.moderatorAccepted).toBe(false);
    // Does not count towards the limit of three.
    expect(m.invites.get("mod")).toMatchObject({ status: "pending", sendCount: 3 });
    expect(memberIdsOf(m)).toContain("mod");
    expect(roles(m).mod).toBe("moderator");
    const accepted = acceptInvite(m, "mod", 3);
    expect([roles(accepted).mod, accepted.moderatorAccepted]).toEqual(["player", true]);
    expect(codeOf(() => acceptInvite({ ...m, maxParticipants: 2 }, "mod", 3))).toBe("challenge-full");
    // Declining: they did not play, so they are out.
    expect(memberIdsOf(declineInvite(m, "mod"))).toEqual(["ali", "own"]);
  });

  it("row 4: a playing moderator who declines the new mode goes on playing", () => {
    const playing = withRecords({ ...world(), allowModeratorAsPlayer: true }, ["mod", record("player")]);
    const asked = changeModerator(playing, to("mod", false));
    expect(roles(asked).mod).toBe("player");
    const m = declineInvite(asked, "mod");
    expect([roles(m).mod, m.moderatorAccepted]).toEqual(["player", false]);
  });

  it("row 4: somebody who already declined is not asked again", () => {
    const m = changeModerator(declineInvite(publish(draft, []), "mod"), to("mod", true));
    expect([m.invites.get("mod")?.status, m.moderatorAccepted]).toEqual(["declined", false]);
  });

  it("row 5: a moderator who did not play is out", () => {
    const m = changeModerator(world(), to("bob"));
    expect(roles(m)).toEqual({ own: "player", ali: "player" });
    expect(memberIdsOf(m)).toEqual(["ali", "own"]);
  });

  it("row 6: a moderator who also played goes on playing", () => {
    const m = changeModerator(
      withRecords({ ...world(), allowModeratorAsPlayer: true }, ["mod", record("player")]),
      to("bob", true),
    );
    expect(roles(m).mod).toBe("player");
  });

  it("row 7: the old moderator's open invite expires", () => {
    const m = changeModerator(publish(draft, []), to("bob"));
    expect(m.invites.get("mod")?.status).toBe("expired");
  });

  it("row 8: after a no, the challenge waits for a new moderator", () => {
    const m = declineInvite(publish(draft, []), "mod");
    expect([m.moderatorAccepted, m.moderatorId]).toEqual([false, "mod"]);
    expect(codeOf(() => changeModerator(changeModerator(m, to("own")), to("mod")))).toBe("moderator-unavailable");
  });

  it("an open player invite turns into the moderator's", () => {
    const m = changeModerator(withInvites(world(), ["bob", invite("pending")]), to("bob"));
    expect(m.invites.get("bob")).toMatchObject({ role: "moderator", status: "pending", sendCount: 2 });
  });

  it("keeps the terms the owner agreed to", () => {
    expect(changeModerator(world(), to("own")).participants.get("own")?.acceptedTermsVersion).toBe(1);
  });
});

describe("leaving and removing (BR-16)", () => {
  it("before the start the record is gone, afterwards it says so", () => {
    expect(roles(leave(world(), "ali", "pending"))).toEqual({ own: "player", mod: "moderator" });
    const m = leave(world(), "ali", "active");
    expect([roles(m).ali, memberIdsOf(m), playersOf(m)]).toEqual(["left", ["mod", "own"], ["own"]]);
  });

  it("the owner leaves only after the start", () => {
    expect(codeOf(() => leave(world(), "own", "pending"))).toBe("not-allowed");
    expect(roles(leave(world(), "own", "active")).own).toBe("left");
  });

  it("whoever accepted to moderate never leaves, playing or not", () => {
    const playing = withRecords({ ...world(), allowModeratorAsPlayer: true }, ["mod", record("player")]);
    const owned = publish({ ...draft, moderatorId: "own", allowModeratorAsPlayer: true }, []);
    for (const status of ["pending", "active"] as const) {
      expect(codeOf(() => leave(world(), "mod", status))).toBe("not-allowed");
      expect(codeOf(() => leave(playing, "mod", status))).toBe("not-allowed");
      expect(codeOf(() => leave(owned, "own", status))).toBe("not-allowed");
    }
  });

  it("a moderator who only moderates answers the renewed invite instead of leaving", () => {
    const asked = changeModerator(world(), { moderatorId: "mod", allowModeratorAsPlayer: true });
    expect(codeOf(() => leave(asked, "mod", "pending"))).toBe("not-allowed");
  });

  it("a player who has not answered the moderator invite may; the invite counts as declined", () => {
    const m = leave(changeModerator(world(), { moderatorId: "ali", allowModeratorAsPlayer: false }), "ali", "pending");
    expect(m.participants.has("ali")).toBe(false);
    expect(m.invites.get("ali")).toMatchObject({ status: "declined", declinedRoles: ["moderator"] });
  });

  it("without an active record nothing happens", () => {
    const m = removePlayer(world(), "ali");
    expect(leave(m, "ali", "pending")).toBe(m);
    expect(leave(m, "nobody", "pending")).toBe(m);
    expect(removePlayer(m, "ali")).toBe(m);
  });

  it("the owner and the assigned moderator cannot be removed", () => {
    expect(roles(removePlayer(world(), "ali")).ali).toBe("removed");
    expect(codeOf(() => removePlayer(world(), "own"))).toBe("not-allowed");
    expect(codeOf(() => removePlayer(world(), "mod"))).toBe("not-allowed");
    const declined = joinByCode(declineInvite(publish(draft, []), "mod"), "mod", 1);
    expect(codeOf(() => removePlayer(declined, "mod"))).toBe("not-allowed");
  });
});

describe("start (BR-17)", () => {
  const everyone = () => true;

  it("needs an accepted moderator and two players", () => {
    expect(startBlocker(world(), everyone)).toBeNull();
    expect(startBlocker({ ...world(), moderatorAccepted: false }, everyone)).toBe("moderator_missing");
    expect(startBlocker(leave(world(), "ali", "pending"), everyone)).toBe("not_enough_players");
  });

  it("with active accounts", () => {
    expect(startBlocker(world(), (uid) => uid !== "mod")).toBe("moderator_missing");
    expect(startBlocker(world(), (uid) => uid !== "ali")).toBe("not_enough_players");
  });

  it("D9: two people are enough in player-moderator mode", () => {
    const m = joinByCode(publish({ ...draft, moderatorId: "own", allowModeratorAsPlayer: true }, []), "ali", 1);
    expect(startBlocker(m, everyone)).toBeNull();
  });
});

it("BR-20: a deleted moderator has to be replaced", () => {
  const m = forgetAccount(world(), "mod");
  expect([m.moderatorAccepted, memberIdsOf(m)]).toEqual([false, ["ali", "own"]]);
  expect(forgetAccount(world(), "ali").moderatorAccepted).toBe(true);
});

describe("a new moderator for a running challenge (modules/checkins-review BR-17)", () => {
  /** The moderator deleted their account; the record stays behind. */
  const orphaned = (change: Partial<Membership> = {}) =>
    withRecords({ ...world(), moderatorAccepted: false, invites: new Map(), ...change }, ["mod", record("moderator", "left")]);

  it("asks a friend without a record, who only moderates", () => {
    const m = replaceModerator(orphaned({ allowModeratorAsPlayer: true }), "eve");
    expect([m.moderatorId, m.moderatorAccepted, m.allowModeratorAsPlayer]).toEqual(["eve", false, false]);
    expect(m.invites.get("eve")).toMatchObject({ role: "moderator", status: "pending" });
    const accepted = acceptInvite(m, "eve", m.termsVersion);
    expect(accepted.moderatorAccepted).toBe(true);
    expect(accepted.participants.get("eve")?.role).toBe("moderator");
  });

  it("changes neither the terms nor any record", () => {
    const before = orphaned();
    const after = replaceModerator(before, "eve");
    expect(after.termsVersion).toBe(before.termsVersion);
    expect(after.participants).toEqual(before.participants);
  });

  it("not while there is a moderator, and not by an owner who left", () => {
    expect(codeOf(() => replaceModerator(world(), "eve"))).toBe("not-allowed");
    const left = withRecords(orphaned(), ["own", record("player", "left")]);
    expect(codeOf(() => replaceModerator(left, "eve"))).toBe("not-allowed");
  });

  it.each(["active", "left", "removed"] as const)("nobody with a record, here %s", (status) => {
    const m = withRecords(orphaned(), ["eve", record("player", status)]);
    expect(codeOf(() => replaceModerator(m, "eve"))).toBe("moderator-unavailable");
  });

  it("asking somebody else takes the first invite back; asking again changes nothing", () => {
    const first = replaceModerator(orphaned(), "eve");
    expect(replaceModerator(first, "eve")).toEqual(first);
    const second = replaceModerator(first, "zed");
    expect(second.invites.get("eve")?.status).toBe("expired");
    expect(second.invites.get("zed")?.status).toBe("pending");
    expect(codeOf(() => acceptInvite(second, "eve", second.termsVersion))).toBe("invite-not-found");
  });

  it("has the same limits as any invite", () => {
    const declined = declineInvite(replaceModerator(orphaned(), "eve"), "eve");
    expect(codeOf(() => replaceModerator(declined, "eve"))).toBe("invite-declined");
    const often = withInvites(orphaned(), ["eve", invite("expired", "moderator", { sendCount: 3 })]);
    expect(codeOf(() => replaceModerator(often, "eve"))).toBe("invite-limit");
  });
});
