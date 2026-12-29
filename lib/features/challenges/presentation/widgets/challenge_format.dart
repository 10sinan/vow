import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/time/time_zones.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/services/local_window.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/domain/value_objects/challenge_schedule.dart';

/// Icons a category can name. Flutter cannot look one up by name, and unused
/// icons are removed from the build, so the supported ones are listed here.
const categoryIcons = <String, IconData>{
  'fitness_center': Icons.fitness_center_rounded,
  'directions_walk': Icons.directions_walk_rounded,
  'directions_run': Icons.directions_run_rounded,
  'directions_bike': Icons.directions_bike_rounded,
  'menu_book': Icons.menu_book_rounded,
  'alarm': Icons.alarm_rounded,
  'bedtime': Icons.bedtime_rounded,
  'restaurant': Icons.restaurant_rounded,
  'water_drop': Icons.water_drop_rounded,
  'school': Icons.school_rounded,
  'self_improvement': Icons.self_improvement_rounded,
  'music_note': Icons.music_note_rounded,
  'savings': Icons.savings_rounded,
  'category': Icons.category_rounded,
};

IconData categoryIcon(String name) =>
    categoryIcons[name] ?? Icons.category_rounded;

/// Dates and times of a challenge in the language of the app. Times are in the
/// time zone of the challenge unless they say otherwise (docs/05 §6).
class ChallengeFormat {
  factory of(BuildContext context) => ChallengeFormat._(
    AppLocalizations.of(context),
    MaterialLocalizations.of(context),
    MediaQuery.alwaysUse24HourFormatOf(context),
  );

  const new _(this._l10n, this._material, this._force24);

  final AppLocalizations _l10n;
  final MaterialLocalizations _material;
  final bool _force24;

  String day(CalendarDay day) =>
      DateFormat.yMMMd(_l10n.localeName).format(day.toLocalDate());

  /// Without the year, for days of a running challenge.
  String shortDay(CalendarDay day) =>
      DateFormat.MMMd(_l10n.localeName).format(day.toLocalDate());

  /// The year is only repeated when it changes.
  String days(ChallengeSchedule s) => _l10n.challengeDates(
    s.firstDay.year == s.lastDay.year
        ? DateFormat.MMMd(_l10n.localeName).format(s.firstDay.toLocalDate())
        : day(s.firstDay),
    day(s.lastDay),
  );

  String minute(int minute) =>
      _time(TimeOfDay(hour: minute ~/ 60, minute: minute % 60));

  String _time(TimeOfDay time) =>
      _material.formatTimeOfDay(time, alwaysUse24HourFormat: _force24);

  /// A wall-clock time that has already been moved to its zone.
  String _dateTime(DateTime clock) =>
      '${DateFormat.MMMd(_l10n.localeName).format(clock)} '
      '${_time(TimeOfDay.fromDateTime(clock))}';

  String window(CheckInWindow w) =>
      _l10n.timeRange(minute(w.startMinute), minute(w.endMinute));

  /// The window on the clock in [zone]; `null` if it shows the same. Of today
  /// while the challenge runs: a clock change moves it.
  String? windowIn(
    ChallengeSettings settings,
    String? zone, {
    required DateTime now,
  }) {
    if (zone == null) return null;
    final local = localWindow(settings, windowDay(settings, now), zone);
    if (local == null) return null;
    final end = _time(TimeOfDay.fromDateTime(local.end));
    return _l10n.yourTime(
      _l10n.timeRange(
        _time(TimeOfDay.fromDateTime(local.start)),
        local.start.day == local.end.day ? end : _l10n.nextDay(end),
      ),
    );
  }

  /// When the challenge starts, with the time in [zone] if it differs.
  String start(DateTime start, String challengeZone, String? zone) {
    final text = _dateTime(TimeZones.wallClock(start, challengeZone));
    if (zone == null ||
        !TimeZones.isKnown(zone) ||
        sameClock(start, challengeZone, zone)) {
      return text;
    }
    final local = _l10n.yourTime(_dateTime(TimeZones.wallClock(start, zone)));
    return '$text ($local)';
  }

  /// The time of day of [instant] in the challenge, with the one in [zone] if
  /// it differs.
  String clock(DateTime instant, String challengeZone, String? zone) {
    String at(String zone) =>
        _time(TimeOfDay.fromDateTime(TimeZones.wallClock(instant, zone)));
    final text = at(challengeZone);
    return zone == null ||
            !TimeZones.isKnown(zone) ||
            sameClock(instant, challengeZone, zone)
        ? text
        : '$text (${_l10n.yourTime(at(zone))})';
  }

  String frequency(Frequency f) => f.isWeekly
      ? _l10n.frequencyWeekly(f.timesPerWeek!)
      : _l10n.frequencyDaily;
}

String statusLabel(AppLocalizations l10n, ChallengeStatus status) =>
    switch (status) {
      ChallengeStatus.draft => l10n.statusDraft,
      ChallengeStatus.pending => l10n.statusPending,
      ChallengeStatus.active => l10n.statusActive,
      ChallengeStatus.frozen => l10n.statusFrozen,
      ChallengeStatus.completed => l10n.statusCompleted,
      ChallengeStatus.cancelled => l10n.statusCancelled,
    };
