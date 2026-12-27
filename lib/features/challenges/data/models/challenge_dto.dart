import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/challenge_schedule.dart';

part 'challenge_dto.freezed.dart';
part 'challenge_dto.g.dart';

typedef Json = Map<String, dynamic>;

/// Firestore shape of `challenges/{id}` (docs/04 §3.3). Only the fields the
/// app reads are modelled; unknown fields are ignored.
@freezed
abstract class ChallengeDto with _$ChallengeDto {
  const factory({
    required String id,
    required String ownerId,
    required String status,
    required String title,
    @TimestampConverter() required DateTime? startDate,
    @TimestampConverter() required DateTime? endDate,
    required String timezone,
    String? description,
    @Default('') String categoryId,
    @Default(<String, dynamic>{}) Json categorySnapshot,
    @Default('') String rules,
    @Default('') String moderatorId,
    @Default(false) bool moderatorAccepted,
    @Default(false) bool allowModeratorAsPlayer,
    @Default(<String, dynamic>{}) Json frequency,
    @Default(<String, dynamic>{}) Json checkInWindow,
    @Default(<String, dynamic>{}) Json proofRequirements,
    @Default(<String, dynamic>{}) Json penaltyRule,
    @Default(10) int maxParticipants,
    @Default(0) int participantCount,
    @Default(<String>[]) List<String> memberIds,
    String? inviteCode,
    @Default(1) int termsVersion,
    @TimestampConverter() DateTime? startedAt,
    String? cancelReason,
    @Default(<String>[]) List<String> winnerIds,
    @TimestampConverter() DateTime? updatedAt,
  }) = _ChallengeDto;

  const new _();

  factory fromJson(Json json) => _$ChallengeDtoFromJson(json);

  Challenge toDomain() => Challenge(
    id: id,
    ownerId: ownerId,
    status: ChallengeStatus.parse(status),
    settings: settingsFrom(
      schedule: ChallengeSchedule.fromInstants(startDate!, endDate!, timezone),
      title: title,
      description: description,
      categoryId: categoryId,
      rules: rules,
      moderatorId: moderatorId,
      allowModeratorAsPlayer: allowModeratorAsPlayer,
      frequency: frequency,
      checkInWindow: checkInWindow,
      proofRequirements: proofRequirements,
      penaltyRule: penaltyRule,
      maxParticipants: maxParticipants,
    ),
    startDate: startDate!,
    endDate: endDate!,
    category: categorySnapshotFrom(categorySnapshot),
    moderatorAccepted: moderatorAccepted,
    participantCount: participantCount,
    memberIds: memberIds,
    inviteCode: inviteCode,
    termsVersion: termsVersion,
    startedAt: startedAt,
    cancelReason: CancelReason.parse(cancelReason),
    winnerIds: winnerIds,
  );
}

/// Settings from the maps that documents and previews have in common.
ChallengeSettings settingsFrom({
  required ChallengeSchedule schedule,
  required String title,
  required String? description,
  required String rules,
  required bool allowModeratorAsPlayer,
  required Json frequency,
  required Json checkInWindow,
  required Json proofRequirements,
  required Json penaltyRule,
  required int maxParticipants,
  String categoryId = '',
  String moderatorId = '',
}) => ChallengeSettings(
  firstDay: schedule.firstDay,
  lastDay: schedule.lastDay,
  timezone: schedule.timezone,
  title: title,
  description: description ?? '',
  categoryId: categoryId,
  rules: rules,
  moderatorId: moderatorId,
  allowModeratorAsPlayer: allowModeratorAsPlayer,
  frequency: Frequency(
    timesPerWeek: frequency['type'] == 'weekly'
        ? _int(frequency, 'timesPerWeek', 1)
        : null,
  ),
  checkInWindow: CheckInWindow(
    startMinute: _int(checkInWindow, 'startMinute', 0),
    endMinute: _int(checkInWindow, 'endMinute', 1439),
  ),
  noteRequired: proofRequirements['noteRequired'] == true,
  cameraOnly: proofRequirements['cameraOnly'] == true,
  penaltyRule: PenaltyRule(
    type: PenaltyType.parse(penaltyRule['type'] as String?),
    points: _int(penaltyRule, 'points', 0),
    socialText: penaltyRule['socialText'] as String? ?? '',
  ),
  maxParticipants: maxParticipants,
);

int _int(Json map, String key, int fallback) =>
    (map[key] as num?)?.toInt() ?? fallback;

CategorySnapshot categorySnapshotFrom(Object? value) {
  final map = value is Map ? value : const <String, Object?>{};
  final name = map['name'] is Map
      ? map['name'] as Map
      : const <String, Object?>{};
  return CategorySnapshot(
    nameTr: name['tr'] as String? ?? '',
    nameEn: name['en'] as String? ?? '',
    icon: map['icon'] as String? ?? '',
  );
}

/// The settings as the server expects them: `settings` of `updateChallenge`.
Json settingsToCallable(ChallengeSettings settings) {
  final s = settings.normalized();
  return {..._common(s), 'firstDay': s.firstDay.key, 'lastDay': s.lastDay.key};
}

/// The settings as a draft stores them. The rules accept exactly these fields
/// (firestore.rules, `challenges`).
Json settingsToFirestore(ChallengeSettings settings) {
  final s = settings.normalized();
  return {
    ..._common(s),
    'startDate': Timestamp.fromDate(s.schedule.start),
    'endDate': Timestamp.fromDate(s.schedule.end),
  };
}

Json _common(ChallengeSettings s) => {
  'title': s.title,
  'description': s.description.isEmpty ? null : s.description,
  'categoryId': s.categoryId,
  'rules': s.rules,
  'moderatorId': s.moderatorId,
  'allowModeratorAsPlayer': s.allowModeratorAsPlayer,
  'timezone': s.timezone,
  'frequency': {
    'type': s.frequency.isWeekly ? 'weekly' : 'daily',
    'timesPerWeek': ?s.frequency.timesPerWeek,
  },
  'checkInWindow': {
    'startMinute': s.checkInWindow.startMinute,
    'endMinute': s.checkInWindow.endMinute,
  },
  // Fixed until proofs can ask for more photos (BR-01).
  'proofRequirements': {
    'minPhotos': 1,
    'maxPhotos': 3,
    'noteRequired': s.noteRequired,
    'cameraOnly': s.cameraOnly,
  },
  'penaltyRule': {
    'type': s.penaltyRule.type.name,
    'points': s.penaltyRule.points,
    if (s.penaltyRule.type.hasSocial) 'socialText': s.penaltyRule.socialText,
    'escalation': false,
  },
  'maxParticipants': s.maxParticipants,
};

Json categorySnapshotToFirestore(CategorySnapshot category) => {
  'name': {'tr': category.nameTr, 'en': category.nameEn},
  'icon': category.icon,
};
