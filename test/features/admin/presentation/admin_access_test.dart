import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../admin_samples.dart';
import 'admin_app.dart';

/// Who gets into the admin screens, and who has to leave (modules/admin §8.3).
void main() {
  late Fakes fakes;
  setUp(() => fakes = Fakes()..moderation.put([report()]));

  testWidgets('only admins have the row in the settings', (tester) async {
    tester.useTallScreen();
    final users = usersWithFriends();
    await tester.openApp('/settings', fakes, users: users);
    expect(tester.byKey('settings-admin'), findsNothing);
    users.emit(appUser(role: GlobalRole.admin));
    await tester.settle();
    await tester.tapKey('settings-admin');
    expect(tester.byKey('admin'), findsOne);
  });

  for (final location in ['/admin', '/admin/reports/r1', '/admin/users/u2']) {
    testWidgets('$location leads everybody else home, with a word why', (
      tester,
    ) async {
      final l10n = await tester.openApp(location, fakes);
      expect(tester.byKey('home'), findsOne);
      expect(find.text(l10n.adminOnly), findsOne);
      expect(fakes.roles.accessChecks, 0);
    });
  }

  /// Through the settings, as a user does: screens on top of others are not
  /// part of the location the route guard sees.
  Future<FakeUserRepository> openNested(WidgetTester tester) async {
    tester.useTallScreen();
    final users = adminUsers();
    await tester.openAdmin('/settings', fakes, users: users);
    await tester.tapKey('settings-admin');
    await tester.tapKey('admin-reports');
    await tester.tapKey('report-r1');
    expect(tester.byKey('report'), findsOne);
    return users;
  }

  testWidgets('whoever loses the role leaves the panel at once', (
    tester,
  ) async {
    final users = await openNested(tester);
    final l10n = await trL10n();
    users.emit(appUser());
    await tester.settle();
    expect(tester.byKey('report'), findsNothing);
    expect(tester.byKey('home'), findsOne);
    expect(find.text(l10n.adminOnly), findsOne);
    // Nothing is left below it.
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(tester.byKey('admin'), findsNothing);
  });

  testWidgets('a blocked admin sees why, not that they are no admin', (
    tester,
  ) async {
    final users = await openNested(tester);
    final l10n = await trL10n();
    users.emit(appUser(status: UserStatus.banned));
    await tester.settle();
    expect(find.text(l10n.blockedBodyBanned), findsOne);
    expect(find.text(l10n.adminOnly), findsNothing);
  });

  testWidgets('losing the role elsewhere changes nothing on the screen', (
    tester,
  ) async {
    tester.useTallScreen();
    final users = adminUsers();
    final l10n = await tester.openAdmin('/settings', fakes, users: users);
    users.emit(appUser());
    await tester.settle();
    expect(tester.byKey('settings'), findsOne);
    expect(tester.byKey('settings-admin'), findsNothing);
    expect(find.text(l10n.adminOnly), findsNothing);
  });

  testWidgets('waits for a token that knows the role (§8.2)', (tester) async {
    fakes.roles.accessPending = Completer();
    await tester.openAdmin('/admin', fakes);
    expect(tester.byKey('admin-gate'), findsOne);
    expect(fakes.moderation.countReads, 0);
    fakes.roles.accessPending!.complete();
    await tester.settle();
    expect(tester.byKey('admin'), findsOne);
  });

  testWidgets('says so if the token never does, and tries again', (
    tester,
  ) async {
    fakes.roles.access = const Err(Failure.permission());
    final l10n = await tester.openAdmin('/admin', fakes);
    expect(find.text(l10n.errorPermission), findsOne);
    fakes.roles.access = const Success(null);
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(tester.byKey('admin'), findsOne);
  });
}
