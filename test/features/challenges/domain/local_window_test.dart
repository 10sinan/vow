import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/services/local_window.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

import '../challenge_samples.dart';

void main() {
  final day = CalendarDay(2027, 1, 11);

  test('05:00–23:59 in Istanbul is 21:00–15:59 in New York', () {
    final local = localWindow(sampleSettings, day, 'America/New_York')!;
    expect(
      (local.start.day, local.start.hour, local.start.minute),
      (10, 21, 0),
    );
    expect((local.end.day, local.end.hour, local.end.minute), (11, 15, 59));
  });

  test('nothing to add for the same clock or an unknown zone', () {
    expect(localWindow(sampleSettings, day, 'Europe/Istanbul'), isNull);
    // Another name for the same offset.
    expect(localWindow(sampleSettings, day, 'Asia/Riyadh'), isNull);
    expect(localWindow(sampleSettings, day, 'Mars/Base'), isNull);
    expect(
      localWindow(sampleSettings.copyWith(timezone: 'x'), day, 'UTC'),
      isNull,
    );
  });

  test('a time on a day when the clock changes is what the clock shows', () {
    // Berlin skips 02:00–03:00 on 28 March 2027.
    final settings = sampleSettings.copyWith(timezone: 'Europe/Berlin');
    final change = CalendarDay(2027, 3, 28);
    expect(instantAt(change, 5 * 60, settings), DateTime.utc(2027, 3, 28, 3));
    expect(
      instantAt(change, 23 * 60 + 59, settings),
      DateTime.utc(2027, 3, 28, 21, 59),
    );
    expect(instantAt(change, 60, settings), DateTime.utc(2027, 3, 28));
    // 25 hours long.
    final back = CalendarDay(2027, 10, 31);
    expect(
      instantAt(back, 23 * 60 + 59, settings),
      DateTime.utc(2027, 10, 31, 22, 59),
    );
  });

  test('a window that starts at midnight', () {
    final settings = sampleSettings.copyWith(
      checkInWindow: const CheckInWindow(startMinute: 0, endMinute: 60),
    );
    final local = localWindow(settings, day, 'UTC')!;
    expect((local.start.day, local.start.hour), (10, 21));
    expect((local.end.day, local.end.hour), (10, 22));
  });
}
