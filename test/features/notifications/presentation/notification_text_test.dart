import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/notifications/presentation/notification_location.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_format.dart';

import '../../../helpers/pump_app.dart';
import '../../checkins/check_in_samples.dart';
import '../notification_samples.dart';

void main() {
  /// The texts and formats of [language].
  Future<(AppLocalizations, ChallengeFormat)> load(
    WidgetTester tester,
    String language,
  ) async {
    late (AppLocalizations, ChallengeFormat) loaded;
    await tester.pumpLocalized(
      Builder(
        builder: (context) {
          loaded = (AppLocalizations.of(context), ChallengeFormat.of(context));
          return const SizedBox();
        },
      ),
      locale: Locale(language),
    );
    await tester.pumpAndSettle();
    return loaded;
  }

  test('every kind leads to its screen (BR-11)', () {
    for (final c in notificationCases) {
      expect(notificationLocation(c.event), c.location, reason: c.tr);
    }
  });

  testWidgets('every kind has its text in both languages', (tester) async {
    for (final language in ['tr', 'en']) {
      final (l10n, format) = await load(tester, language);
      for (final c in notificationCases) {
        expect(
          notificationText(l10n, format, c.event, actor: 'Bora'),
          language == 'tr' ? c.tr : c.en,
        );
      }
    }
  });

  testWidgets('how long ago', (tester) async {
    for (final (language, expected) in [
      (
        'tr',
        [
          'az önce',
          'az önce',
          '1 dakika önce',
          '59 dakika önce',
          '1 saat önce',
          '23 saat önce',
          '1 gün önce',
          '6 gün önce',
          '6 Oca 2027',
        ],
      ),
      (
        'en',
        [
          'just now',
          'just now',
          '1 minute ago',
          '59 minutes ago',
          '1 hour ago',
          '23 hours ago',
          '1 day ago',
          '6 days ago',
          'Jan 6, 2027',
        ],
      ),
    ]) {
      final (l10n, format) = await load(tester, language);
      expect([
        for (final age in const [
          // The clock of the phone is slow.
          Duration(minutes: -3),
          Duration(seconds: 59),
          Duration(minutes: 1),
          Duration(minutes: 59),
          Duration(hours: 1),
          Duration(hours: 23),
          Duration(days: 1),
          Duration(days: 6, hours: 23),
          Duration(days: 7),
        ])
          timeAgo(
            l10n,
            format,
            activeNow.subtract(age),
            now: activeNow,
            timezone: 'Europe/Istanbul',
          ),
      ], expected);
    }
  });

  testWidgets('the date is the one on the phone', (tester) async {
    final (l10n, format) = await load(tester, 'tr');
    // 01:00 of the next day in Istanbul.
    expect(
      timeAgo(
        l10n,
        format,
        DateTime.utc(2027, 1, 2, 22),
        now: activeNow,
        timezone: 'Europe/Istanbul',
      ),
      format.day(CalendarDay(2027, 1, 3)),
    );
  });
}
