import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/services/validate_settings.dart';

/// Why [field] is not valid, next to the field.
String settingMessage(
  AppLocalizations l10n,
  SettingField field,
  SettingError error,
  ChallengeSettings settings,
) => switch (error) {
  SettingError.required => switch (field) {
    SettingField.categoryId => l10n.settingChooseCategory,
    SettingField.moderatorId => l10n.settingChooseModerator,
    _ => l10n.validationRequired,
  },
  SettingError.tooShort => l10n.settingTooShort(SettingLimits.titleMin),
  SettingError.tooLong => l10n.settingTooLong(switch (field) {
    SettingField.title => SettingLimits.titleMax,
    SettingField.description => SettingLimits.descriptionMax,
    SettingField.rules => SettingLimits.rulesMax,
    _ => SettingLimits.socialTextMax,
  }),
  SettingError.outOfRange => switch (field) {
    SettingField.maxParticipants => l10n.settingRange(
      SettingLimits.participantsMin,
      SettingLimits.participantsMax,
    ),
    SettingField.frequency => l10n.settingRange(
      1,
      SettingLimits.timesPerWeekMax,
    ),
    _ => l10n.settingRange(0, SettingLimits.pointsMax),
  },
  SettingError.unknownZone => l10n.settingUnknownZone,
  SettingError.tooEarly => l10n.settingTooEarly,
  SettingError.tooLate => l10n.settingTooLate(SettingLimits.maxLeadDays),
  SettingError.tooFewDays || SettingError.tooManyDays =>
    settings.frequency.isWeekly
        ? l10n.settingDays(7, 84)
        : l10n.settingDays(SettingLimits.daysMin, SettingLimits.daysMax),
  SettingError.notFullWeeks => l10n.settingFullWeeks,
  SettingError.windowOrder => l10n.settingWindowOrder,
};
