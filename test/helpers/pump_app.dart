import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vow/app/app.dart';
import 'package:vow/app/config/flavor.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/share/share_text.dart';
import 'package:vow/core/storage/preferences_provider.dart';
import 'package:vow/core/time/clock.dart';
import 'package:vow/features/admin/data/admin_data_providers.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/badges/data/badges_data_providers.dart';
import 'package:vow/features/challenges/data/challenges_data_providers.dart';
import 'package:vow/features/checkins/data/check_ins_data_providers.dart';
import 'package:vow/features/comments/data/comments_data_providers.dart';
import 'package:vow/features/friends/data/friends_data_providers.dart';
import 'package:vow/features/notifications/data/notifications_data_providers.dart';
import 'package:vow/features/penalties/data/penalties_data_providers.dart';
import 'package:vow/features/profile/data/profile_data_providers.dart';
import 'package:vow/features/reports/data/reports_data_providers.dart';
import 'package:vow/features/reviews/data/reviews_data_providers.dart';
import 'package:vow/features/settings/presentation/providers/appearance_providers.dart';

import '../features/challenges/challenge_samples.dart';
import 'fake_admin.dart';
import 'fake_challenges.dart';
import 'fake_check_ins.dart';
import 'fake_notifications.dart';
import 'fake_penalties.dart';
import 'fake_social.dart';
import 'fakes.dart';

extension PumpApp on WidgetTester {
  /// Scrolls the screen's list until the widget with [key] shows, then taps it.
  Future<void> scrollAndTap(String key) async {
    await scrollUntilVisible(
      find.byKey(Key(key)),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await ensureVisible(find.byKey(Key(key)));
    await pumpAndSettle();
    await tap(find.byKey(Key(key)));
    await pumpAndSettle();
  }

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
    Fakes? fakes,
    Map<String, Object> preferences = const {},
    List<Override> extraOverrides = const [],
  }) async {
    SharedPreferences.setMockInitialValues(preferences);
    final prefs = await SharedPreferences.getInstance();
    await pumpWidget(
      ProviderScope(
        overrides: [
          ...fakeOverrides(
            auth: auth ?? FakeAuthRepository(),
            users: users ?? FakeUserRepository(),
            prefs: prefs,
            fakes: fakes,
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

/// Pumps the whole app (real router + guard) with fake repositories.
Future<void> pumpVowApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  FakeUserRepository? users,
  Fakes? fakes,
  Map<String, Object> prefs = const {},
  bool settles = true,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            flavor: Flavor.dev,
            appName: 'Vow Dev',
            useEmulator: false,
          ),
        ),
        ...fakeOverrides(
          auth: auth,
          users: users ?? FakeUserRepository(),
          prefs: preferences,
          fakes: fakes,
        ),
      ],
      child: const VowApp(),
    ),
  );
  if (settles) await tester.pumpAndSettle();
}

/// Navigates like a deep link or a notification would.
void goTo(WidgetTester tester, String location) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);

/// Provider overrides that replace every Firebase-backed dependency.
List<Override> fakeOverrides({
  required FakeAuthRepository auth,
  required FakeUserRepository users,
  required SharedPreferences prefs,
  Fakes? fakes,
}) {
  final f = fakes ?? Fakes();
  return [
    authRepositoryProvider.overrideWithValue(auth),
    userRepositoryProvider.overrideWithValue(users),
    sharedPreferencesProvider.overrideWithValue(prefs),
    analyticsProvider.overrideWithValue(f.analytics),
    friendshipRepositoryProvider.overrideWithValue(f.friendships),
    userSearchRepositoryProvider.overrideWithValue(f.search),
    profileRepositoryProvider.overrideWithValue(f.profiles),
    streakRepositoryProvider.overrideWithValue(f.streaks),
    penaltyRepositoryProvider.overrideWithValue(f.penalties),
    commentRepositoryProvider.overrideWithValue(f.comments),
    badgeRepositoryProvider.overrideWithValue(f.badges),
    notificationRepositoryProvider.overrideWithValue(f.notifications),
    avatarPickerProvider.overrideWithValue(f.picker),
    reportRepositoryProvider.overrideWithValue(f.reports),
    moderationRepositoryProvider.overrideWithValue(f.moderation),
    roleRepositoryProvider.overrideWithValue(f.roles),
    catalogRepositoryProvider.overrideWithValue(f.catalog),
    deviceLanguageProvider.overrideWithValue(AppLanguage.tr),
    deviceTimezoneProvider.overrideWith((_) async => 'Europe/Istanbul'),
    challengeRepositoryProvider.overrideWithValue(f.challenges),
    challengeCategoryRepositoryProvider.overrideWithValue(f.categories),
    checkInRepositoryProvider.overrideWithValue(f.checkIns),
    proofPhotoRepositoryProvider.overrideWithValue(f.proofPhotos),
    proofPhotoPickerProvider.overrideWithValue(f.proofPicker),
    reviewRepositoryProvider.overrideWithValue(f.reviews),
    clockProvider.overrideWithValue(() => f.now),
    shareTextProvider.overrideWithValue((text) async => f.shared.add(text)),
    availableTimezonesProvider.overrideWith(
      (_) async => const ['America/New_York', 'Europe/Istanbul', 'UTC'],
    ),
  ];
}

/// The fakes behind everything but the session.
class Fakes {
  final friendships = FakeFriendshipRepository();
  final search = FakeUserSearchRepository();
  final profiles = FakeProfileRepository();
  final picker = FakeAvatarPicker();
  final reports = FakeReportRepository();
  final moderation = FakeModerationRepository();
  final roles = FakeRoleRepository();
  final catalog = FakeCatalogRepository();
  final analytics = NoopAnalytics();
  final challenges = FakeChallengeRepository();
  final categories = FakeChallengeCategoryRepository();
  final checkIns = FakeCheckInRepository();
  final reviews = FakeReviewRepository();
  final penalties = FakePenaltyRepository();
  final streaks = FakeStreakRepository();
  final comments = FakeCommentRepository();
  final badges = FakeBadgeRepository();
  final notifications = FakeNotificationRepository();
  final proofPhotos = FakeProofPhotoRepository();
  final proofPicker = FakeProofPhotoPicker();

  /// The time the app sees.
  DateTime now = testNow;

  /// Texts given to the share sheet.
  final shared = <String>[];
}

/// `u1`, signed in with a complete profile.
(FakeAuthRepository, FakeUserRepository) signedIn([AppUser? user]) => (
  FakeAuthRepository(initial: verifiedUser),
  FakeUserRepository()..current = user ?? appUser(),
);

class NoopAnalytics implements Analytics {
  final events = <String>[];

  /// The parameters of [events], in the same order.
  final parameters = <Map<String, Object>>[];

  @override
  Future<void> log(String name, [Map<String, Object>? parameters]) async {
    events.add(name);
    this.parameters.add(parameters ?? const {});
  }
}

/// Turkish strings for assertions.
Future<AppLocalizations> trL10n() =>
    AppLocalizations.delegate.load(const Locale('tr'));
