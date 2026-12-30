import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BackButton;
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/moderation_error_code.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../../../helpers/fake_challenges.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../admin_samples.dart';
import 'admin_app.dart';

void main() {
  late Fakes fakes;
  late FakeUserRepository users;
  late FakeLive<AppUser?> bora;
  setUp(() {
    fakes = Fakes()..now = reportedAt.add(const Duration(hours: 2));
    bora = FakeLive(appUser(uid: 'u2', username: 'bora', displayName: 'Bora'));
    users = adminUsers()..others['u2'] = bora.watch;
  });

  const reason = 'Hakaret içeren yorumlar';
  const page = '/admin/users/u2';

  Future<void> decide(WidgetTester tester, {bool asks = true}) async {
    await tester.enterText(tester.byKey('decision-reason'), reason);
    await tester.tapKey('decision-send');
    if (asks) await tester.tapKey('confirm-action');
  }

  testWidgets('finds blocked accounts, too', (tester) async {
    fakes
      ..friendships.records = [
        friendshipWith('u2', status: FriendshipStatus.blocked, blockedBy: 'u2'),
      ]
      ..search.result = Success([
        appUser(
          uid: 'u2',
          username: 'bora',
          displayName: 'Bora',
          status: UserStatus.banned,
        ),
        appUser(uid: 'u4', username: 'borabora', displayName: 'Bora Bora'),
      ]);
    final l10n = await tester.openAdmin('/admin/users', fakes, users: users);
    expect(find.text(l10n.searchPromptTitle), findsOne);
    await tester.enterText(tester.byKey('user-search-field'), 'bor');
    await tester.settle();
    expect(find.textContaining(l10n.adminStatusBanned), findsOne);
    expect(find.text('Bora Bora'), findsOne);
    await tester.tapKey('user-u2');
    expect(tester.byKey('admin-user'), findsOne);
  });

  testWidgets('the list shows what was done to an account meanwhile', (
    tester,
  ) async {
    AppUser found(UserStatus status) => appUser(
      uid: 'u2',
      username: 'bora',
      displayName: 'Bora',
      status: status,
    );
    fakes.search.result = Success([found(UserStatus.active)]);
    final l10n = await tester.openAdmin('/admin/users', fakes, users: users);
    await tester.enterText(tester.byKey('user-search-field'), 'bor');
    await tester.settle();
    expect(find.textContaining(l10n.adminStatusActive), findsOne);
    await tester.tapKey('user-u2');
    fakes.search.result = Success([found(UserStatus.banned)]);
    await tester.tap(find.byType(BackButton));
    await tester.settle();
    expect(find.textContaining(l10n.adminStatusBanned), findsOne);
    // Without a connection the last answer stays.
    await tester.tapKey('user-u2');
    fakes.search.result = const Err(Failure.network());
    await tester.tap(find.byType(BackButton));
    await tester.settle();
    expect(find.textContaining(l10n.adminStatusBanned), findsOne);
  });

  testWidgets('search: nobody, and an error with retry', (tester) async {
    fakes.search.result = const Err(Failure.network());
    final l10n = await tester.openAdmin('/admin/users', fakes, users: users);
    await tester.enterText(tester.byKey('user-search-field'), 'bor');
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    fakes.search.result = const Success([]);
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(find.text(l10n.searchEmptyTitle), findsOne);
  });

  testWidgets('suspend, then lift it; every action has an ID of its own', (
    tester,
  ) async {
    tester.useTallScreen();
    final l10n = await tester.openAdmin(page, fakes, users: users);
    expect(find.textContaining(l10n.adminStatusActive), findsOne);
    expect(find.text(l10n.adminNoHistory), findsOne);
    expect(find.text(l10n.adminNoHiddenComments), findsOne);
    await tester.tapKey('account-suspend');
    await decide(tester);
    expect(find.text(l10n.adminDone), findsOne);
    // The form starts anew.
    expect(find.text(reason), findsNothing);
    bora.emit(
      appUser(
        uid: 'u2',
        username: 'bora',
        displayName: 'Bora',
        status: UserStatus.suspended,
        suspendedUntil: DateTime.utc(2027, 1, 13, 9),
      ),
    );
    await tester.settle();
    expect(find.textContaining('13 Oca 12:00'), findsOne);
    expect(tester.byKey('account-warn'), findsNothing);
    await tester.tapKey('account-reinstate');
    await decide(tester);
    final [suspend, reinstate] = fakes.moderation.requests;
    expect(suspend.decision.account, AccountAction.suspend);
    expect(suspend.reportsUntil, isNull);
    expect(reinstate.decision.account, AccountAction.reinstate);
    expect(reinstate.actionId, isNot(suspend.actionId));
  });

  testWidgets('the same warning twice is two warnings (§8.4)', (tester) async {
    tester.useTallScreen();
    await tester.openAdmin(page, fakes, users: users);
    for (var i = 0; i < 2; i++) {
      await tester.tapKey('account-warn');
      await decide(tester, asks: false);
    }
    expect(
      fakes.moderation.requests.map((r) => r.actionId).toSet(),
      hasLength(2),
    );
  });

  testWidgets('cleaning a profile that has nothing of its own is not offered', (
    tester,
  ) async {
    tester.useTallScreen();
    final l10n = await tester.openAdmin(page, fakes, users: users);
    await tester.tapKey('content-remove');
    await decide(tester);
    expect(find.text(l10n.adminDone), findsOne);
    bora.emit(appUser(uid: 'u2', username: 'bora', displayName: 'bora'));
    await tester.settle();
    expect(tester.byKey('content-remove'), findsNothing);
    expect(tester.byKey('account-warn'), findsOne);
  });

  testWidgets('hidden comments come back, unless their check-in is gone', (
    tester,
  ) async {
    tester.useTallScreen();
    fakes.moderation.hidden.emit([
      moderatedComment(
        status: CommentStatus.hidden,
        checkInCreatedAt: reportedAt.subtract(const Duration(days: 1)),
      ),
      moderatedComment(id: 'k2', text: 'Eski', status: CommentStatus.hidden),
    ]);
    final l10n = await tester.openAdmin(page, fakes, users: users);
    expect(tester.byKey('restore-k2'), findsNothing);
    expect(find.text(l10n.adminCannotRestore), findsOne);
    await tester.tapKey('restore-k1');
    fakes.moderation.failures.add(
      const Failure.moderation(ModerationErrorCode.stateChanged),
    );
    final field = find.descendant(
      of: tester.byKey('restore-dialog'),
      matching: tester.byKey('decision-reason'),
    );
    final send = find.descendant(
      of: tester.byKey('restore-dialog'),
      matching: tester.byKey('decision-send'),
    );
    await tester.enterText(field, reason);
    await tester.tap(send);
    await tester.settle();
    expect(find.text(l10n.errorStateChanged), findsOne);
    expect(tester.widgetList(field), hasLength(1));
    await tester.tap(send);
    await tester.settle();
    expect(tester.byKey('restore-dialog'), findsNothing);
    final request = fakes.moderation.requests.last;
    expect(request.targetType, ReportTargetType.comment);
    expect(request.targetId, 'k1');
    expect(request.decision.content, ContentAction.restore);
  });

  testWidgets('the history says what was done, and why if it is still known', (
    tester,
  ) async {
    tester.useTallScreen();
    fakes.moderation.history.emit([
      moderationAction(account: AccountAction.suspend, days: 7),
      moderationAction(
        id: 'a2',
        account: AccountAction.grantAdmin,
        reason: null,
      ),
      moderationAction(
        id: 'a3',
        content: ContentAction.remove,
        type: ReportTargetType.comment,
      ),
      moderationAction(id: 'a4', account: AccountAction.none, reason: null),
      for (var i = 5; i < 22; i++) moderationAction(id: 'a$i'),
    ]);
    final l10n = await tester.openAdmin(page, fakes, users: users);
    expect(find.text(l10n.adminDidSuspend(7)), findsOne);
    expect(find.text(l10n.adminDidGrant), findsOne);
    expect(
      find.text('${l10n.adminDidRemoveComment} · ${l10n.adminDidWarn}'),
      findsOne,
    );
    expect(find.text(l10n.adminDidDismiss), findsOne);
    expect(tester.byKey('action-a21'), findsNothing);
    await tester.tapKey('history-more');
    expect(tester.byKey('action-a21'), findsOne);
  });

  group('the role (BR-02)', () {
    testWidgets('is given and taken after a question', (tester) async {
      tester.useTallScreen();
      final l10n = await tester.openAdmin(page, fakes, users: users);
      await tester.tapKey('set-role');
      expect(find.text(l10n.adminGrantBody('Bora')), findsOne);
      await tester.tapKey('confirm-action');
      expect(find.text(l10n.adminRoleChanged), findsOne);
      bora.emit(
        appUser(uid: 'u2', displayName: 'Bora', role: GlobalRole.admin),
      );
      await tester.settle();
      expect(find.text(l10n.adminSubjectIsAdmin), findsOne);
      expect(tester.byKey('account-ban'), findsNothing);
      await tester.tapKey('set-role');
      await tester.tapKey('confirm-action');
      expect(fakes.roles.calls, [
        ('u2', true, 'action-1'),
        ('u2', false, 'action-2'),
      ]);
    });

    testWidgets('a failure says why, and trying again repeats it', (
      tester,
    ) async {
      tester.useTallScreen();
      fakes.roles.failures.add(const Failure.network());
      final l10n = await tester.openAdmin(page, fakes, users: users);
      await tester.tapKey('set-role');
      await tester.tapKey('confirm-action');
      expect(find.text(l10n.errorNetwork), findsOne);
      await tester.tapKey('set-role');
      await tester.tapKey('confirm-action');
      expect(fakes.roles.calls.map((c) => c.$3).toSet(), hasLength(1));
    });

    testWidgets('not for blocked or unfinished accounts', (tester) async {
      tester.useTallScreen();
      bora.emit(appUser(uid: 'u2', status: UserStatus.banned));
      await tester.openAdmin(page, fakes, users: users);
      expect(tester.byKey('set-role'), findsNothing);
      bora.emit(appUser(uid: 'u2', username: null));
      await tester.settle();
      expect(tester.byKey('set-role'), findsNothing);
    });
  });

  testWidgets('one cannot act on oneself (BR-16)', (tester) async {
    tester.useTallScreen();
    fakes.moderation.hidden.emit([
      moderatedComment(
        authorId: 'u1',
        status: CommentStatus.hidden,
        checkInCreatedAt: reportedAt.subtract(const Duration(days: 1)),
      ),
    ]);
    final l10n = await tester.openAdmin('/admin/users/u1', fakes, users: users);
    expect(find.text(l10n.adminOwnSubject), findsOne);
    for (final key in ['decision-send', 'set-role', 'restore-k1']) {
      expect(tester.byKey(key), findsNothing, reason: key);
    }
  });

  testWidgets('no such user; sections fail by themselves', (tester) async {
    tester.useTallScreen();
    fakes.moderation.history.fail(const Failure.network());
    final l10n = await tester.openAdmin(page, fakes, users: users);
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(tester.byKey('decision-send'), findsOne);
    fakes.moderation.history.emit([moderationAction()]);
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(tester.byKey('action-a1'), findsOne);
    bora.emit(null);
    await tester.settle();
    expect(find.text(l10n.userNotFound), findsOne);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.useLargeText();
    fakes.moderation.history.emit([moderationAction()]);
    await tester.openAdmin(page, fakes, users: users);
    await tester.tapKey('account-suspend');
    expect(tester.takeException(), isNull);
  });
}
