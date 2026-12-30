import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

/// `mod` (Hakan), `u2` (Bora) and `u3` (Can), next to the signed-in `u1`.
FakeUserRepository usersWithFriends() => FakeUserRepository()
  ..current = appUser()
  ..others.addAll({
    for (final (uid, name) in [('mod', 'Hakan'), ('u2', 'Bora'), ('u3', 'Can')])
      uid: () =>
          Stream.value(appUser(uid: uid, username: uid, displayName: name)),
  });

/// Fakes in which `mod`, `u2` and `u3` are friends of `u1`.
Fakes fakesWithFriends() => Fakes()
  ..friendships.records = [
    friendshipWith('mod'),
    friendshipWith('u2'),
    friendshipWith('u3'),
  ];

extension ChallengeApp on WidgetTester {
  /// Starts the whole app signed in and opens [location].
  Future<AppLocalizations> openApp(
    String location,
    Fakes fakes, {
    FakeAuthRepository? auth,
    FakeUserRepository? users,
  }) async {
    // The app follows the phone.
    platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(platformDispatcher.clearLocalesTestValue);
    await pumpVowApp(
      this,
      auth: auth ?? FakeAuthRepository(initial: verifiedUser),
      users: users ?? usersWithFriends(),
      fakes: fakes,
    );
    goTo(this, location);
    // No pumpAndSettle: a skeleton never settles.
    await settle();
    return await trL10n();
  }

  /// Long enough for a transition, for a delayed skeleton and for the stub that
  /// is torn off before the form closes.
  Future<void> settle() async {
    for (var i = 0; i < 22; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }

  Finder byKey(String key) => find.byKey(Key(key));

  Future<void> tapKey(String key) async {
    final target = byKey(key);
    // A field that was just typed into still scrolls into view.
    await settle();
    await ensureVisible(target);
    await settle();
    await tap(target);
    await settle();
  }

  /// Tall enough for everything on a screen: lists only build what shows.
  void useTallScreen() {
    view
      ..physicalSize = const Size(1200, 5000)
      ..devicePixelRatio = 2;
    addTearDown(view.reset);
  }

  /// Double text size on a small phone (docs/05 §7).
  void useLargeText() {
    view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      view.reset();
      platformDispatcher.clearTextScaleFactorTestValue();
    });
  }
}
