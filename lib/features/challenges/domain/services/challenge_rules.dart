import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';

/// What somebody can do with a challenge (modules/challenges §6.2).
enum ChallengeAction {
  edit,
  publish,
  deleteDraft,
  cancel,

  /// Sending and withdrawing invites.
  invite,
  removePlayer,
  shareCode,

  /// Accepting or declining the own invite.
  respond,
  joinByCode,
  leave,
}

/// The one table both the app and the server follow. The UI takes its buttons
/// from here, so none is offered that the server rejects.
///
/// [participant] and [invite] are the ones of [me].
Set<ChallengeAction> allowedActions(
  Challenge challenge, {
  required String me,
  required DateTime now,
  ChallengeParticipant? participant,
  ChallengeInvite? invite,
}) {
  final isOwner = challenge.ownerId == me;
  final isMember = participant?.isActive ?? false;
  final moderates = challenge.moderatorId == me && challenge.moderatorAccepted;
  // Whoever accepted to moderate never leaves (BR-16).
  final canLeave = (participant?.isPlaying ?? false) && !moderates;
  // The scheduler may be late: only cancelling and leaving remain (BR-17).
  final open = !challenge.hasStarted(now);

  return switch (challenge.status) {
    ChallengeStatus.draft => {
      if (isOwner) ...const {
        ChallengeAction.edit,
        ChallengeAction.publish,
        ChallengeAction.deleteDraft,
      },
    },
    ChallengeStatus.pending => {
      if (isOwner && open) ...const {
        ChallengeAction.edit,
        ChallengeAction.invite,
        ChallengeAction.removePlayer,
      },
      if (isOwner) ChallengeAction.cancel,
      if (isMember && open) ChallengeAction.shareCode,
      if (open && (invite?.isPending ?? false)) ChallengeAction.respond,
      if (open && _canJoin(challenge, isOwner, participant, invite))
        ChallengeAction.joinByCode,
      if (canLeave && !isOwner) ChallengeAction.leave,
    },
    ChallengeStatus.active => {
      // Only a new moderator is called in now (modules/checkins-review BR-17).
      if ((invite?.isPending ?? false) &&
          invite!.role == ChallengeRole.moderator)
        ChallengeAction.respond,
      // Once the last day is over nobody walks away from the result.
      if (canLeave && now.isBefore(challenge.endDate)) ChallengeAction.leave,
    },
    ChallengeStatus.frozen ||
    ChallengeStatus.completed ||
    ChallengeStatus.cancelled => const {},
  };
}

/// BR-13. Whether there is a seat is for the server to say.
bool _canJoin(
  Challenge challenge,
  bool isOwner,
  ChallengeParticipant? participant,
  ChallengeInvite? invite,
) {
  final asked =
      (invite?.isPending ?? false) && invite!.role == ChallengeRole.moderator;
  return !isOwner && participant == null && !asked;
}

/// Whether the owner may remove [participant]; goes with
/// [ChallengeAction.removePlayer]. The assigned moderator is replaced instead
/// (BR-16).
bool canBeRemoved(Challenge challenge, ChallengeParticipant participant) =>
    participant.isActive &&
    participant.userId != challenge.ownerId &&
    participant.userId != challenge.moderatorId;

/// What still keeps a pending challenge from starting (BR-17).
enum StartBlocker { moderatorMissing, notEnoughPlayers }

const minPlayers = 2;

Set<StartBlocker> startBlockers(
  Challenge challenge,
  List<ChallengeParticipant> participants,
) => {
  if (!challenge.moderatorAccepted) StartBlocker.moderatorMissing,
  if (participants.where((p) => p.isPlaying).length < minPlayers)
    StartBlocker.notEnoughPlayers,
};

/// The assigned moderator will not accept any more: they declined, or their
/// account is gone together with the invite (§6.3). [invites] are all invites
/// of the challenge, which only the owner can read; `null` if not known.
bool needsNewModerator(Challenge challenge, List<ChallengeInvite>? invites) =>
    invites != null &&
    challenge.status == ChallengeStatus.pending &&
    !challenge.moderatorAccepted &&
    !invites.any(
      (i) =>
          i.inviteeId == challenge.moderatorId &&
          i.role == ChallengeRole.moderator &&
          i.isPending,
    );
