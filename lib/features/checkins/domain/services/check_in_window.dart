import 'package:vow/core/time/time_zones.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

enum WindowPhase { notOpenYet, open, closed }

/// The check-in window at one moment: the day in the time zone of the
/// challenge, and `next`, when the day or the phase changes. While the window
/// is open, that is when it closes.
typedef WindowState = ({CalendarDay day, WindowPhase phase, DateTime next});

/// BR-02. Measured on the clock on the wall like on the server; the last minute
/// belongs to the window. `next` is always after [now].
WindowState windowState(ChallengeSettings settings, DateTime now) {
  final (:day, :phase, minute: _) = _at(settings, now);
  return (day: day, phase: phase, next: _nextChange(settings, now));
}

({CalendarDay day, WindowPhase phase, int minute}) _at(
  ChallengeSettings settings,
  DateTime instant,
) {
  final clock = TimeZones.wallClock(instant, settings.timezone);
  final minute = clock.hour * Duration.minutesPerHour + clock.minute;
  final window = settings.checkInWindow;
  return (
    day: CalendarDay(clock.year, clock.month, clock.day),
    minute: minute,
    phase: minute < window.startMinute
        ? WindowPhase.notOpenYet
        : minute <= window.endMinute
        ? WindowPhase.open
        : WindowPhase.closed,
  );
}

DateTime _nextChange(ChallengeSettings settings, DateTime now) {
  final zone = settings.timezone;
  final before = _at(settings, now);
  // The start of this minute; every boundary is a full minute.
  var at = DateTime.fromMillisecondsSinceEpoch(
    now.millisecondsSinceEpoch -
        now.millisecondsSinceEpoch % Duration.millisecondsPerMinute,
    isUtc: true,
  );
  while (true) {
    final here = _at(settings, at);
    final boundary = switch (here.phase) {
      WindowPhase.notOpenYet => settings.checkInWindow.startMinute,
      WindowPhase.open => settings.checkInWindow.endMinute + 1,
      WindowPhase.closed => Duration.minutesPerDay,
    };
    final target = at.add(Duration(minutes: boundary - here.minute));
    final offset = TimeZones.offsetAt(at, zone);
    if (TimeZones.offsetAt(target, zone) == offset) return target;
    // The clock changes before that, which may skip or repeat the boundary.
    var (same, changed) = (
      at.millisecondsSinceEpoch,
      target.millisecondsSinceEpoch,
    );
    while (changed - same > 1) {
      final middle = (same + changed) ~/ 2;
      TimeZones.offsetAt(_utc(middle), zone) == offset
          ? same = middle
          : changed = middle;
    }
    at = _utc(changed);
    final after = _at(settings, at);
    if (after.day != before.day || after.phase != before.phase) return at;
  }
}

DateTime _utc(int ms) => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
