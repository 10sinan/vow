import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/domain/value_objects/challenge_schedule.dart';

part 'challenge_settings.freezed.dart';

/// Every day, or so many times in each week counted from the first day (BR-03).
@freezed
abstract class Frequency with _$Frequency {
  /// [timesPerWeek] is `null` for "every day".
  const factory({int? timesPerWeek}) = _Frequency;

  const new _();

  bool get isWeekly => timesPerWeek != null;
}

/// Minutes since midnight, in the challenge time zone.
@freezed
abstract class CheckInWindow with _$CheckInWindow {
  const factory({
    @Default(5 * 60) int startMinute,
    @Default(23 * 60 + 59) int endMinute,
  }) = _CheckInWindow;
}

enum PenaltyType {
  points,
  social,
  both;

  static PenaltyType parse(String? value) => switch (value) {
    'social' => social,
    'both' => both,
    _ => points,
  };

  bool get hasPoints => this != social;
  bool get hasSocial => this != points;
}

@freezed
abstract class PenaltyRule with _$PenaltyRule {
  const factory({
    @Default(PenaltyType.points) PenaltyType type,
    @Default(5) int points,
    @Default('') String socialText,
  }) = _PenaltyRule;
}

/// Everything the owner decides: the model of the wizard, of drafts and of
/// later edits. Names match `functions/src/domain/challengeSettings.ts`.
@freezed
abstract class ChallengeSettings with _$ChallengeSettings {
  const factory({
    required CalendarDay firstDay,
    required CalendarDay lastDay,
    required String timezone,
    @Default('') String title,
    @Default('') String description,
    @Default('') String categoryId,
    @Default('') String rules,
    @Default('') String moderatorId,
    @Default(false) bool allowModeratorAsPlayer,
    @Default(Frequency()) Frequency frequency,
    @Default(CheckInWindow()) CheckInWindow checkInWindow,
    @Default(false) bool noteRequired,
    @Default(false) bool cameraOnly,
    @Default(PenaltyRule()) PenaltyRule penaltyRule,
    @Default(10) int maxParticipants,
  }) = _ChallengeSettings;

  const new _();

  /// What a new challenge starts with: four weeks from tomorrow.
  factory initial({required DateTime now, required String timezone}) {
    final tomorrow = CalendarDay.at(now, timezone).addDays(1);
    return ChallengeSettings(
      firstDay: tomorrow,
      lastDay: tomorrow.addDays(27),
      timezone: timezone,
    );
  }

  ChallengeSchedule get schedule => ChallengeSchedule(
    firstDay: firstDay,
    lastDay: lastDay,
    timezone: timezone,
  );

  /// The way it is saved: trimmed, and without what the penalty does not use
  /// (BR-01).
  ChallengeSettings normalized() => copyWith(
    title: title.trim(),
    description: description.trim(),
    rules: rules.trim(),
    penaltyRule: penaltyRule.copyWith(
      points: penaltyRule.type.hasPoints ? penaltyRule.points : 0,
      socialText: penaltyRule.type.hasSocial
          ? penaltyRule.socialText.trim()
          : '',
    ),
  );
}
