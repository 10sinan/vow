import 'package:meta/meta.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

/// First and last day in a time zone, and the instants they stand for (BR-02).
@immutable
final class ChallengeSchedule {
  const new({
    required this.firstDay,
    required this.lastDay,
    required this.timezone,
  });

  /// From stored instants. In a zone the app does not know, the days are
  /// those in UTC.
  factory fromInstants(DateTime start, DateTime end, String timezone) =>
      ChallengeSchedule(
        firstDay: CalendarDay.at(start, timezone),
        lastDay: CalendarDay.at(end, timezone).addDays(-1),
        timezone: timezone,
      );

  final CalendarDay firstDay;
  final CalendarDay lastDay;
  final String timezone;

  /// Both ends included. Calendar days, not a difference in hours.
  int get days => firstDay.daysUntil(lastDay) + 1;

  DateTime get start => startOfDay(firstDay, timezone);

  /// Not part of the challenge any more: the day after the last one begins.
  DateTime get end => startOfDay(lastDay.addDays(1), timezone);

  /// The first instant of [day]. Not always 00:00, because some zones move the
  /// clock forward at midnight. Looks for the point where the day changes,
  /// exactly like `startOfDay` on the server (functions/src/domain/calendar).
  static DateTime startOfDay(CalendarDay day, String zone) {
    const hour = Duration.millisecondsPerHour;
    final utc = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).millisecondsSinceEpoch;
    // Offsets range from UTC-12 to UTC+14.
    var before = utc - 15 * hour;
    var start = utc + 13 * hour;
    while (start - before > 1) {
      final middle = (before + start) ~/ 2;
      if (CalendarDay.at(_instant(middle), zone) < day) {
        before = middle;
      } else {
        start = middle;
      }
    }
    return _instant(start);
  }

  static DateTime _instant(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}
