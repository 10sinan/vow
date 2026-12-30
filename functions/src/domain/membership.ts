/**
 * Who takes part in a challenge, as pure functions: each takes the current
 * membership and returns the next one, or throws a ChallengeError. Friendship,
 * blocks and account checks need other documents and are up to the callables.
 * Writing the difference is `saveMembership` in data/challengeStore.ts.
 */
import { ChallengeError } from "./challengeError";

export type Role = "player" | "moderator";

export interface Participant {
  role: Role;
  status: "active" | "left" | "removed";
  acceptedTermsVersion: number;
}

export interface Invite {
  role: Role;
  status: "pending" | "accepted" | "declined" | "expired";
  sendCount: number;
  declinedRoles: readonly Role[];
}

export interface Membership {
  readonly ownerId: string;
  readonly moderatorId: string;
  readonly moderatorAccepted: boolean;
  readonly allowModeratorAsPlayer: boolean;
  readonly maxParticipants: number;
  readonly termsVersion: number;
  readonly participants: ReadonlyMap<string, Participant>;
  readonly invites: ReadonlyMap<string, Invite>;
}

export const MAX_SENDS = 3;
export const MAX_INVITES = 50;

const isActive = (p: Participant | undefined): p is Participant => p?.status === "active";

/** BR-08: only those who play count. */
export const playersOf = (m: Pick<Membership, "participants">): string[] =>
  [...m.participants].filter(([, p]) => isActive(p) && p.role === "player").map(([uid]) => uid);

/** D2: everyone with an active record. Sorted, so equal sets are equal arrays. */
export const memberIdsOf = (m: Pick<Membership, "participants">): string[] =>
  [...m.participants]
    .filter(([, p]) => isActive(p))
    .map(([uid]) => uid)
    .sort();

export const isMember = (m: Pick<Membership, "participants">, uid: string): boolean =>
  isActive(m.participants.get(uid));

function withEntry<V>(map: ReadonlyMap<string, V>, key: string, value: V | null): Map<string, V> {
  const next = new Map(map);
  if (value === null) next.delete(key);
  else next.set(key, value);
  return next;
}

const setParticipant = (m: Membership, uid: string, p: Participant | null): Membership => ({
  ...m,
  participants: withEntry(m.participants, uid, p),
});

const patchInvite = (m: Membership, uid: string, change: Partial<Invite>): Membership => {
  const invite = m.invites.get(uid);
  return invite ? { ...m, invites: withEntry(m.invites, uid, { ...invite, ...change }) } : m;
};

/** Gives `uid` an active record with `role`; a new player needs a free seat. */
function seat(m: Membership, uid: string, role: Role, acceptedTermsVersion: number): Membership {
  const next = setParticipant(m, uid, { role, status: "active", acceptedTermsVersion });
  const grew = playersOf(next).length > playersOf(m).length;
  if (grew && playersOf(next).length > m.maxParticipants) throw new ChallengeError("challenge-full");
  return next;
}

const moderatorRole = (m: Membership): Role => (m.allowModeratorAsPlayer ? "player" : "moderator");

/** BR-11: creates the invite or sends it again, within the limits. */
function send(m: Membership, uid: string, role: Role): Membership {
  const invite = m.invites.get(uid);
  if (invite?.status === "pending" && invite.role === role) return m;
  if (invite?.declinedRoles.includes(role)) throw new ChallengeError("invite-declined", { userId: uid });
  if (invite ? invite.sendCount >= MAX_SENDS : m.invites.size >= MAX_INVITES) {
    throw new ChallengeError("invite-limit", { userId: uid });
  }
  const next: Invite = {
    role,
    status: "pending",
    sendCount: (invite?.sendCount ?? 0) + 1,
    declinedRoles: invite?.declinedRoles ?? [],
  };
  return { ...m, invites: withEntry(m.invites, uid, next) };
}

/** BR-11: invites a player. Inviting somebody twice changes nothing. */
export function invitePlayer(m: Membership, uid: string): Membership {
  // A single record per person: a player invite would replace the moderator's.
  if (isMember(m, uid) || uid === m.moderatorId || uid === m.ownerId) {
    throw new ChallengeError("already-member", { userId: uid });
  }
  return send(m, uid, "player");
}

function inviteModerator(m: Membership): Membership {
  try {
    return send(m, m.moderatorId, "moderator");
  } catch (error) {
    if (!(error instanceof ChallengeError)) throw error;
    throw new ChallengeError("moderator-unavailable", { userId: m.moderatorId });
  }
}

/** BR-07: the owner's record and all invites of a freshly published draft. */
export function publish(
  draft: Pick<Membership, "ownerId" | "moderatorId" | "allowModeratorAsPlayer" | "maxParticipants">,
  inviteeIds: readonly string[],
): Membership {
  const ownerModerates = draft.moderatorId === draft.ownerId;
  let m: Membership = {
    ...draft,
    moderatorAccepted: ownerModerates,
    termsVersion: 1,
    participants: new Map(),
    invites: new Map(),
  };
  m = seat(m, m.ownerId, ownerModerates ? moderatorRole(m) : "player", 1);
  if (!ownerModerates) m = inviteModerator(m);
  return inviteeIds.reduce(invitePlayer, m);
}

/** Modules/challenges §6.3: what a new moderator or mode does to the records. */
export function changeModerator(
  m: Membership,
  change: Pick<Membership, "moderatorId" | "allowModeratorAsPlayer">,
): Membership {
  const { ownerId, moderatorId: old } = m;
  const samePerson = change.moderatorId === old;
  if (samePerson && change.allowModeratorAsPlayer === m.allowModeratorAsPlayer) return m;

  const ownerTerms = m.participants.get(ownerId)?.acceptedTermsVersion ?? m.termsVersion;
  let next: Membership = { ...m, ...change };

  if (samePerson && old !== ownerId) {
    // They agreed to a different role, so they are asked again; their record
    // stays until they answer. Someone who already said no is not.
    const invite = m.invites.get(old);
    next = { ...next, moderatorAccepted: false };
    return invite?.role === "moderator" && invite.status === "accepted"
      ? patchInvite(next, old, { status: "pending" })
      : next;
  }

  if (!samePerson && old !== ownerId) {
    // Whoever only moderated is out; whoever also played goes on playing.
    if (isMember(m, old) && m.participants.get(old)?.role === "moderator") next = setParticipant(next, old, null);
    const invite = m.invites.get(old);
    if (invite?.role === "moderator" && invite.status === "pending") {
      next = patchInvite(next, old, { status: "expired" });
    }
  }

  const ownerModerates = next.moderatorId === ownerId;
  next = { ...next, moderatorAccepted: ownerModerates };
  next = seat(next, ownerId, ownerModerates ? moderatorRole(next) : "player", ownerTerms);
  return ownerModerates ? next : inviteModerator(next);
}

/**
 * Modules/checkins-review BR-17: somebody new for a running challenge whose
 * moderator deleted their account. They only moderate; whoever has a record
 * cannot, or their own check-ins would be left without a moderator.
 */
export function replaceModerator(m: Membership, uid: string): Membership {
  if (m.moderatorAccepted || !isMember(m, m.ownerId)) throw new ChallengeError("not-allowed");
  if (m.participants.has(uid)) throw new ChallengeError("moderator-unavailable", { userId: uid });
  const next: Membership = { ...m, moderatorId: uid, allowModeratorAsPlayer: false };
  const replaced = uid !== m.moderatorId && awaitsModerator(m, m.moderatorId);
  return send(replaced ? patchInvite(next, m.moderatorId, { status: "expired" }) : next, uid, "moderator");
}

/** Takes back an unanswered player invite. */
export function withdrawInvite(m: Membership, uid: string): Membership {
  const invite = m.invites.get(uid);
  if (invite?.role === "player") {
    if (invite.status === "expired") return m;
    if (invite.status === "pending") return patchInvite(m, uid, { status: "expired" });
  }
  throw new ChallengeError("invite-not-found", { userId: uid });
}

/** BR-08, BR-09, BR-15. `termsVersion` is what the invitee was shown. */
export function acceptInvite(m: Membership, uid: string, termsVersion: number): Membership {
  const invite = m.invites.get(uid);
  if (invite?.status !== "pending") {
    throw new ChallengeError(isMember(m, uid) ? "already-member" : "invite-not-found");
  }
  const moderates = invite.role === "moderator";
  if (moderates && m.moderatorId !== uid) throw new ChallengeError("invite-not-found");
  if (!moderates && isMember(m, uid)) throw new ChallengeError("already-member");
  const next = seat(m, uid, moderates ? moderatorRole(m) : "player", m.termsVersion);
  if (termsVersion !== m.termsVersion) throw new ChallengeError("terms-changed");
  return patchInvite(moderates ? { ...next, moderatorAccepted: true } : next, uid, { status: "accepted" });
}

/** Declining twice is fine: the first answer may have been lost. */
export function declineInvite(m: Membership, uid: string): Membership {
  const invite = m.invites.get(uid);
  if (invite?.status === "declined") return m;
  if (invite?.status !== "pending") throw new ChallengeError("invite-not-found");
  const next = patchInvite(m, uid, {
    status: "declined",
    declinedRoles: [...new Set([...invite.declinedRoles, invite.role])],
  });
  // Asked again after a change of mode (§6.3): not playing means leaving.
  return invite.role === "moderator" && isMember(m, uid) && m.participants.get(uid)?.role === "moderator"
    ? setParticipant(next, uid, null)
    : next;
}

/** Whether `uid` has to answer as the moderator rather than use the code (BR-13). */
export const awaitsModerator = (m: Membership, uid: string): boolean => {
  const invite = m.invites.get(uid);
  return invite?.status === "pending" && invite.role === "moderator" && m.moderatorId === uid;
};

/** BR-13. An open player invite is used up, or a removed player could return with it. */
export function joinByCode(m: Membership, uid: string, termsVersion: number): Membership {
  if (isMember(m, uid)) throw new ChallengeError("already-member");
  if (m.participants.get(uid)?.status === "removed") throw new ChallengeError("removed-from-challenge");
  if (awaitsModerator(m, uid)) throw new ChallengeError("use-moderator-invite");
  const next = seat(m, uid, "player", m.termsVersion);
  if (termsVersion !== m.termsVersion) throw new ChallengeError("terms-changed");
  return m.invites.get(uid)?.status === "pending" ? patchInvite(next, uid, { status: "accepted" }) : next;
}

/** BR-16. Without an active record there is nothing to leave, which is fine. */
export function leave(m: Membership, uid: string, status: "pending" | "active"): Membership {
  const record = m.participants.get(uid);
  if (!isActive(record)) return m;
  const accepted = uid === m.moderatorId && m.moderatorAccepted;
  if (record.role !== "player" || accepted) throw new ChallengeError("not-allowed");
  if (status === "active") return setParticipant(m, uid, { ...record, status: "left" });
  if (uid === m.ownerId) throw new ChallengeError("not-allowed");
  const next = awaitsModerator(m, uid) ? declineInvite(m, uid) : m;
  return setParticipant(next, uid, null);
}

/** BR-16: the owner removes a player before the start. */
export function removePlayer(m: Membership, uid: string): Membership {
  const record = m.participants.get(uid);
  if (!isActive(record)) return m;
  if (uid === m.ownerId || uid === m.moderatorId) throw new ChallengeError("not-allowed");
  return setParticipant(m, uid, { ...record, status: "removed" });
}

/** BR-20, pending challenge of somebody else: as if they had never been there. */
export function forgetAccount(m: Membership, uid: string): Membership {
  const next = setParticipant(m, uid, null);
  return uid === m.moderatorId ? { ...next, moderatorAccepted: false } : next;
}

export type CancelReason = "moderator_missing" | "not_enough_players" | "owner_deleted" | "moderation";

/** BR-17: `null` means it can start. */
export function startBlocker(m: Membership, hasActiveAccount: (uid: string) => boolean): CancelReason | null {
  if (!m.moderatorAccepted || !hasActiveAccount(m.moderatorId)) return "moderator_missing";
  return playersOf(m).filter(hasActiveAccount).length >= 2 ? null : "not_enough_players";
}
