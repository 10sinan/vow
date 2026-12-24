import 'package:meta/meta.dart';
import 'package:vow/core/time/time_zones.dart';

/// A day without a time. Which instants it covers depends on the time zone.
@immutable
final class CalendarDay implements Comparable<CalendarDay> {
  /// Out-of-range values roll over, as in [DateTime].
  factory(int year, int month, int day) =>
      CalendarDay._(DateTime.utc(year, month, day));

  const new _(this._utc);

  /// The day it is in [zone] at [instant].
  factory at(DateTime instant, String zone) {
    final clock = TimeZones.wallClock(instant, zone);
    return CalendarDay(clock.year, clock.month, clock.day);
  }

  /// Reads `yyyyMMdd` (docs/04 §1); `null` if there is no such day.
  static CalendarDay? tryParse(String key) {
    if (!RegExp(r'^\d{8}$').hasMatch(key)) return null;
    final day = CalendarDay(
      int.parse(key.substring(0, 4)),
      int.parse(key.substring(4, 6)),
      int.parse(key.substring(6)),
    );
    return day.key == key ? day : null;
  }

  /// Midnight UTC: only stands for the day, not for an instant.
  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  String get key =>
      '${'$year'.padLeft(4, '0')}${'$month'.padLeft(2, '0')}'
      '${'$day'.padLeft(2, '0')}';

  /// For date pickers and formatting, which work with local dates.
  DateTime toLocalDate() => DateTime(year, month, day);

  CalendarDay addDays(int days) => CalendarDay(year, month, day + days);

  /// Calendar days until [other], whatever the clock does in between.
  int daysUntil(CalendarDay other) => other._utc.difference(_utc).inDays;

  bool operator <(CalendarDay other) => compareTo(other) < 0;
  bool operator >(CalendarDay other) => compareTo(other) > 0;

  @override
  int compareTo(CalendarDay other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is CalendarDay && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => key;
}
