import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_preview.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

/// "Now" in every challenge test: the day before [challenge] starts.
final testNow = DateTime.utc(2027, 1, 10, 12);

const fitness = CategorySnapshot(
  nameTr: 'Spor',
  nameEn: 'Fitness',
  icon: 'fitness_center',
);
const categories = [
  ChallengeCategory(id: 'fitness', snapshot: fitness, order: 1),
  ChallengeCategory(
    id: 'reading',
    snapshot: CategorySnapshot(nameTr: 'Okuma', nameEn: 'Reading'),
    order: 2,
  ),
];

/// 11–17 January 2027 in Istanbul, moderated by `mod`.
final sampleSettings = ChallengeSettings(
  title: 'Sabah koşusu',
  categoryId: 'fitness',
  rules: 'Uygulama ekranını göster',
  moderatorId: 'mod',
  firstDay: CalendarDay(2027, 1, 11),
  lastDay: CalendarDay(2027, 1, 17),
  timezone: 'Europe/Istanbul',
);

/// Owned by the signed-in `u1` unless [ownerId] says otherwise.
Challenge challenge({
  String id = 'c1',
  String ownerId = 'u1',
  ChallengeStatus status = ChallengeStatus.pending,
  ChallengeSettings? settings,
  bool moderatorAccepted = true,
  int participantCount = 2,
  List<String> memberIds = const ['mod', 'u1', 'u2'],
  String? inviteCode = 'ABC234',
  int termsVersion = 1,
  CancelReason? cancelReason,
}) {
  final s = settings ?? sampleSettings;
  return Challenge(
    id: id,
    ownerId: ownerId,
    status: status,
    settings: s,
    startDate: s.schedule.start,
    endDate: s.schedule.end,
    category: fitness,
    moderatorAccepted: moderatorAccepted,
    participantCount: participantCount,
    memberIds: memberIds,
    inviteCode: inviteCode,
    termsVersion: termsVersion,
    cancelReason: cancelReason,
  );
}

ChallengeParticipant participant(
  String uid, {
  ChallengeRole role = ChallengeRole.player,
  ParticipantStatus status = ParticipantStatus.active,
  int terms = 1,
  String? name,
}) => ChallengeParticipant(
  userId: uid,
  role: role,
  status: status,
  acceptedTermsVersion: terms,
  person: PersonSnapshot(username: uid, displayName: name ?? 'Ad $uid'),
);

ChallengeInvite invite(
  String inviteeId, {
  String challengeId = 'c1',
  String inviterId = 'u1',
  ChallengeRole role = ChallengeRole.player,
  InviteStatus status = InviteStatus.pending,
  int sendCount = 1,
  List<ChallengeRole> declinedRoles = const [],
  String title = 'Sabah koşusu',
}) => ChallengeInvite(
  challengeId: challengeId,
  inviterId: inviterId,
  inviteeId: inviteeId,
  role: role,
  status: status,
  title: title,
  startDate: sampleSettings.schedule.start,
  endDate: sampleSettings.schedule.end,
  timezone: sampleSettings.timezone,
  category: fitness,
  sendCount: sendCount,
  declinedRoles: declinedRoles,
);

/// What `u1` sees of a challenge owned by `u2`.
ChallengePreview preview({
  ChallengeSettings? settings,
  int participantCount = 2,
  int termsVersion = 1,
  bool moderatorAccepted = true,
  bool isMember = false,
  ChallengeRole? inviteRole,
}) {
  final s = settings ?? sampleSettings;
  return ChallengePreview(
    challengeId: 'c1',
    settings: s.copyWith(categoryId: '', moderatorId: ''),
    startDate: s.schedule.start,
    endDate: s.schedule.end,
    category: fitness,
    participantCount: participantCount,
    moderatorAccepted: moderatorAccepted,
    termsVersion: termsVersion,
    owner: const PersonSnapshot(username: 'bora', displayName: 'Bora'),
    moderator: const PersonSnapshot(username: 'mod', displayName: 'Hakan'),
    isMember: isMember,
    inviteRole: inviteRole,
  );
}
