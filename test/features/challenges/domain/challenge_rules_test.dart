import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/services/challenge_rules.dart';

import '../challenge_samples.dart';

/// Everybody who appears in the table of modules/challenges §6.2.
enum _Who {
  owner,
  ownerWhoModerates,
  ownerWhoModeratesAndPlays,
  player,
  moderator,
  playingModerator,
  playerAskedToModerate,
  playerWhoDeclinedToModerate,
  invited,
  invitedToModerate,
  declinedToModerate,
  stranger,
  left,
  removed,
}

void main() {
  const me = 'u1';
  const moderator = ChallengeRole.moderator;

  Set<ChallengeAction> actions(
    _Who who,
    ChallengeStatus status, {
    DateTime? now,
  }) {
    final owns = who.name.startsWith('owner');
    final moderates = switch (who) {
      _Who.ownerWhoModerates ||
      _Who.ownerWhoModeratesAndPlays ||
      _Who.moderator ||
      _Who.playingModerator ||
      _Who.playerAskedToModerate ||
      _Who.playerWhoDeclinedToModerate ||
      _Who.invitedToModerate ||
      _Who.declinedToModerate => true,
      _ => false,
    };
    final accepted = switch (who) {
      _Who.playerAskedToModerate ||
      _Who.playerWhoDeclinedToModerate ||
      _Who.invitedToModerate ||
      _Who.declinedToModerate => false,
      _ => true,
    };
    return allowedActions(
      challenge(
        ownerId: owns ? me : 'u2',
        status: status,
        settings: sampleSettings.copyWith(moderatorId: moderates ? me : 'mod'),
        moderatorAccepted: accepted,
      ),
      me: me,
      now: now ?? testNow,
      participant: switch (who) {
        // Drafts have no records at all.
        _ when status == ChallengeStatus.draft => null,
        _Who.ownerWhoModerates ||
        _Who.moderator => participant(me, role: moderator),
        _Who.invited ||
        _Who.invitedToModerate ||
        _Who.declinedToModerate ||
        _Who.stranger => null,
        _Who.left => participant(me, status: ParticipantStatus.left),
        _Who.removed => participant(me, status: ParticipantStatus.removed),
        _ => participant(me),
      },
      invite: switch (who) {
        _Who.invited => invite(me),
        _Who.playerAskedToModerate ||
        _Who.invitedToModerate => invite(me, role: moderator),
        _Who.playerWhoDeclinedToModerate || _Who.declinedToModerate => invite(
          me,
          role: moderator,
          status: InviteStatus.declined,
        ),
        _ => null,
      },
    );
  }

  const owner = {
    ChallengeAction.edit,
    ChallengeAction.invite,
    ChallengeAction.removePlayer,
    ChallengeAction.cancel,
    ChallengeAction.shareCode,
  };
  const share = ChallengeAction.shareCode;
  const leave = ChallengeAction.leave;
  const respond = ChallengeAction.respond;
  const join = ChallengeAction.joinByCode;

  // who: (pending, pending after the start, active)
  const table = {
    _Who.owner: (owner, {ChallengeAction.cancel}, {leave}),
    _Who.ownerWhoModerates: (
      owner,
      {ChallengeAction.cancel},
      <ChallengeAction>{},
    ),
    _Who.ownerWhoModeratesAndPlays: (
      owner,
      {ChallengeAction.cancel},
      <ChallengeAction>{},
    ),
    _Who.player: ({share, leave}, {leave}, {leave}),
    _Who.moderator: ({share}, <ChallengeAction>{}, <ChallengeAction>{}),
    _Who.playingModerator: ({share}, <ChallengeAction>{}, <ChallengeAction>{}),
    _Who.playerAskedToModerate: (
      {share, respond, leave},
      {leave},
      {respond, leave},
    ),
    _Who.playerWhoDeclinedToModerate: ({share, leave}, {leave}, {leave}),
    _Who.invited: ({respond, join}, <ChallengeAction>{}, <ChallengeAction>{}),
    // A running challenge only calls in a new moderator
    // (modules/checkins-review BR-17).
    _Who.invitedToModerate: ({respond}, <ChallengeAction>{}, {respond}),
    _Who.declinedToModerate: ({join}, <ChallengeAction>{}, <ChallengeAction>{}),
    _Who.stranger: ({join}, <ChallengeAction>{}, <ChallengeAction>{}),
    _Who.left: (<ChallengeAction>{}, <ChallengeAction>{}, <ChallengeAction>{}),
    _Who.removed: (
      <ChallengeAction>{},
      <ChallengeAction>{},
      <ChallengeAction>{},
    ),
  };

  test('D13: not left once the last day is over', () {
    final end = sampleSettings.schedule.end;
    final before = end.subtract(const Duration(milliseconds: 1));
    const active = ChallengeStatus.active;
    expect(actions(_Who.player, active, now: before), {leave});
    expect(actions(_Who.player, active, now: end), isEmpty);
    // Calling in a new moderator still works.
    expect(actions(_Who.playerAskedToModerate, active, now: end), {respond});
    expect(actions(_Who.invitedToModerate, active, now: end), {respond});
  });

  for (final who in _Who.values) {
    test('§6.2 ${who.name}', () {
      final (pending, late, active) = table[who]!;
      final start = sampleSettings.schedule.start;
      expect(actions(who, ChallengeStatus.pending), pending);
      expect(
        actions(
          who,
          ChallengeStatus.pending,
          now: start.subtract(const Duration(milliseconds: 1)),
        ),
        pending,
      );
      expect(actions(who, ChallengeStatus.pending, now: start), late);
      expect(actions(who, ChallengeStatus.active, now: start), active);
      expect(
        actions(who, ChallengeStatus.draft),
        who.name.startsWith('owner')
            ? {
                ChallengeAction.edit,
                ChallengeAction.publish,
                ChallengeAction.deleteDraft,
              }
            : isEmpty,
      );
      for (final status in [
        ChallengeStatus.frozen,
        ChallengeStatus.completed,
        ChallengeStatus.cancelled,
      ]) {
        expect(actions(who, status), isEmpty);
      }
    });
  }

  test('who can be removed (BR-16)', () {
    final c = challenge();
    expect(canBeRemoved(c, participant('u2')), isTrue);
    expect(canBeRemoved(c, participant('u1')), isFalse);
    expect(canBeRemoved(c, participant('mod')), isFalse);
    expect(
      canBeRemoved(c, participant('u2', status: ParticipantStatus.removed)),
      isFalse,
    );
  });

  test('startBlockers (BR-17)', () {
    final players = [participant('u1'), participant('u2')];
    expect(startBlockers(challenge(), players), isEmpty);
    expect(startBlockers(challenge(moderatorAccepted: false), players), {
      StartBlocker.moderatorMissing,
    });
    for (final other in [
      participant('mod', role: moderator),
      participant('u2', status: ParticipantStatus.removed),
    ]) {
      expect(startBlockers(challenge(), [participant('u1'), other]), {
        StartBlocker.notEnoughPlayers,
      });
    }
  });

  test('needsNewModerator (§6.3)', () {
    final open = challenge(moderatorAccepted: false);
    bool needs(List<ChallengeInvite> invites) =>
        needsNewModerator(open, invites);
    expect(needs([invite('mod', role: moderator)]), isFalse);
    expect(
      needs([invite('mod', role: moderator, status: InviteStatus.declined)]),
      isTrue,
    );
    // The account was deleted, and the invite with it.
    expect(needs([invite('u2')]), isTrue);
    expect(needsNewModerator(challenge(), const []), isFalse);
    expect(
      needsNewModerator(
        challenge(status: ChallengeStatus.active, moderatorAccepted: false),
        const [],
      ),
      isFalse,
    );
  });

  test('unknown values from the server allow nothing', () {
    expect(ChallengeStatus.parse('new'), ChallengeStatus.cancelled);
    expect(ParticipantStatus.parse(null), ParticipantStatus.removed);
    expect(InviteStatus.parse('new'), InviteStatus.expired);
    expect(CancelReason.parse('new'), isNull);
  });
}
