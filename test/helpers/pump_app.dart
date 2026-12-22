import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/storage/preferences_provider.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';

import 'fakes.dart';

extension PumpApp on WidgetTester {
  /// Pumps [widget] inside a localized MaterialApp (Turkish by default).
  Future<void> pumpLocalized(
    Widget widget, {
    Locale locale = const Locale('tr'),
  }) => pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(body: widget),
    ),
  );

  /// Pumps a single [screen] with fake repositories and no Firebase.
  Future<void> pumpScreen(
    Widget screen, {
    FakeAuthRepository? auth,
    FakeUserRepository? users,
    List<Override> extraOverrides = const [],
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await pumpWidget(
      ProviderScope(
        overrides: [
          ...fakeOverrides(
            auth: auth ?? FakeAuthRepository(),
            users: users ?? FakeUserRepository(),
            prefs: prefs,
          ),
          ...extraOverrides,
        ],
        child: MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: screen,
        ),
      ),
    );
    await pump();
  }
}

/// Provider overrides that replace every Firebase-backed dependency.
List<Override> fakeOverrides({
  required FakeAuthRepository auth,
  required FakeUserRepository users,
  required SharedPreferences prefs,
}) => [
  authRepositoryProvider.overrideWithValue(auth),
  userRepositoryProvider.overrideWithValue(users),
  sharedPreferencesProvider.overrideWithValue(prefs),
  analyticsProvider.overrideWithValue(NoopAnalytics()),
  deviceTimezoneProvider.overrideWith((_) async => 'Europe/Istanbul'),
  availableTimezonesProvider.overrideWith(
    (_) async => const ['America/New_York', 'Europe/Istanbul', 'UTC'],
  ),
];

class NoopAnalytics implements Analytics {
  final events = <String>[];

  @override
  Future<void> log(String name, [Map<String, Object>? parameters]) async =>
      events.add(name);
}

/// Turkish strings for assertions.
Future<AppLocalizations> trL10n() =>
    AppLocalizations.delegate.load(const Locale('tr'));
