import 'package:vow/core/time/time_zones.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

/// The steps of the wizard, in order.
enum WizardStep { basics, schedule, rules, people }

/// One thing the owner decides; [name] is what the server calls it.
enum SettingField {
  title(WizardStep.basics),
  description(WizardStep.basics),
  categoryId(WizardStep.basics),
  maxParticipants(WizardStep.basics),
  firstDay(WizardStep.schedule),
  lastDay(WizardStep.schedule),
  timezone(WizardStep.schedule),
  frequency(WizardStep.schedule),
  checkInWindow(WizardStep.schedule),
  rules(WizardStep.rules),
  proofRequirements(WizardStep.rules),
  penaltyRule(WizardStep.rules),
  moderatorId(WizardStep.people),
  allowModeratorAsPlayer(WizardStep.people);

  new(this.step);

  final WizardStep step;

  static SettingField? parse(String? name) => values.asNameMap()[name];
}

enum SettingError {
  required,
  tooShort,
  tooLong,
  outOfRange,
  unknownZone,

  /// The first day is today or earlier.
  tooEarly,

  /// The first day is more than [SettingLimits.maxLeadDays] away.
  tooLate,
  tooFewDays,
  tooManyDays,
  notFullWeeks,

  /// The window ends before it starts.
  windowOrder,
}

/// BR-01…03. Lengths are UTF-16 units, as on the server.
abstract final class SettingLimits {
  static const titleMin = 3;
  static const titleMax = 60;
  static const descriptionMax = 500;
  static const rulesMax = 1000;
  static const socialTextMax = 200;
  static const pointsMax = 100;
  static const participantsMin = 2;
  static const participantsMax = 20;
  static const daysMin = 3;
  static const daysMax = 90;
  static const maxLeadDays = 90;
  static const timesPerWeekMax = 6;

  /// People invited in one go.
  static const maxInvitees = 20;
}

/// Everything wrong with [settings], or with one [step] of the wizard.
Map<SettingField, SettingError> validateSettings(
  ChallengeSettings settings, {
  required DateTime now,
  WizardStep? step,
}) {
  final s = settings.normalized();
  final knownZone = TimeZones.isKnown(s.timezone);
  final errors = {
    SettingField.title: _text(
      s.title,
      SettingLimits.titleMin,
      SettingLimits.titleMax,
    ),
    SettingField.description: _text(
      s.description,
      0,
      SettingLimits.descriptionMax,
    ),
    SettingField.categoryId: s.categoryId.isEmpty
        ? SettingError.required
        : null,
    SettingField.maxParticipants: _range(
      s.maxParticipants,
      SettingLimits.participantsMin,
      SettingLimits.participantsMax,
    ),
    SettingField.timezone: knownZone ? null : SettingError.unknownZone,
    SettingField.firstDay: knownZone ? _firstDay(s, now) : null,
    SettingField.lastDay: _length(s),
    SettingField.frequency: s.frequency.isWeekly
        ? _range(s.frequency.timesPerWeek!, 1, SettingLimits.timesPerWeekMax)
        : null,
    SettingField.checkInWindow: _window(s.checkInWindow),
    SettingField.rules: _text(s.rules, 1, SettingLimits.rulesMax),
    SettingField.penaltyRule: _penalty(s.penaltyRule),
    SettingField.moderatorId: s.moderatorId.isEmpty
        ? SettingError.required
        : null,
  };
  return {
    for (final MapEntry(:key, :value) in errors.entries)
      if (step == null || key.step == step) key: ?value,
  };
}

SettingError? _text(String value, int min, int max) {
  if (value.isEmpty && min > 0) return SettingError.required;
  if (value.length < min) return SettingError.tooShort;
  return value.length > max ? SettingError.tooLong : null;
}

SettingError? _range(int value, int min, int max) =>
    value < min || value > max ? SettingError.outOfRange : null;

SettingError? _firstDay(ChallengeSettings s, DateTime now) {
  final ahead = CalendarDay.at(now, s.timezone).daysUntil(s.firstDay);
  if (ahead < 1) return SettingError.tooEarly;
  return ahead > SettingLimits.maxLeadDays ? SettingError.tooLate : null;
}

SettingError? _length(ChallengeSettings s) {
  final days = s.schedule.days;
  if (days < SettingLimits.daysMin) return SettingError.tooFewDays;
  if (days > SettingLimits.daysMax) return SettingError.tooManyDays;
  return s.frequency.isWeekly && days % 7 != 0
      ? SettingError.notFullWeeks
      : null;
}

SettingError? _window(CheckInWindow w) =>
    _range(w.startMinute, 0, 1439) ??
    _range(w.endMinute, 0, 1439) ??
    (w.startMinute < w.endMinute ? null : SettingError.windowOrder);

SettingError? _penalty(PenaltyRule p) =>
    _range(p.points, 0, SettingLimits.pointsMax) ??
    (p.type.hasSocial
        ? _text(p.socialText, 1, SettingLimits.socialTextMax)
        : null);
