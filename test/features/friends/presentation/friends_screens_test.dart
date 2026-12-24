import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_stats.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';
import 'package:vow/features/friends/presentation/screens/blocked_users_screen.dart';
import 'package:vow/features/friends/presentation/screens/friends_screen.dart';
import 'package:vow/features/friends/presentation/screens/user_profile_screen.dart';
import 'package:vow/features/friends/presentation/screens/user_search_screen.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

AppUser _user(String uid, String name, {UserStatus? status}) => appUser(
  uid: uid,
  username: name.toLowerCase(),
  displayName: name,
  status: status ?? UserStatus.active,
  bio: 'Bio of $name',
  stats: const UserStats(totalScore: 42),
);

void main() {
  late FakeUserRepository users;
  late Fakes fakes;

  setUp(() {
    fakes = Fakes();
    users = signedIn().$2;
    for (final u in [_user('u2', 'Bora'), _user('u3', 'Can')]) {
      users.others[u.uid] = () => Stream.value(u);
    }
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.pumpScreen(
      screen,
      auth: signedIn().$1,
      users: users,
      fakes: fakes,
    );
    // Lets the session and the streams arrive.
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  Finder key(String k) => find.byKey(Key(k));

  group('Friends (S18)', () {
    testWidgets('loading, then data', (tester) async {
      fakes.friendships.records = null;
      await pump(tester, const FriendsScreen());
      expect(find.byType(Skeleton), findsNothing);
      await tester.pump(const Duration(milliseconds: 301));
      expect(find.byType(Skeleton), findsWidgets);

      fakes.friendships.emit([
        friendshipWith('u2', updatedAt: DateTime(2026)),
        friendshipWith('u3', updatedAt: DateTime(2027)),
      ]);
      await tester.pumpAndSettle();
      // Most recent first.
      expect(
        tester.getTopLeft(find.text('Can')).dy,
        lessThan(tester.getTopLeft(find.text('Bora')).dy),
      );
    });

    testWidgets('error with retry', (tester) async {
      final l10n = await trL10n();
      fakes.friendships.streamFailure = const Failure.network();
      await pump(tester, const FriendsScreen());
      expect(find.byType(AppErrorView), findsOne);
      expect(find.text(l10n.errorNetwork), findsOne);

      fakes.friendships
        ..streamFailure = null
        ..records = [friendshipWith('u2')];
      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);
    });

    testWidgets('both tabs have their own empty state', (tester) async {
      final l10n = await trL10n();
      await pump(tester, const FriendsScreen());
      expect(find.text(l10n.friendsEmptyTitle), findsOne);
      expect(find.text(l10n.friendsFind), findsOne);
      await tester.tap(key('friends-requests-tab'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.requestsEmptyTitle), findsOne);
    });

    testWidgets('requests: received and sent, with their actions', (
      tester,
    ) async {
      final l10n = await trL10n();
      fakes.friendships.records = [
        friendshipFor(FriendRelation.incoming, 'u2')!,
        friendshipFor(FriendRelation.outgoing, 'u3')!,
        friendshipFor(FriendRelation.declinedByMe, 'u4')!,
        friendshipFor(FriendRelation.blockedByMe, 'u5')!,
      ];
      await pump(tester, const FriendsScreen());
      expect(find.byType(AppEmptyView), findsOne);
      expect(find.text(l10n.friendsRequestsTabCount(1)), findsOne);
      await tester.tap(key('friends-requests-tab'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.requestsIncoming), findsOne);
      expect(find.text(l10n.requestsOutgoing), findsOne);

      await tester.tap(key('friend-accept-u2'));
      await tester.pumpAndSettle();
      expect(fakes.friendships.calls.last, 'accept:u1:u2');
      expect(find.text(l10n.friendSnackAccepted), findsOne);
      await tester.tap(key('friend-withdraw-u3'));
      await tester.pumpAndSettle();
      expect(fakes.friendships.calls.last, 'withdraw:u1:u3');
      expect(fakes.analytics.events, ['friend_request_answered']);
    });

    testWidgets('the outcome is shown even when the row is gone', (
      tester,
    ) async {
      final l10n = await trL10n();
      fakes.friendships
        ..records = [friendshipFor(FriendRelation.incoming, 'u2')!]
        ..pending = Completer();
      await pump(tester, const FriendsScreen());
      await tester.tap(key('friends-requests-tab'));
      await tester.pumpAndSettle();
      await tester.tap(key('friend-decline-u2'));
      await tester.pump();
      // No second action while the first one runs.
      await tester.tap(key('friend-accept-u2'), warnIfMissed: false);
      expect(fakes.friendships.calls, ['watch:u1', 'decline:u1:u2']);

      fakes.friendships.emit([]);
      await tester.pump();
      await tester.pump();
      expect(key('friend-decline-u2'), findsNothing);
      fakes.friendships.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text(l10n.friendSnackDeclined), findsOne);
    });

    testWidgets('removing a friend asks first', (tester) async {
      final l10n = await trL10n();
      fakes.friendships.records = [friendshipWith('u2')];
      await pump(tester, const FriendsScreen());

      Future<void> openDialog() async {
        await tester.tap(key('friend-menu-u2'));
        await tester.pumpAndSettle();
        await tester.tap(key('menu-remove'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.friendRemoveBody('Bora')), findsOne);
      }

      await openDialog();
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(fakes.friendships.calls, ['watch:u1']);
      await openDialog();
      await tester.tap(key('confirm-action'));
      await tester.pumpAndSettle();
      expect(fakes.friendships.calls.last, 'remove:u1:u2');
    });

    for (final (label, stream) in [
      ('deleted', () => Stream<AppUser?>.value(null)),
      (
        'banned',
        () => Stream<AppUser?>.value(
          _user('u2', 'Bora', status: UserStatus.banned),
        ),
      ),
    ]) {
      testWidgets('BR-10: a $label friend can still be removed', (
        tester,
      ) async {
        final l10n = await trL10n();
        users.others['u2'] = stream;
        fakes.friendships.records = [friendshipWith('u2')];
        await pump(tester, const FriendsScreen());
        expect(find.text(l10n.userUnavailable), findsOne);
        expect(find.text('Bora'), findsNothing);
        await tester.tap(key('friend-menu-u2'));
        await tester.pumpAndSettle();
        expect(key('menu-remove'), findsOne);
      });
    }

    testWidgets('a confirmed block happens even if the row went away', (
      tester,
    ) async {
      final l10n = await trL10n();
      fakes.friendships.records = [
        friendshipFor(FriendRelation.incoming, 'u2')!,
      ];
      await pump(tester, const FriendsScreen());
      await tester.tap(key('friends-requests-tab'));
      await tester.pumpAndSettle();
      await tester.tap(key('friend-menu-u2'));
      await tester.pumpAndSettle();
      // The request is withdrawn while the menu is open ...
      fakes.friendships.emit([]);
      await tester.pumpAndSettle();
      expect(key('friend-menu-u2'), findsNothing);
      await tester.tap(key('menu-block'));
      await tester.pumpAndSettle();
      // ... and the list changes again while the dialog is.
      fakes.friendships.emit([friendshipWith('u3')]);
      await tester.pumpAndSettle();
      await tester.tap(key('confirm-action'));
      await tester.pumpAndSettle();
      expect(fakes.friendships.calls.last, 'block:u1:u2');
      expect(find.text(l10n.friendSnackBlocked), findsOne);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a friend that cannot be loaded is not called deleted', (
      tester,
    ) async {
      final l10n = await trL10n();
      users.others['u2'] = () => Stream.error(const Failure.network());
      fakes.friendships.records = [friendshipWith('u2')];
      await pump(tester, const FriendsScreen());
      expect(find.text(l10n.userUnavailable), findsNothing);
      expect(find.text(l10n.userLoadFailed), findsOne);
      users.others['u2'] = () => Stream.value(_user('u2', 'Bora'));
      await tester.tap(find.byTooltip(l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);
    });

    testWidgets('the block question can be read in full at 200%', (
      tester,
    ) async {
      final l10n = await trL10n();
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      fakes.friendships.records = [friendshipWith('u2')];
      await pump(tester, const FriendsScreen());
      await tester.tap(key('friend-menu-u2'));
      await tester.pumpAndSettle();
      await tester.tap(key('menu-block'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final body = find.text(l10n.userBlockBody('Bora'));
      expect(
        find.ancestor(of: body, matching: find.byType(SingleChildScrollView)),
        findsOne,
      );
    });

    testWidgets('fits with text at 200% on a narrow phone', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      fakes.friendships.records = [
        friendshipFor(FriendRelation.incoming, 'u2')!,
        friendshipFor(FriendRelation.outgoing, 'u3')!,
      ];
      await pump(tester, const FriendsScreen());
      await tester.tap(key('friends-requests-tab'));
      await tester.pumpAndSettle();
      expect(key('friend-accept-u2'), findsOne);
      expect(tester.takeException(), isNull);
    });
  });

  group('Blocked users', () {
    testWidgets('empty', (tester) async {
      final l10n = await trL10n();
      await pump(tester, const BlockedUsersScreen());
      expect(find.text(l10n.blockedUsersEmptyTitle), findsOne);
    });

    testWidgets('loading, then error with retry', (tester) async {
      final l10n = await trL10n();
      fakes.friendships.records = null;
      await pump(tester, const BlockedUsersScreen());
      await tester.pump(const Duration(milliseconds: 301));
      expect(find.byType(Skeleton), findsWidgets);
      await tester.pumpWidget(const SizedBox());

      fakes.friendships.streamFailure = const Failure.network();
      await pump(tester, const BlockedUsersScreen());
      expect(find.byType(AppErrorView), findsOne);
      fakes.friendships
        ..streamFailure = null
        ..records = [friendshipFor(FriendRelation.blockedByMe, 'u2')!];
      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);
    });

    testWidgets('lists only those I blocked, and unblocks', (tester) async {
      fakes.friendships.records = [
        friendshipFor(FriendRelation.blockedByMe, 'u2')!,
        friendshipFor(FriendRelation.blockedByThem, 'u3')!,
      ];
      await pump(tester, const BlockedUsersScreen());
      expect(find.text('Bora'), findsOne);
      expect(find.text('Can'), findsNothing);
      await tester.tap(key('friend-unblock-u2'));
      await tester.pumpAndSettle();
      expect(fakes.friendships.calls.last, 'unblock:u1:u2');
    });
  });

  group('User profile (S19)', () {
    // The table in modules/profile-friends §6: buttons, then menu entries.
    const table = <FriendRelation, (Set<String>, Set<String>)>{
      FriendRelation.none: ({'friend-add-u2'}, {'menu-block'}),
      FriendRelation.outgoing: ({'friend-withdraw-u2'}, {'menu-block'}),
      FriendRelation.incoming: (
        {'friend-accept-u2', 'friend-decline-u2'},
        {'menu-block'},
      ),
      FriendRelation.friends: ({}, {'menu-remove', 'menu-block'}),
      FriendRelation.declinedByMe: ({'friend-add-u2'}, {'menu-block'}),
      FriendRelation.declinedByThem: ({'friend-unavailable-u2'}, {}),
      FriendRelation.blockedByMe: ({'friend-unblock-u2'}, {}),
    };
    const buttons = [
      'friend-add-u2',
      'friend-withdraw-u2',
      'friend-accept-u2',
      'friend-decline-u2',
      'friend-unblock-u2',
      'friend-unavailable-u2',
    ];
    for (final MapEntry(key: relation, value: (shown, menu)) in table.entries) {
      testWidgets('$relation', (tester) async {
        final l10n = await trL10n();
        fakes.friendships.records = [?friendshipFor(relation, 'u2')];
        await pump(tester, const UserProfileScreen(uid: 'u2'));
        expect(find.text('Bora'), findsOne);
        expect(find.text('@bora'), findsOne);
        expect(find.text('42'), findsOne);
        for (final b in buttons) {
          expect(key(b), shown.contains(b) ? findsOne : findsNothing);
        }
        expect(
          find.text(l10n.friendAlready),
          relation == FriendRelation.friends ? findsOne : findsNothing,
        );
        if (shown.contains('friend-unavailable-u2')) {
          final button = tester.widget<FilledButton>(key(shown.single));
          expect(button.onPressed, isNull);
        }
        await tester.tap(key('friend-menu-u2'));
        await tester.pumpAndSettle();
        for (final m in ['menu-remove', 'menu-block']) {
          expect(key(m), menu.contains(m) ? findsOne : findsNothing);
        }
        expect(key('menu-report'), findsOne);
      });
    }

    testWidgets('blockedByThem looks like an unknown user (D3)', (
      tester,
    ) async {
      final l10n = await trL10n();
      // The profile is there before the relation is known.
      fakes.friendships.records = null;
      await pump(tester, const UserProfileScreen(uid: 'u2'));
      expect(find.text('Bora'), findsNothing);
      await tester.pump(const Duration(milliseconds: 301));
      expect(find.byType(Skeleton), findsWidgets);
      fakes.friendships.emit([
        friendshipFor(FriendRelation.blockedByThem, 'u2')!,
      ]);
      await tester.pumpAndSettle();
      expect(find.text(l10n.userNotFound), findsOne);
      expect(find.text('Bora'), findsNothing);
      expect(key('friend-menu-u2'), findsNothing);
    });

    testWidgets('unknown and closed accounts', (tester) async {
      final l10n = await trL10n();
      for (final user in [
        null,
        _user('u2', 'Bora', status: UserStatus.banned),
        _user('u2', 'Bora', status: UserStatus.suspended),
      ]) {
        users.others['u2'] = () => Stream.value(user);
        await pump(tester, const UserProfileScreen(uid: 'u2'));
        expect(find.text(l10n.userNotFound), findsOne);
        expect(find.text('Bora'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('error with retry', (tester) async {
      final l10n = await trL10n();
      users.others['u2'] = () => Stream.error(const Failure.network());
      await pump(tester, const UserProfileScreen(uid: 'u2'));
      expect(find.byType(AppErrorView), findsOne);
      users.others['u2'] = () => Stream.value(_user('u2', 'Bora'));
      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);
    });

    testWidgets('BR-09: a conflict is explained', (tester) async {
      final l10n = await trL10n();
      fakes.friendships.result = const Err(Failure.conflict());
      await pump(tester, const UserProfileScreen(uid: 'u2'));
      await tester.tap(key('friend-add-u2'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.errorConflict), findsOne);
      expect(fakes.analytics.events, isEmpty);
    });

    testWidgets('blocking asks first', (tester) async {
      final l10n = await trL10n();
      await pump(tester, const UserProfileScreen(uid: 'u2'));
      await tester.tap(key('friend-menu-u2'));
      await tester.pumpAndSettle();
      await tester.tap(key('menu-block'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.userBlockTitle), findsOne);
      expect(fakes.friendships.calls, ['watch:u1']);
      await tester.tap(key('confirm-action'));
      await tester.pumpAndSettle();
      expect(fakes.friendships.calls.last, 'block:u1:u2');
      expect(fakes.analytics.events, ['user_blocked']);
    });

    testWidgets('reporting needs a reason and survives an error', (
      tester,
    ) async {
      final l10n = await trL10n();
      await pump(tester, const UserProfileScreen(uid: 'u2'));
      await tester.tap(key('friend-menu-u2'));
      await tester.pumpAndSettle();
      await tester.tap(key('menu-report'));
      await tester.pumpAndSettle();
      await tester.tap(key('report-send'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.validationRequired), findsOne);
      expect(fakes.reports.reports, isEmpty);

      fakes.reports.result = const Err(Failure.network());
      await tester.enterText(key('report-reason'), 'spam');
      await tester.tap(key('report-send'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.errorNetwork), findsOne);
      expect(find.text('spam'), findsOne);

      fakes.reports.result = const Success(null);
      await tester.tap(key('report-send'));
      await tester.pumpAndSettle();
      expect(fakes.reports.reports.last, (
        'u1',
        ReportTargetType.user,
        'u2',
        'spam',
      ));
      expect(find.text(l10n.userReportSent), findsOne);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  group('Search', () {
    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(key('user-search-field'), text);
      await tester.pump(UserSearchScreen.debounce);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('hint first, no request under 3 characters', (tester) async {
      final l10n = await trL10n();
      await pump(tester, const UserSearchScreen());
      expect(find.text(l10n.searchPromptTitle), findsOne);
      await type(tester, '@bo');
      expect(find.text(l10n.searchPromptTitle), findsOne);
      expect(fakes.search.queries, isEmpty);
    });

    testWidgets('waits for a pause in typing', (tester) async {
      await pump(tester, const UserSearchScreen());
      await tester.enterText(key('user-search-field'), 'bor');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(key('user-search-field'), 'Bora');
      await tester.pump(const Duration(milliseconds: 200));
      expect(fakes.search.queries, isEmpty);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(fakes.search.queries, ['bora']);
    });

    testWidgets('hides me, closed accounts and blocks in either direction', (
      tester,
    ) async {
      fakes.friendships.records = [
        friendshipFor(FriendRelation.blockedByMe, 'u4')!,
        friendshipFor(FriendRelation.blockedByThem, 'u5')!,
        friendshipFor(FriendRelation.outgoing, 'u3')!,
      ];
      fakes.search.result = Success([
        _user('u1', 'Me'),
        _user('u2', 'Bora'),
        _user('u3', 'Can'),
        _user('u4', 'Blocked'),
        _user('u5', 'Blocker'),
        _user('u6', 'Banned', status: UserStatus.banned),
      ]);
      await pump(tester, const UserSearchScreen());
      await type(tester, 'any');
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);
      expect(find.text('Can'), findsOne);
      for (final hidden in ['Me', 'Blocked', 'Blocker', 'Banned']) {
        expect(find.text(hidden), findsNothing);
      }
      expect(key('friend-add-u2'), findsOne);
      expect(key('friend-withdraw-u3'), findsOne);

      await tester.tap(key('friend-add-u2'));
      await tester.pumpAndSettle();
      expect(fakes.friendships.calls.last, 'add:u1:u2');
    });

    testWidgets('says who is a friend already', (tester) async {
      final l10n = await trL10n();
      fakes.friendships.records = [friendshipWith('u2')];
      fakes.search.result = Success([_user('u2', 'Bora')]);
      await pump(tester, const UserSearchScreen());
      await type(tester, 'bora');
      await tester.pumpAndSettle();
      expect(find.text(l10n.friendAlready), findsOne);
    });

    testWidgets('shows nobody until the blocks are known', (tester) async {
      fakes.friendships.records = null;
      fakes.search.result = Success([_user('u2', 'Bora')]);
      await pump(tester, const UserSearchScreen());
      await type(tester, 'bora');
      await tester.pump(const Duration(milliseconds: 301));
      expect(find.text('Bora'), findsNothing);
      expect(find.byType(Skeleton), findsWidgets);
      fakes.friendships.emit(<Friendship>[]);
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);
    });

    testWidgets('no result, and text no username can match', (tester) async {
      final l10n = await trL10n();
      await pump(tester, const UserSearchScreen());
      await type(tester, 'nobody');
      await tester.pumpAndSettle();
      expect(find.text(l10n.searchEmptyTitle), findsOne);
      await type(tester, 'şule');
      expect(find.text(l10n.searchEmptyTitle), findsOne);
      expect(fakes.search.queries, ['nobody']);
    });

    testWidgets('error with retry', (tester) async {
      final l10n = await trL10n();
      fakes.search.result = const Err(Failure.network());
      await pump(tester, const UserSearchScreen());
      await type(tester, 'bora');
      await tester.pumpAndSettle();
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.search
        ..result = Success([_user('u2', 'Bora')])
        ..pending = Completer();
      await tester.tap(find.text(l10n.retry));
      // The retry is visible: no old error while it runs.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 301));
      expect(find.text(l10n.errorNetwork), findsNothing);
      expect(find.byType(Skeleton), findsWidgets);
      fakes.search.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Bora'), findsOne);
    });
  });
}
