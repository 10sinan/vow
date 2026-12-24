import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vow/app/app.dart';
import 'package:vow/app/config/flavor.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

/// Pumps the whole app (real router + guard) with fake repositories.
Future<void> pumpVowApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  FakeUserRepository? users,
  Fakes? fakes,
  Map<String, Object> prefs = const {},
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
  await tester.pumpAndSettle();
}

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('nav-profile')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('profile-settings')));
  await tester.pumpAndSettle();
}

/// Navigates like a deep link or a notification would.
void goTo(WidgetTester tester, String location) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);

void main() {
  testWidgets('signed out on first launch: /splash → /onboarding', (
    tester,
  ) async {
    await pumpVowApp(tester, auth: FakeAuthRepository());
    expect(find.byKey(const Key('onboarding')), findsOne);
  });

  testWidgets('onboarding seen: /splash → /login', (tester) async {
    await pumpVowApp(
      tester,
      auth: FakeAuthRepository(),
      prefs: {'onboarding_seen': true},
    );
    expect(find.byKey(const Key('login-email')), findsOne);
  });

  testWidgets('finishing onboarding opens login and is remembered', (
    tester,
  ) async {
    await pumpVowApp(tester, auth: FakeAuthRepository());
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('onboarding-next')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('login-email')), findsOne);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_seen'), isTrue);
  });

  testWidgets('sign-in → users/{uid} arrives → home → settings', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    final users = FakeUserRepository();
    await pumpVowApp(
      tester,
      auth: auth,
      users: users,
      prefs: {'onboarding_seen': true},
    );

    await tester.enterText(find.byKey(const Key('login-email')), 'a@b.co');
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('login-password')),
        matching: find.byType(EditableText),
      ),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    await tester.pump();
    // Verified, but the profile document has not arrived: wait on splash.
    expect(find.byKey(const Key('splash')), findsOne);

    users.emit(appUser());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home')), findsOne);

    await openSettings(tester);
    expect(find.byKey(const Key('settings')), findsOne);
  });

  testWidgets('unverified account lands on /verify-email', (tester) async {
    await pumpVowApp(tester, auth: FakeAuthRepository(initial: unverifiedUser));
    expect(find.byKey(const Key('verify-confirm')), findsOne);
  });

  testWidgets('verifying moves on to profile setup', (tester) async {
    final auth = FakeAuthRepository(initial: unverifiedUser)
      ..reloadResult = null;
    final users = FakeUserRepository();
    await pumpVowApp(tester, auth: auth, users: users);

    auth.emit(verifiedUser);
    users.emit(appUser(username: null));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('setup-username')), findsOne);

    // completeProfile succeeds → the document gains a username → home.
    users.emit(appUser());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home')), findsOne);
  });

  testWidgets('a ban while signed in moves the user to /blocked', (
    tester,
  ) async {
    final users = FakeUserRepository()..current = appUser();
    await pumpVowApp(
      tester,
      auth: FakeAuthRepository(initial: verifiedUser),
      users: users,
    );
    expect(find.byKey(const Key('home')), findsOne);

    users.emit(appUser(status: UserStatus.banned));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('blocked-sign-out')), findsOne);

    await tester.tap(find.byKey(const Key('blocked-sign-out')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-email')), findsOne);
  });

  testWidgets('deleting the account from Settings ends on /login', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initial: verifiedUser);
    final users = FakeUserRepository()..current = appUser();
    await pumpVowApp(
      tester,
      auth: auth,
      users: users,
      prefs: {'onboarding_seen': true},
    );
    await openSettings(tester);
    await tester.scrollAndTap('settings-delete-account');
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('reauth-password')),
        matching: find.byType(EditableText),
      ),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('reauth-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-confirm')));
    await tester.pumpAndSettle();

    expect(auth.calls, ['reauth', 'delete']);
    expect(find.byKey(const Key('login-email')), findsOne);
    expect(find.byKey(const Key('settings')), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registering lands on /verify-email', (tester) async {
    final auth = FakeAuthRepository();
    await pumpVowApp(tester, auth: auth, prefs: {'onboarding_seen': true});
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('register-email')), 'a@b.co');
    for (final key in ['register-password', 'register-confirm']) {
      await tester.enterText(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(EditableText),
        ),
        'secret123',
      );
    }
    await tester.tap(find.byKey(const Key('register-consent')));
    await tester.ensureVisible(find.byKey(const Key('register-submit')));
    await tester.tap(find.byKey(const Key('register-submit')));
    await tester.pumpAndSettle();

    expect(auth.calls, ['signUp:a@b.co']);
    expect(find.byKey(const Key('verify-confirm')), findsOne);
    expect(tester.takeException(), isNull);
  });

  group('tabs and profile routes', () {
    late FakeAuthRepository auth;
    late FakeUserRepository users;
    late Fakes fakes;

    setUp(() {
      (auth, users) = signedIn();
      users.others['u2'] = () => Stream.value(
        appUser(uid: 'u2', username: 'bora', displayName: 'Bora'),
      );
      fakes = Fakes();
    });

    Future<void> start(WidgetTester tester) => pumpVowApp(
      tester,
      auth: auth,
      users: users,
      fakes: fakes,
      prefs: {'onboarding_seen': true},
    );

    testWidgets('the badge follows incoming requests', (tester) async {
      await start(tester);
      expect(find.text('1'), findsNothing);
      fakes.friendships.emit([friendshipFor(FriendRelation.incoming, 'u2')!]);
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOne);
    });

    testWidgets('a tab keeps its state', (tester) async {
      fakes.friendships.records = [
        friendshipFor(FriendRelation.incoming, 'u2')!,
      ];
      await start(tester);
      await tester.tap(find.byKey(const Key('nav-friends')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('friends-requests-tab')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('friend-accept-u2')), findsOne);

      await tester.tap(find.byKey(const Key('nav-home')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('nav-friends')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('friend-accept-u2')), findsOne);
    });

    testWidgets('/users/<me> opens the own profile', (tester) async {
      await start(tester);
      goTo(tester, AppRoutes.user('u1'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profile')), findsOne);
      expect(find.byKey(const Key('user-profile')), findsNothing);

      goTo(tester, AppRoutes.user('u2'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('user-profile')), findsOne);
      expect(find.text('Bora'), findsOne);
    });

    testWidgets('saving closes the edit screen although the profile changes '
        'at the same moment', (tester) async {
      await start(tester);
      await tester.tap(find.byKey(const Key('nav-profile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile-edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('edit-display-name')), 'Ada');
      fakes.profiles.pending = Completer();
      await tester.tap(find.byKey(const Key('edit-save')));
      await tester.pump();
      // The live document arrives together with the result of the write.
      users.emit(appUser(displayName: 'Ada'));
      fakes.profiles.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('edit-profile')), findsNothing);
      expect(find.text('Ada'), findsOne);
    });

    testWidgets('the new routes need a session', (tester) async {
      auth = FakeAuthRepository();
      await start(tester);
      for (final location in [
        AppRoutes.friends,
        AppRoutes.userSearch,
        AppRoutes.user('u2'),
        AppRoutes.profile,
        AppRoutes.editProfile,
        AppRoutes.blockedUsers,
      ]) {
        goTo(tester, location);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('login-email')), findsOne);
      }
      expect(fakes.friendships.calls, isEmpty);
    });

    testWidgets('signing out closes the friendship stream', (tester) async {
      fakes.friendships.records = [
        friendshipFor(FriendRelation.friends, 'u2')!,
      ];
      await start(tester);
      await tester.tap(find.byKey(const Key('nav-friends')));
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);
      expect(fakes.friendships.listening, {'u1'});

      auth.emit(null);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('login-email')), findsOne);
      expect(fakes.friendships.listening, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the next account never sees the previous list', (
      tester,
    ) async {
      fakes.friendships.records = [
        friendshipFor(FriendRelation.friends, 'u2')!,
      ];
      await start(tester);
      await tester.tap(find.byKey(const Key('nav-friends')));
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);

      // Straight to another account; its list has not arrived yet.
      fakes.friendships.records = null;
      users.others['u9'] = () =>
          Stream.value(appUser(uid: 'u9', username: 'zeki'));
      auth.emit(
        const AuthUser(uid: 'u9', email: 'z@b.co', emailVerified: true),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump();
        if (i > 0) expect(find.text('Bora'), findsNothing);
      }
      expect(fakes.friendships.listening, isNot(contains('u1')));
    });
  });

  group('appearance (BR-11)', () {
    testWidgets('theme and language apply at once and survive a restart', (
      tester,
    ) async {
      final (auth, users) = signedIn();
      final fakes = Fakes();
      await pumpVowApp(tester, auth: auth, users: users, fakes: fakes);
      expect(fakes.profiles.updates, isEmpty);
      await openSettings(tester);
      await tester.scrollAndTap('settings-theme');
      // The test device speaks English.
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      await tester.scrollAndTap('settings-language');
      await tester.tap(find.text('Türkçe'));
      await tester.pumpAndSettle();
      expect(find.text('Ayarlar'), findsOne);
      expect(fakes.profiles.updates, isEmpty);
      await tester.scrollAndTap('settings-language');
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      MaterialApp app() => tester.widget(find.byType(MaterialApp));
      expect(app().themeMode, ThemeMode.dark);
      expect(find.text('Settings'), findsOne);
      expect(fakes.profiles.updates.single.locale, 'en');

      final saved = await SharedPreferences.getInstance();
      final values = {for (final key in saved.getKeys()) key: saved.get(key)!};
      await tester.pumpWidget(const SizedBox());
      final (auth2, users2) = signedIn(appUser(locale: 'en'));
      await pumpVowApp(tester, auth: auth2, users: users2, prefs: values);
      expect(app().themeMode, ThemeMode.dark);
      expect(app().locale, const Locale('en'));
    });

    testWidgets('the device language is saved when a session starts, but a '
        'change made on another device is left alone', (tester) async {
      final (auth, users) = signedIn(appUser(locale: 'en'));
      final fakes = Fakes();
      await pumpVowApp(tester, auth: auth, users: users, fakes: fakes);
      expect(fakes.profiles.updates.single.locale, 'tr');
      users
        ..emit(appUser())
        ..emit(appUser(locale: 'en'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.updates, hasLength(1));
    });

    testWidgets('switching back quickly leaves the last language', (
      tester,
    ) async {
      final (auth, users) = signedIn();
      final fakes = Fakes();
      await pumpVowApp(tester, auth: auth, users: users, fakes: fakes);
      await openSettings(tester);
      fakes.profiles.pending = Completer();
      await tester.scrollAndTap('settings-language');
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.scrollAndTap('settings-language');
      await tester.tap(find.text('Türkçe'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.updates, hasLength(1));
      fakes.profiles.pending!.complete();
      await tester.pumpAndSettle();
      expect([for (final u in fakes.profiles.updates) u.locale], ['en', 'tr']);
    });
  });
}
