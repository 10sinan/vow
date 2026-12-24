import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/time/time_zones.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/domain/value_objects/challenge_schedule.dart';
import 'package:vow/features/challenges/domain/value_objects/invite_code.dart';

void main() {
  group('startOfDay agrees with the server', () {
    // Also run by functions/src/domain/calendar.test.ts.
    final cases = (jsonDecode(
      File('test/fixtures/day_starts.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>();
    for (final c in cases) {
      final (zone, day) = (c['zone'] as String, c['day'] as String);
      test('$zone $day: ${c['why']}', () {
        final start = ChallengeSchedule.startOfDay(
          CalendarDay.tryParse(day)!,
          zone,
        );
        expect(start, DateTime.parse(c['start'] as String));
        expect(CalendarDay.at(start, zone).key, day);
      });
    }
  });

  test('an unknown zone does not crash', () {
    expect(TimeZones.isKnown('Mars/Base'), isFalse);
    expect(TimeZones.offsetAt(DateTime.utc(2027), 'Mars/Base'), isNull);
    final schedule = ChallengeSchedule.fromInstants(
      DateTime.utc(2027, 1, 11),
      DateTime.utc(2027, 1, 18),
      'Mars/Base',
    );
    expect(schedule.days, 7);
    expect(schedule.start, DateTime.utc(2027, 1, 11));
  });

  test('days are calendar days, and instants convert back', () {
    ChallengeSchedule schedule(String first, String last) => ChallengeSchedule(
      firstDay: CalendarDay.tryParse(first)!,
      lastDay: CalendarDay.tryParse(last)!,
      timezone: 'Europe/Berlin',
    );
    // One of these days has 25 hours.
    final s = schedule('20270901', '20271129');
    expect(s.days, 90);
    expect(s.end.difference(s.start).inHours, 90 * 24 + 1);
    final back = ChallengeSchedule.fromInstants(s.start, s.end, s.timezone);
    expect((back.firstDay, back.lastDay), (s.firstDay, s.lastDay));
    expect(schedule('20270328', '20270328').days, 1);
    expect(schedule('20270328', '20270327').days, 0);
  });

  test('CalendarDay', () {
    for (final key in ['20270229', '20271301', '2027010', '2027-1-1', '']) {
      expect(CalendarDay.tryParse(key), isNull, reason: key);
    }
    expect(CalendarDay(2027, 12, 31).addDays(1).key, '20280101');
    expect(CalendarDay(2028, 2, 28).addDays(1).key, '20280229');
    expect(CalendarDay(2027, 1, 2) > CalendarDay(2027, 1, 1), isTrue);
  });

  test('InviteCode', () {
    expect(InviteCode.tryParse(' ab c2\t34\n'), 'ABC234');
    for (final bad in ['', 'ABC23', 'ABC2345', 'ABC10O', 'ABÇ234', 'x/y234']) {
      expect(InviteCode.tryParse(bad), isNull, reason: bad);
    }
  });
}
