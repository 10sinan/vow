import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/entities/notification_prefs.dart';
import 'package:vow/features/settings/presentation/settings_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late Fakes fakes;
  late FakeUserRepository users;

  Future<void> pump(WidgetTester tester) async {
    fakes = Fakes();
    final FakeAuthRepository auth;
    (auth, users) = signedIn(
      appUser(prefs: const NotificationPrefs(penalties: false)),
    );
    await tester.pumpScreen(
      const SettingsScreen(),
      auth: auth,
      users: users,
      fakes: fakes,
    );
    await tester.pumpAndSettle();
  }

  bool isOn(WidgetTester tester, String key) =>
      tester.widget<SwitchListTile>(find.byKey(Key('pref-$key'))).value;

  Future<void> toggle(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key('pref-$key')));
    await tester.pump();
  }

  testWidgets('shows the stored values and flips at once', (tester) async {
    await pump(tester);
    expect(isOn(tester, 'reminders'), isTrue);
    expect(isOn(tester, 'penalties'), isFalse);
    fakes.profiles.pending = Completer();
    await toggle(tester, 'reminders');
    expect(isOn(tester, 'reminders'), isFalse);
    fakes.profiles.pending!.complete();
    await tester.pumpAndSettle();
    expect(
      fakes.profiles.updates.single.notificationPrefs,
      const NotificationPrefs(reminders: false, penalties: false),
    );
  });

  testWidgets('goes back when saving fails', (tester) async {
    final l10n = await trL10n();
    await pump(tester);
    fakes.profiles.updateResults.add(const Err(Failure.network()));
    await toggle(tester, 'social');
    await tester.pumpAndSettle();
    expect(isOn(tester, 'social'), isTrue);
    expect(find.text(l10n.errorNetwork), findsOne);
  });

  testWidgets('quick changes are written in order, none is lost', (
    tester,
  ) async {
    await pump(tester);
    fakes.profiles
      ..pending = Completer()
      ..updateResults.addAll([
        const Err(Failure.network()),
        const Success(null),
      ]);
    await toggle(tester, 'reminders');
    await toggle(tester, 'reviews');
    // The second write waits for the first.
    expect(fakes.profiles.updates, hasLength(1));
    fakes.profiles.pending!.complete();
    await tester.pumpAndSettle();
    expect(
      fakes.profiles.updates.last.notificationPrefs,
      const NotificationPrefs(
        reminders: false,
        reviews: false,
        penalties: false,
      ),
    );
    expect(isOn(tester, 'reminders'), isFalse);
    expect(isOn(tester, 'reviews'), isFalse);
  });

  testWidgets('leaving the screen neither loses nor reorders a choice', (
    tester,
  ) async {
    fakes = Fakes();
    final FakeAuthRepository auth;
    (auth, users) = signedIn();
    final open = ValueNotifier(true);
    addTearDown(open.dispose);
    await tester.pumpScreen(
      ValueListenableBuilder(
        valueListenable: open,
        builder: (_, open, _) =>
            open ? const SettingsScreen() : const SizedBox(),
      ),
      auth: auth,
      users: users,
      fakes: fakes,
    );
    await tester.pumpAndSettle();
    fakes.profiles.pending = Completer();
    await toggle(tester, 'reminders');
    open.value = false;
    await tester.pumpAndSettle();
    open.value = true;
    await tester.pumpAndSettle();
    expect(isOn(tester, 'reminders'), isFalse);
    await toggle(tester, 'social');
    expect(fakes.profiles.updates, hasLength(1));
    fakes.profiles.pending!.complete();
    await tester.pumpAndSettle();
    expect(
      fakes.profiles.updates.last.notificationPrefs,
      const NotificationPrefs(reminders: false, social: false),
    );
  });
}
