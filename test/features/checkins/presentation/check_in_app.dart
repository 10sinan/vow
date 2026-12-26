import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/challenge_samples.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../check_in_samples.dart';

/// `u1` plays with `u2` in the running challenge `c1` moderated by `mod`.
Fakes runningFakes([Challenge? challenge]) {
  final c = challenge ?? activeChallenge();
  return fakesWithFriends()
    ..now = activeNow
    ..challenges.current.emit([c])
    ..challenges.put(
      c,
      members: [
        participant('u1', name: 'Ayşe'),
        participant('u2', name: 'Bora'),
        participant('mod', name: 'Hakan', role: ChallengeRole.moderator),
      ],
    );
}

/// [runningFakes], but moderated by `u1` without playing.
Fakes moderatingFakes() => runningFakes(
  activeChallenge(
    ownerId: 'u2',
    settings: sampleSettings.copyWith(moderatorId: 'u1'),
    memberIds: const ['u1', 'u2', 'u3'],
  ),
);
