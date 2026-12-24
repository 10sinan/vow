import 'package:vow/core/time/time_zones.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/domain/value_objects/challenge_schedule.dart';

/// The check-in window on somebody else's clock (docs/05 §6), as
/// wall-clock times; the end may be on the next day.
typedef LocalWindow = ({DateTime start, DateTime end});

/// The window of [settings] on [day] as a clock in [zone] shows it; `null` if
/// there is nothing to add, because both clocks agree or a zone is unknown.
LocalWindow? localWindow(
  ChallengeSettings settings,
  CalendarDay day,
  String zone,
) {
  if (!TimeZones.isKnown(zone) || !TimeZones.isKnown(settings.timezone)) {
    return null;
  }
  final start = instantAt(day, settings.checkInWindow.startMinute, settings);
  final end = instantAt(day, settings.checkInWindow.endMinute, settings);
  if (sameClock(start, settings.timezone, zone)) return null;
  return (
    start: TimeZones.wallClock(start, zone),
    end: TimeZones.wallClock(end, zone),
  );
}

/// The day whose window matters at [now]: today, within the challenge.
CalendarDay windowDay(ChallengeSettings settings, DateTime now) {
  if (!TimeZones.isKnown(settings.timezone)) return settings.firstDay;
  final today = CalendarDay.at(now, settings.timezone);
  return today < settings.firstDay
      ? settings.firstDay
      : today > settings.lastDay
      ? settings.lastDay
      : today;
}

/// Whether clocks in both zones show the same at [instant].
bool sameClock(DateTime instant, String a, String b) =>
    TimeZones.offsetAt(instant, a) == TimeZones.offsetAt(instant, b);

/// When the clock of the challenge shows [minute] on [day].
DateTime instantAt(CalendarDay day, int minute, ChallengeSettings settings) {
  final zone = settings.timezone;
  final midnight = ChallengeSchedule.startOfDay(day, zone);
  final guess = midnight.add(Duration(minutes: minute));
  // Not simply "midnight plus minutes" on a day when the clock changes.
  final clock = TimeZones.wallClock(guess, zone);
  final shown =
      day.daysUntil(CalendarDay.at(guess, zone)) * Duration.minutesPerDay +
      clock.hour * Duration.minutesPerHour +
      clock.minute;
  return guess.add(Duration(minutes: minute - shown));
}
