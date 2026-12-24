import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/auth/domain/entities/user_stats.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/screens/setup_profile_screen.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';
import 'package:vow/features/profile/presentation/providers/avatar_controller.dart';
import 'package:vow/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:vow/features/profile/presentation/screens/profile_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeUserRepository users;
  late Fakes fakes;

  setUp(() {
    (auth, users) = signedIn(
      appUser(bio: 'Merhaba', stats: const UserStats(challengesWon: 7)),
    );
    fakes = Fakes();
  });

  Finder key(String k) => find.byKey(Key(k));

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.pumpScreen(screen, auth: auth, users: users, fakes: fakes);
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  group('Profile (S20)', () {
    testWidgets('data', (tester) async {
      await pump(tester, const ProfileScreen());
      for (final text in ['Ayşe', '@ayse', 'Merhaba', '7']) {
        expect(find.text(text), findsOne);
      }
      expect(key('profile-add-bio'), findsNothing);
    });

    testWidgets('an empty bio invites to write one', (tester) async {
      users.current = appUser();
      await pump(tester, const ProfileScreen());
      expect(key('profile-add-bio'), findsOne);
    });

    testWidgets('loading', (tester) async {
      users.current = null;
      await pump(tester, const ProfileScreen());
      await tester.pump(const Duration(milliseconds: 301));
      expect(find.byType(Skeleton), findsWidgets);
    });

    testWidgets('error', (tester) async {
      await tester.pumpScreen(
        const ProfileScreen(),
        auth: auth,
        users: users,
        fakes: fakes,
        extraOverrides: [
          currentAppUserProvider.overrideWith(
            (_) => Stream.error(const Failure.network()),
          ),
        ],
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(AppErrorView), findsOne);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Edit profile', () {
    /// Below another page, so that saving has somewhere to return to.
    Future<void> open(WidgetTester tester) async {
      await pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EditProfileScreen(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('saves only what changed and goes back', (tester) async {
      final l10n = await trL10n();
      await open(tester);
      await tester.enterText(key('edit-display-name'), ' Ada ');
      await tester.scrollAndTap('edit-save');
      final update = fakes.profiles.updates.single;
      expect(update.displayName, 'Ada');
      expect(
        (update.bio, update.timezone, update.photoUrl),
        (null, null, null),
      );
      expect(key('edit-profile'), findsNothing);
      expect(find.text(l10n.profileSaved), findsOne);
      expect(fakes.analytics.events, ['profile_updated']);
    });

    testWidgets('does not undo a change made on another device', (
      tester,
    ) async {
      await open(tester);
      users.emit(appUser(displayName: 'Veli', bio: 'Merhaba'));
      await tester.pumpAndSettle();
      await tester.enterText(key('edit-bio'), 'Yeni');
      await tester.scrollAndTap('edit-save');
      final update = fakes.profiles.updates.single;
      expect(update.bio, (value: 'Yeni'));
      expect(update.displayName, isNull);
    });

    testWidgets('shows that it is saving', (tester) async {
      await open(tester);
      fakes.profiles.pending = Completer();
      await tester.enterText(key('edit-display-name'), 'Ada');
      await tester.scrollUntilVisible(
        key('edit-save'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(key('edit-save'));
      await tester.pump();
      expect(
        find.descendant(
          of: key('edit-save'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOne,
      );
      fakes.profiles.pending!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('validates the name and the bio', (tester) async {
      final l10n = await trL10n();
      await open(tester);
      await tester.enterText(key('edit-display-name'), ' ');
      // 81 emoji pass the field's own limit but not the rules' (162 units).
      await tester.enterText(key('edit-bio'), '😀' * 81);
      await tester.scrollAndTap('edit-save');
      expect(find.text(l10n.validationRequired), findsOne);
      expect(find.text(l10n.validationBioLength), findsOne);
      expect(fakes.profiles.updates, isEmpty);
    });

    testWidgets('a failure keeps the form', (tester) async {
      final l10n = await trL10n();
      fakes.profiles.updateResults.add(const Err(Failure.network()));
      await open(tester);
      await tester.enterText(key('edit-display-name'), 'Ada');
      await tester.scrollAndTap('edit-save');
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(find.text('Ada'), findsOne);
      expect(fakes.analytics.events, isEmpty);
    });
  });

  group('Avatar (BR-02)', () {
    Future<void> choose(WidgetTester tester, String what) async {
      await tester.tap(key('photo-change'));
      await tester.pumpAndSettle();
      await tester.tap(key('photo-$what'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    UserAvatar avatar(WidgetTester tester) =>
        tester.widget(find.byType(UserAvatar));

    testWidgets('progress, then saved to the profile', (tester) async {
      final l10n = await trL10n();
      fakes.profiles.autoUpload = false;
      await pump(tester, const EditProfileScreen());
      await choose(tester, 'camera');
      expect(fakes.picker.sources, [AvatarSource.camera]);
      final upload = fakes.profiles.uploads.single;
      upload.progressController.add(0.4);
      await tester.pump();
      await tester.pump();
      expect(find.text(l10n.photoUploading(40)), findsOne);
      expect(avatar(tester).photo, isNotNull);

      upload.finish(const Success('https://new'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.updates.single.photoUrl, (value: 'https://new'));
      expect(find.text(l10n.photoChange), findsOne);
      expect(fakes.analytics.events, ['avatar_updated']);
    });

    testWidgets('cancelling keeps the old photo and shows no error', (
      tester,
    ) async {
      fakes.profiles.autoUpload = false;
      await pump(tester, const EditProfileScreen());
      await choose(tester, 'gallery');
      await tester.tap(key('photo-cancel'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.uploads.single.cancelled, isTrue);
      expect(fakes.profiles.updates, isEmpty);
      expect(avatar(tester).photo, isNull);
      expect(key('photo-error'), findsNothing);
    });

    testWidgets('retry repeats only the step that failed', (tester) async {
      fakes.profiles.updateResults.add(const Err(Failure.network()));
      await pump(tester, const EditProfileScreen());
      await choose(tester, 'gallery');
      await tester.pumpAndSettle();
      expect(key('photo-error'), findsOne);
      await tester.tap(key('photo-retry'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.uploads, hasLength(1));
      expect(fakes.profiles.updates, hasLength(2));
      expect(key('photo-error'), findsNothing);
    });

    testWidgets('backing out keeps an unsaved photo and its retry', (
      tester,
    ) async {
      fakes.profiles.updateResults.add(const Err(Failure.network()));
      await pump(tester, const EditProfileScreen());
      await choose(tester, 'gallery');
      await tester.pumpAndSettle();
      fakes.picker.result = const Success(null);
      await choose(tester, 'gallery');
      await tester.pumpAndSettle();
      expect(key('photo-error'), findsOne);
      await tester.tap(key('photo-retry'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.uploads, hasLength(1));
      expect(fakes.profiles.updates.last.photoUrl, (value: 'https://photo/1'));
    });

    testWidgets('a denied permission and an unreadable file are explained', (
      tester,
    ) async {
      final l10n = await trL10n();
      await pump(tester, const EditProfileScreen());
      fakes.picker.result = const Err(Failure.photoAccess());
      await choose(tester, 'camera');
      expect(find.text(l10n.errorPhotoAccess), findsOne);
      expect(key('photo-retry'), findsNothing);
      fakes.picker.result = const Err(Failure.validation());
      await choose(tester, 'gallery');
      expect(find.text(l10n.photoInvalid), findsOne);
    });

    testWidgets('removing asks first', (tester) async {
      users.current = appUser(photoUrl: 'https://old');
      await pump(tester, const EditProfileScreen());
      await choose(tester, 'remove');
      expect(fakes.profiles.removed, 0);
      await tester.tap(key('confirm-action'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.removed, 1);
    });

    testWidgets('leaving the screen does not lose the photo', (tester) async {
      fakes.profiles.autoUpload = false;
      await pump(
        tester,
        Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const Text('home')),
        ),
      );
      final navigator =
          tester.state<NavigatorState>(find.byType(Navigator).last)..push(
            MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()),
          );
      await tester.pumpAndSettle();
      await choose(tester, 'gallery');
      navigator.pop();
      await tester.pumpAndSettle();
      fakes.profiles.uploads.single.finish(const Success('https://new'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.updates.single.photoUrl, (value: 'https://new'));
    });

    testWidgets('a photo Android saved from a killed app is used once', (
      tester,
    ) async {
      fakes.picker.lost = onePixelPng;
      await pump(tester, const EditProfileScreen());
      await tester.pumpAndSettle();
      expect(fakes.profiles.uploads, hasLength(1));
    });

    testWidgets('a recovered photo never reaches another account', (
      tester,
    ) async {
      users.others['u9'] = () =>
          Stream.value(appUser(uid: 'u9', username: 'zeki'));
      fakes.picker.lost = onePixelPng;
      final open = ValueNotifier(false);
      addTearDown(open.dispose);
      await pump(
        tester,
        Consumer(
          builder: (_, ref, _) {
            // The app itself listens from start-up on.
            ref.listen(lostAvatarProvider, (_, _) {});
            return ValueListenableBuilder(
              valueListenable: open,
              builder: (_, open, _) =>
                  open ? const EditProfileScreen() : const SizedBox(),
            );
          },
        ),
      );
      auth.emit(null);
      await tester.pumpAndSettle();
      auth.emit(
        const AuthUser(uid: 'u9', email: 'z@b.co', emailVerified: true),
      );
      await tester.pumpAndSettle();
      open.value = true;
      await tester.pumpAndSettle();
      expect(key('photo-change'), findsOne);
      expect(fakes.profiles.uploads, isEmpty);
    });

    testWidgets('the photo menu fits in landscape with large text', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(640, 320)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      users.current = appUser(photoUrl: 'https://old');
      await pump(tester, const EditProfileScreen());
      await tester.scrollAndTap('photo-change');
      await tester.ensureVisible(key('photo-remove'));
      await tester.pumpAndSettle();
      expect(key('photo-remove').hitTestable(), findsOne);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a photo that cannot be loaded falls back to the initial', (
      tester,
    ) async {
      final l10n = await trL10n();
      await tester.pumpLocalized(
        const UserAvatar(name: 'ayşe', photoUrl: 'https://gone'),
      );
      await tester.pumpAndSettle();
      expect(find.text('A'), findsOne);
      expect(find.bySemanticsLabel(l10n.avatarOf('ayşe')), findsOne);
    });
  });

  group('Avatar during profile setup (BR-03)', () {
    setUp(() => users.current = appUser(username: null));

    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(key('setup-username'), 'ayse');
      await tester.enterText(key('setup-display-name'), 'Ayşe');
    }

    Future<void> pick(WidgetTester tester) async {
      await tester.tap(key('photo-change'));
      await tester.pumpAndSettle();
      await tester.tap(key('photo-gallery'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('is optional', (tester) async {
      await pump(tester, const SetupProfileScreen());
      await fill(tester);
      await tester.scrollAndTap('setup-submit');
      expect(users.calls, hasLength(1));
      expect(fakes.profiles.updates, isEmpty);
    });

    testWidgets('uploads at once, saves the URL after completeProfile, even '
        'if the screen is gone by then', (tester) async {
      await pump(tester, const SetupProfileScreen());
      await pick(tester);
      await fill(tester);
      expect(fakes.profiles.uploads, hasLength(1));
      expect(fakes.profiles.updates, isEmpty);

      users.pending = Completer();
      await tester.scrollUntilVisible(
        key('setup-submit'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(key('setup-submit'));
      await tester.pump();
      await tester.tap(key('setup-submit'));
      await tester.pump();
      expect(fakes.profiles.updates, isEmpty);
      final element = tester.element(find.byType(SetupProfileScreen));
      expect(element.mounted, isTrue);
      await tester.pumpWidget(const SizedBox());
      users.pending!.complete();
      await tester.pump();
      await tester.pump();
      expect(fakes.profiles.updates.single.photoUrl, (
        value: 'https://photo/1',
      ));
      expect(fakes.analytics.events, ['avatar_updated', 'profile_completed']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a taken username does not upload the photo again', (
      tester,
    ) async {
      users.completeResult = const Err(
        Failure.auth(AuthErrorCode.usernameTaken),
      );
      await pump(tester, const SetupProfileScreen());
      await pick(tester);
      await fill(tester);
      await tester.scrollAndTap('setup-submit');
      expect(fakes.profiles.updates, isEmpty);
      // The snackbar covers the button for a while.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      users.completeResult = const Success(null);
      await tester.scrollAndTap('setup-submit');
      expect(fakes.profiles.uploads, hasLength(1));
      expect(fakes.profiles.updates, hasLength(1));
    });

    testWidgets('backing out, a failure or a cancel keeps the first photo', (
      tester,
    ) async {
      await pump(tester, const SetupProfileScreen());
      await pick(tester);
      UserAvatar avatar() => tester.widget(find.byType(UserAvatar));
      expect(avatar().photo, isNotNull);

      for (final result in <Result<Uint8List?>>[
        const Success(null),
        const Err(Failure.photoAccess()),
      ]) {
        fakes.picker.result = result;
        await pick(tester);
        expect(avatar().photo, isNotNull);
      }

      fakes.picker.result = Success(onePixelPng);
      fakes.profiles.autoUpload = false;
      await pick(tester);
      await tester.tap(key('photo-cancel'));
      await tester.pumpAndSettle();
      expect(avatar().photo, isNotNull);

      await fill(tester);
      await tester.scrollAndTap('setup-submit');
      expect(fakes.profiles.updates.single.photoUrl, (
        value: 'https://photo/1',
      ));
    });

    testWidgets('a photo that replaced the first one but failed afterwards '
        'never saves the dead URL', (tester) async {
      await pump(tester, const SetupProfileScreen());
      await pick(tester);
      fakes.profiles.autoUpload = false;
      await pick(tester);
      fakes.profiles.uploads.last
        ..isStored = true
        ..finish(const Err(Failure.network()));
      await tester.pumpAndSettle();
      expect(key('photo-retry'), findsOne);
      // Backing out of the picker does not hide the problem.
      fakes.picker.result = const Success(null);
      await pick(tester);
      expect(key('photo-retry'), findsOne);

      fakes.profiles.autoUpload = true;
      await tester.tap(key('photo-retry'));
      await tester.pumpAndSettle();
      expect(key('photo-retry'), findsNothing);
      await fill(tester);
      await tester.scrollAndTap('setup-submit');
      expect(fakes.profiles.updates.single.photoUrl, (
        value: 'https://photo/3',
      ));
      expect(fakes.analytics.events, ['avatar_updated', 'profile_completed']);
    });

    testWidgets('no new photo until the removed file is gone', (tester) async {
      await pump(tester, const SetupProfileScreen());
      await pick(tester);
      fakes.profiles.discarding = Completer();
      await tester.tap(key('photo-change'));
      await tester.pumpAndSettle();
      await tester.tap(key('photo-remove'));
      await tester.pumpAndSettle();
      await tester.tap(key('confirm-action'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final element = tester.element(find.byType(SetupProfileScreen));
      final provider = avatarControllerProvider(attach: false);
      final container = ProviderScope.containerOf(element);
      expect(container.read(provider).isBusy, isTrue);
      await container.read(provider.notifier).pick(AvatarSource.gallery);
      expect(fakes.profiles.uploads, hasLength(1));
      fakes.profiles.discarding!.complete();
      await tester.pumpAndSettle();
      expect(container.read(provider).isBusy, isFalse);
    });

    testWidgets('a removed photo is deleted and not saved', (tester) async {
      await pump(tester, const SetupProfileScreen());
      await pick(tester);
      await tester.tap(key('photo-change'));
      await tester.pumpAndSettle();
      await tester.tap(key('photo-remove'));
      await tester.pumpAndSettle();
      await tester.tap(key('confirm-action'));
      await tester.pumpAndSettle();
      expect(fakes.profiles.discarded, 1);
      await fill(tester);
      await tester.scrollAndTap('setup-submit');
      expect(fakes.profiles.updates, isEmpty);
    });

    testWidgets('the setup counts even if the photo cannot be saved', (
      tester,
    ) async {
      final l10n = await trL10n();
      fakes.profiles.updateResults.add(const Err(Failure.network()));
      await pump(tester, const SetupProfileScreen());
      await pick(tester);
      await fill(tester);
      await tester.scrollAndTap('setup-submit');
      expect(find.text(l10n.setupPhotoFailed), findsOne);
      expect(fakes.analytics.events, ['profile_completed']);
    });
  });
}
