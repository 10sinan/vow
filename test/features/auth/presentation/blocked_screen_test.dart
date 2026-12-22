import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
}
