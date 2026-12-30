import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';
import '../../checkins/presentation/check_in_app.dart';
import '../notification_samples.dart';

void main() {
  late Fakes fakes;
  setUp(() {
    fakes = runningFakes();
    fakes.checkIns.put([checkIn()]);
  });

  void show(List<AppNotification> all) {
    fakes.notifications.all.emit(all);
    fakes.notifications.unread.emit(all.where((n) => !n.isRead).length);
  }

  IconButton readAll(WidgetTester tester) =>
      tester.widget(tester.byKey('notifications-read-all'));

  group('bell', () {
    testWidgets('on every tab, in the last place', (tester) async {
      await tester.openApp('/home', fakes);
      for (final tab in ['home', 'challenges', 'friends', 'profile']) {
        await tester.tapKey('nav-$tab');
        final bell = tester.byKey('notification-bell').hitTestable();
        expect(bell, findsOne, reason: tab);
        final size = tester.getSize(bell);
        expect(size.shortestSide, greaterThanOrEqualTo(44), reason: tab);
        final width =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        expect(tester.getTopRight(bell).dx, greaterThan(width - 24));
      }
      await tester.tapKey('nav-home');
      await tester.tap(tester.byKey('notification-bell').hitTestable());
      await tester.settle();
      expect(tester.byKey('notifications'), findsOne);
    });

    testWidgets('shows how many are unread (BR-19)', (tester) async {
      final l10n = await tester.openApp('/home', fakes);
      final bell = tester.byKey('notification-bell');
      Finder number(String text) =>
          find.descendant(of: bell, matching: find.text(text));
      String? tooltip() => tester.widget<IconButton>(bell).tooltip;
      expect(number('0'), findsNothing);
      expect(tooltip(), l10n.notificationsTitle);
      for (final (count, text) in [(1, '1'), (99, '99'), (100, '99+')]) {
        fakes.notifications.unread.emit(count);
        await tester.settle();
        expect(number(text), findsOne);
        expect(tooltip(), 'Bildirimler, $text okunmamış');
      }
      fakes.notifications.unread.emit(0);
      await tester.settle();
      expect(tooltip(), l10n.notificationsTitle);
    });

    testWidgets('has no number while that is unknown', (tester) async {
      fakes.notifications.unread.clear();
      final l10n = await tester.openApp('/home', fakes);
      final bell = tester.byKey('notification-bell');
      String? tooltip() => tester.widget<IconButton>(bell).tooltip;
      expect(tooltip(), l10n.notificationsTitle);
      fakes.notifications.unread.emit(2);
      await tester.settle();
      fakes.notifications.unread.fail(const Failure.permission());
      await tester.settle();
      expect(bell, findsOne);
      // Not the last one that was known (§9).
      expect(tooltip(), l10n.notificationsTitle);
      expect(find.text(l10n.errorPermission), findsNothing);
    });
  });

  group('list', () {
    testWidgets('loading, error, retry, empty', (tester) async {
      fakes.notifications.all.clear();
      final l10n = await tester.openApp('/notifications', fakes);
      expect(find.byType(Skeleton), findsWidgets);
      expect(readAll(tester).onPressed, isNull);

      fakes.notifications.all.fail(const Failure.network());
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsOne);

      show(const []);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text('Her şey sessiz'), findsOne);
      expect(readAll(tester).onPressed, isNull);
    });

    testWidgets('unread ones differ by more than colour, and are read out', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      show([
        notification(commentEvent),
        notification(commentEvent, id: 'n2', isRead: true),
      ]);
      await tester.openApp('/notifications', fakes);
      final texts = tester
          .widgetList<Text>(find.text('Bora kanıtına yorum yaptı'))
          .toList();
      expect(texts.first.style?.fontWeight, FontWeight.bold);
      expect(texts.last.style?.fontWeight, isNot(FontWeight.bold));
      expect(tester.byKey('unread-n1'), findsOne);
      expect(tester.byKey('unread-n2'), findsNothing);
      expect(find.text('Koşu · 5 dakika önce'), findsExactly(2));
      expect(
        find.bySemanticsLabel(
          'Okunmadı. Bora kanıtına yorum yaptı, Koşu, 5 dakika önce',
        ),
        findsOne,
      );
      expect(
        find.bySemanticsLabel('Bora kanıtına yorum yaptı, Koşu, 5 dakika önce'),
        findsOne,
      );
      semantics.dispose();
    });

    testWidgets('is live, and opening it reads nothing', (tester) async {
      show([notification(commentEvent)]);
      await tester.openApp('/notifications', fakes);
      show([notification(commentEvent, id: 'n2'), notification(commentEvent)]);
      await tester.settle();
      expect(
        tester.getTopLeft(tester.byKey('notification-n2')).dy,
        lessThan(tester.getTopLeft(tester.byKey('notification-n1')).dy),
      );
      expect(fakes.notifications.calls, isEmpty);
    });

    testWidgets('older ones on demand', (tester) async {
      tester.useTallScreen();
      tester.view.physicalSize = const Size(1200, 12000);
      show([
        for (var i = 0; i < 31; i++)
          notification(commentEvent, id: '$i', isRead: true),
      ]);
      await tester.openApp('/notifications', fakes);
      expect(tester.byKey('notification-29'), findsOne);
      expect(tester.byKey('notification-30'), findsNothing);
      await tester.tapKey('notifications-older');
      expect(tester.byKey('notification-0'), findsOne);
      expect(tester.byKey('notification-30'), findsOne);
      expect(tester.byKey('notifications-older'), findsNothing);
      expect(fakes.notifications.limits, [30, 60]);
    });

    testWidgets('a longer list that fails leaves the rest there', (
      tester,
    ) async {
      tester.useTallScreen();
      tester.view.physicalSize = const Size(1200, 12000);
      final all = [
        for (var i = 0; i < 31; i++) notification(commentEvent, id: '$i'),
      ];
      show(all);
      final l10n = await tester.openApp('/notifications', fakes);
      fakes.notifications.all.clear();
      await tester.tapKey('notifications-older');
      expect(tester.byKey('notification-0'), findsOne);
      expect(find.byType(Skeleton), findsWidgets);
      fakes.notifications.all.fail(const Failure.network());
      await tester.settle();
      expect(tester.byKey('notification-0'), findsOne);
      expect(find.text(l10n.errorNetwork), findsOne);
      show(all);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text(l10n.errorNetwork), findsNothing);
      expect(tester.byKey('notification-30'), findsOne);
    });

    testWidgets('people who are not available have no name', (tester) async {
      show([
        for (final uid in ['gone', 'banned'])
          notification(NotificationEvent.friendAccepted(actorId: uid), id: uid),
      ]);
      final users = usersWithFriends()
        ..others['gone'] = (() => Stream.value(null))
        ..others['banned'] = (() => Stream.value(
          appUser(
            uid: 'banned',
            displayName: 'Kötü',
            status: UserStatus.banned,
          ),
        ));
      tester.platformDispatcher.localesTestValue = const [Locale('tr')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpVowApp(
        tester,
        auth: FakeAuthRepository(initial: verifiedUser),
        users: users,
        fakes: fakes,
      );
      goTo(tester, '/notifications');
      await tester.settle();
      expect(
        find.text('Kullanılamayan kullanıcı arkadaşlık isteğini kabul etti'),
        findsExactly(2),
      );
      expect(find.textContaining('Kötü'), findsNothing);
      for (final avatar in tester.widgetList<UserAvatar>(
        find.descendant(
          of: tester.byKey('notifications'),
          matching: find.byType(UserAvatar),
        ),
      )) {
        expect(avatar.name, isEmpty);
      }
    });

    testWidgets('every kind fits at double text size (docs/05 §7)', (
      tester,
    ) async {
      tester.useLargeText();
      tester.view.physicalSize = const Size(360, 12000);
      show([
        for (final (i, c) in notificationCases.indexed)
          notification(c.event, id: '$i'),
      ]);
      await tester.openApp('/notifications', fakes);
      for (final c in notificationCases) {
        expect(find.text(c.tr), findsAny, reason: c.tr);
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('opening one', () {
    testWidgets('goes there at once and marks it read', (tester) async {
      fakes.notifications.pending = Completer();
      show([notification(commentEvent)]);
      await tester.openApp('/notifications', fakes);
      await tester.tapKey('notification-n1');
      expect(tester.byKey('notifications').hitTestable(), findsNothing);
      expect(tester.byKey('check-in').hitTestable(), findsOne);
      expect(fakes.notifications.calls, ['read n1']);
      // Does not wait for the write either.
      expect(fakes.analytics.events, contains('notification_opened'));
      expect(
        fakes.analytics.parameters[fakes.analytics.events.indexOf(
          'notification_opened',
        )],
        {'type': 'comment'},
      );
      // Back leads to the list.
      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(tester.byKey('notifications').hitTestable(), findsOne);
      fakes.notifications.pending!.complete();
      await tester.settle();
    });

    testWidgets('also when it cannot be marked (BR-20)', (tester) async {
      fakes.notifications.failures.add(const Failure.network());
      show([notification(commentEvent)]);
      final l10n = await tester.openApp('/notifications', fakes);
      await tester.tapKey('notification-n1');
      expect(tester.byKey('check-in').hitTestable(), findsOne);
      expect(find.text(l10n.errorNetwork), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('that is read writes nothing', (tester) async {
      show([notification(commentEvent, isRead: true)]);
      await tester.openApp('/notifications', fakes);
      await tester.tapKey('notification-n1');
      expect(tester.byKey('check-in').hitTestable(), findsOne);
      expect(fakes.notifications.calls, isEmpty);
    });

    testWidgets('every kind reaches a screen', (tester) async {
      tester.useTallScreen();
      for (final c in notificationCases) {
        show([notification(c.event)]);
        await tester.openApp('/home', fakes);
        await tester.tapKey('notification-bell');
        await tester.tapKey('notification-n1');
        final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
        expect(
          router.routerDelegate.currentConfiguration.last.matchedLocation,
          // Without a screen of its own it is only marked as read (BR-22).
          c.location ?? '/notifications',
          reason: c.tr,
        );
        // Profile is a tab: the bar is there, and it is not on top of itself.
        expect(
          find.byType(NavigationBar).hitTestable(),
          c.location == '/profile' ? findsOne : findsNothing,
          reason: c.tr,
        );
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('marking all read', () {
    testWidgets('once at a time', (tester) async {
      fakes.notifications.pending = Completer();
      show([notification(commentEvent)]);
      await tester.openApp('/notifications', fakes);
      await tester.tapKey('notifications-read-all');
      expect(readAll(tester).onPressed, isNull);
      expect(fakes.notifications.calls, ['read all u1']);
      expect(
        fakes.notifications.readUpTo,
        notification(commentEvent).createdAt,
      );
      fakes.notifications.pending!.complete();
      show([notification(commentEvent, isRead: true)]);
      await tester.settle();
      expect(readAll(tester).onPressed, isNull);
      expect(fakes.analytics.events, contains('notifications_all_read'));
      expect(fakes.analytics.parameters.last, isEmpty);
    });

    testWidgets('says when it failed, and can be tried again', (tester) async {
      fakes.notifications.failures.add(const Failure.network());
      show([notification(commentEvent)]);
      final l10n = await tester.openApp('/notifications', fakes);
      await tester.tapKey('notifications-read-all');
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(fakes.analytics.events, isNot(contains('notifications_all_read')));
      expect(readAll(tester).onPressed, isNotNull);
    });

    testWidgets('is offered for unread ones that are not on the list', (
      tester,
    ) async {
      show([notification(commentEvent, isRead: true)]);
      await tester.openApp('/notifications', fakes);
      expect(readAll(tester).onPressed, isNull);
      fakes.notifications.unread.emit(2);
      await tester.settle();
      expect(readAll(tester).onPressed, isNotNull);
    });
  });

  testWidgets('signing out closes the streams', (tester) async {
    final auth = FakeAuthRepository(initial: verifiedUser);
    show([notification(commentEvent)]);
    await tester.openApp('/notifications', fakes, auth: auth);
    expect(fakes.notifications.all.hasListener, isTrue);
    expect(fakes.notifications.unread.hasListener, isTrue);
    auth.emit(null);
    await tester.settle();
    expect(fakes.notifications.all.hasListener, isFalse);
    expect(fakes.notifications.unread.hasListener, isFalse);
  });
}
