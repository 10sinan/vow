import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/profile/domain/entities/global_streak.dart';

void main() {
  final today = CalendarDay(2027, 1, 13);
  GlobalStreak streak(int? daysAgo) => (
    current: 4,
    longest: 7,
    lastDay: daysAgo == null ? null : today.addDays(-daysAgo),
  );

  test('shown as long as review may still be catching up (BR-24)', () {
    expect(visibleStreak(streak(0), today), 4);
    expect(visibleStreak(streak(3), today), 4);
    expect(visibleStreak(streak(4), today), 0);
  });

  test('a day that is ahead of the viewer counts', () {
    expect(visibleStreak(streak(-1), today), 4);
  });

  test('no approval yet', () {
    expect(visibleStreak(streak(null), today), 0);
  });
}
