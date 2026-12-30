import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/presentation/screens/blocked_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  for (final (status, text) in [
    (UserStatus.banned, 'blockedBodyBanned'),
    (UserStatus.suspended, 'blockedBodySuspended'),
  ]) {
    testWidgets('explains a $status account and allows sign-out', (
      tester,
    ) async {
      final l10n = await trL10n();
      final auth = FakeAuthRepository(initial: verifiedUser);
      final users = FakeUserRepository()..current = appUser(status: status);
      await tester.pumpScreen(const BlockedScreen(), auth: auth, users: users);
      await tester.pumpAndSettle();

      final expected = text == 'blockedBodyBanned'
          ? l10n.blockedBodyBanned
          : l10n.blockedBodySuspended;
      expect(find.text(expected), findsOne);
      expect(find.text(l10n.blockedTitle), findsOne);

      await tester.tap(find.byKey(const Key('blocked-sign-out')));
      await tester.pumpAndSettle();
      expect(auth.calls, contains('signOut'));
    });
  }

  group('why, and until when (modules/admin BR-17, BR-18)', () {
    Future<FakeUserRepository> open(
      WidgetTester tester, {
      required UserStatus status,
      Stream<String?> Function(String uid)? reason,
    }) async {
      final users = FakeUserRepository()
        ..current = appUser(
          status: status,
          suspendedUntil: DateTime.utc(2027, 1, 13, 9),
        );
      if (reason != null) users.blockReason = reason;
      await tester.pumpScreen(
        const BlockedScreen(),
        auth: FakeAuthRepository(initial: verifiedUser),
        users: users,
      );
      await tester.pumpAndSettle();
      return users;
    }

    testWidgets('a suspension', (tester) async {
      final l10n = await trL10n();
      String? asked;
      await open(
        tester,
        status: UserStatus.suspended,
        reason: (uid) {
          asked = uid;
          return Stream.value('Hakaret');
        },
      );
      expect(asked, 'u1');
      expect(find.text(l10n.blockedReason('Hakaret')), findsOne);
      expect(find.text(l10n.blockedUntil('13 Oca 12:00')), findsOne);
    });

    testWidgets('a ban has no end', (tester) async {
      final l10n = await trL10n();
      await open(
        tester,
        status: UserStatus.banned,
        reason: (_) => Stream.value('Sahte hesap'),
      );
      expect(find.text(l10n.blockedReason('Sahte hesap')), findsOne);
      expect(find.byKey(const Key('blocked-until')), findsNothing);
    });

    testWidgets('without a reason the rest is still there', (tester) async {
      final l10n = await trL10n();
      await open(
        tester,
        status: UserStatus.banned,
        reason: (_) => Stream.error(const Failure.network()),
      );
      expect(find.text(l10n.blockedBodyBanned), findsOne);
      expect(find.byKey(const Key('blocked-reason')), findsNothing);
    });
  });
}
