import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/services/validate_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

/// The same limits as functions/src/domain/challengeSettings.test.ts.
void main() {
  final now = DateTime.utc(2027, 1, 10, 12);
  final valid = ChallengeSettings(
    title: 'Morning run',
    categoryId: 'fitness',
    rules: 'Show the app',
    moderatorId: 'mert',
    firstDay: CalendarDay(2027, 1, 11),
    lastDay: CalendarDay(2027, 1, 17),
    timezone: 'Europe/Istanbul',
  );
  Map<SettingField, SettingError> check(ChallengeSettings s) =>
      validateSettings(s, now: now);
  CalendarDay day(int month, int day) => CalendarDay(2027, month, day);
  PenaltyRule penalty(PenaltyType type, {int points = 5, String text = 'x'}) =>
      PenaltyRule(type: type, points: points, socialText: text);

  test('accepts the limits', () {
    for (final s in [
      valid,
      valid.copyWith(title: 'x' * 60),
      // 60 UTF-16 units.
      valid.copyWith(title: '🏃' * 30),
      valid.copyWith(description: 'x' * 500, rules: 'x' * 1000),
      valid.copyWith(maxParticipants: 2),
      valid.copyWith(maxParticipants: 20),
      valid.copyWith(lastDay: day(1, 13)),
      valid.copyWith(lastDay: day(4, 10)),
      valid.copyWith(firstDay: day(4, 10), lastDay: day(4, 12)),
      valid.copyWith(frequency: const Frequency(timesPerWeek: 1)),
      valid.copyWith(frequency: const Frequency(timesPerWeek: 6)),
      valid.copyWith(checkInWindow: const CheckInWindow(startMinute: 0)),
      valid.copyWith(penaltyRule: penalty(PenaltyType.points, points: 100)),
      valid.copyWith(penaltyRule: penalty(PenaltyType.both, text: 'x' * 200)),
      // Unused values do not matter; they are not saved.
      valid.copyWith(penaltyRule: penalty(PenaltyType.social, points: 999)),
      valid.copyWith(penaltyRule: penalty(PenaltyType.points, text: '')),
    ]) {
      expect(check(s), isEmpty, reason: '$s');
    }
  });

  final rejected = <(ChallengeSettings, SettingField, SettingError)>[
    (valid.copyWith(title: ' '), SettingField.title, SettingError.required),
    (valid.copyWith(title: ' ab '), SettingField.title, SettingError.tooShort),
    (valid.copyWith(title: 'x' * 61), SettingField.title, SettingError.tooLong),
    (
      valid.copyWith(title: '🏃' * 31),
      SettingField.title,
      SettingError.tooLong,
    ),
    (
      valid.copyWith(description: 'x' * 501),
      SettingField.description,
      SettingError.tooLong,
    ),
    (
      valid.copyWith(categoryId: ''),
      SettingField.categoryId,
      SettingError.required,
    ),
    (valid.copyWith(rules: ' '), SettingField.rules, SettingError.required),
    (
      valid.copyWith(rules: 'x' * 1001),
      SettingField.rules,
      SettingError.tooLong,
    ),
    (
      valid.copyWith(moderatorId: ''),
      SettingField.moderatorId,
      SettingError.required,
    ),
    for (final n in [1, 21])
      (
        valid.copyWith(maxParticipants: n),
        SettingField.maxParticipants,
        SettingError.outOfRange,
      ),
    (
      valid.copyWith(timezone: 'Mars/Base'),
      SettingField.timezone,
      SettingError.unknownZone,
    ),
    (
      valid.copyWith(firstDay: day(1, 10)),
      SettingField.firstDay,
      SettingError.tooEarly,
    ),
    // Already the 11th in Kiritimati.
    (
      valid.copyWith(timezone: 'Pacific/Kiritimati'),
      SettingField.firstDay,
      SettingError.tooEarly,
    ),
    (
      valid.copyWith(firstDay: day(4, 11), lastDay: day(4, 15)),
      SettingField.firstDay,
      SettingError.tooLate,
    ),
    (
      valid.copyWith(lastDay: day(1, 12)),
      SettingField.lastDay,
      SettingError.tooFewDays,
    ),
    (
      valid.copyWith(lastDay: day(4, 11)),
      SettingField.lastDay,
      SettingError.tooManyDays,
    ),
    (
      valid.copyWith(
        lastDay: day(1, 18),
        frequency: const Frequency(timesPerWeek: 3),
      ),
      SettingField.lastDay,
      SettingError.notFullWeeks,
    ),
    for (final n in [0, 7])
      (
        valid.copyWith(frequency: Frequency(timesPerWeek: n)),
        SettingField.frequency,
        SettingError.outOfRange,
      ),
    (
      valid.copyWith(
        checkInWindow: const CheckInWindow(startMinute: 400, endMinute: 400),
      ),
      SettingField.checkInWindow,
      SettingError.windowOrder,
    ),
    (
      valid.copyWith(checkInWindow: const CheckInWindow(endMinute: 1440)),
      SettingField.checkInWindow,
      SettingError.outOfRange,
    ),
    (
      valid.copyWith(penaltyRule: penalty(PenaltyType.points, points: 101)),
      SettingField.penaltyRule,
      SettingError.outOfRange,
    ),
    (
      valid.copyWith(penaltyRule: penalty(PenaltyType.social, text: ' ')),
      SettingField.penaltyRule,
      SettingError.required,
    ),
    (
      valid.copyWith(penaltyRule: penalty(PenaltyType.both, text: 'x' * 201)),
      SettingField.penaltyRule,
      SettingError.tooLong,
    ),
  ];
  for (final (i, (settings, field, error)) in rejected.indexed) {
    test('rejects $i: ${field.name} ${error.name}', () {
      expect(check(settings), {field: error});
      for (final step in WizardStep.values) {
        expect(
          validateSettings(settings, now: now, step: step),
          step == field.step ? {field: error} : isEmpty,
        );
      }
    });
  }

  test('a new challenge only lacks what the owner has to fill in', () {
    final s = ChallengeSettings.initial(now: now, timezone: 'Europe/Istanbul');
    expect(check(s).keys, {
      SettingField.title,
      SettingField.categoryId,
      SettingField.rules,
      SettingField.moderatorId,
    });
    expect(s.schedule.days % 7, 0);
  });

  test('normalized drops what the penalty does not use', () {
    PenaltyRule saved(PenaltyRule p) =>
        valid.copyWith(penaltyRule: p).normalized().penaltyRule;
    expect(saved(penalty(PenaltyType.social)).points, 0);
    expect(saved(penalty(PenaltyType.points)).socialText, '');
    expect(saved(penalty(PenaltyType.both, text: ' x ')).socialText, 'x');
  });

  test('field names are those of the server', () {
    expect(SettingField.parse('checkInWindow'), SettingField.checkInWindow);
    expect(SettingField.parse('nope'), isNull);
    expect(SettingField.parse(null), isNull);
  });
}
