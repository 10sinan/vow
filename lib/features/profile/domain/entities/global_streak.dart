import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

/// Days in a row with an approval in any challenge
/// (modules/leaderboard-penalties BR-24). `lastDay` is `null` before the
/// first one.
typedef GlobalStreak = ({int current, int longest, CalendarDay? lastDay});

/// Review may take days, so the streak is shown for a while after the last
/// approved day, and as 0 after that.
int visibleStreak(GlobalStreak streak, CalendarDay today) {
  final last = streak.lastDay;
  return last != null && last.daysUntil(today) <= 3 ? streak.current : 0;
}
