import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/settings/presentation/settings_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository(initial: verifiedUser));

  Future<void> enterPassword(WidgetTester tester, String pw) =>
      tester.enterText(
        find.descendant(
          of: find.byKey(const Key('reauth-password')),
          matching: find.byType(EditableText),
        ),
        pw,
      );

  testWidgets('signs out', (tester) async {
    await tester.pumpScreen(const SettingsScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('settings-sign-out')));
    await tester.pumpAndSettle();
    expect(auth.calls, ['signOut']);
  });

  testWidgets('delete: re-auth → confirm → delete (BR-09)', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const SettingsScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('settings-delete-account')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.deleteAccountReauthTitle), findsOne);

    await enterPassword(tester, 'secret123');
    await tester.tap(find.byKey(const Key('reauth-continue')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.deleteAccountConfirmTitle), findsOne);

    await tester.tap(find.byKey(const Key('delete-confirm')));
    await tester.pumpAndSettle();
    expect(auth.calls, ['reauth', 'delete']);
    expect(find.text(l10n.deleteAccountDone), findsOne);
  });

  testWidgets('wrong password is shown inside the re-auth dialog', (
    tester,
  ) async {
    final l10n = await trL10n();
    auth.reauthResult = failed(
      const Failure.auth(AuthErrorCode.invalidCredentials),
    );
    await tester.pumpScreen(const SettingsScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('settings-delete-account')));
    await tester.pumpAndSettle();
    await enterPassword(tester, 'wrong123');
    await tester.tap(find.byKey(const Key('reauth-continue')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorInvalidCredentials), findsOne);
    expect(find.text(l10n.deleteAccountConfirmTitle), findsNothing);
    expect(auth.calls, ['reauth']);
  });

  testWidgets('cancelling the confirmation deletes nothing', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const SettingsScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('settings-delete-account')));
    await tester.pumpAndSettle();
    await enterPassword(tester, 'secret123');
    await tester.tap(find.byKey(const Key('reauth-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(auth.calls, ['reauth']);
  });

  testWidgets('re-auth can be retried after a wrong password', (tester) async {
    final l10n = await trL10n();
    auth.reauthResult = failed(
      const Failure.auth(AuthErrorCode.invalidCredentials),
    );
    await tester.pumpScreen(const SettingsScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('settings-delete-account')));
    await tester.pumpAndSettle();
    await enterPassword(tester, 'wrong123');
    await tester.tap(find.byKey(const Key('reauth-continue')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.errorInvalidCredentials), findsOne);

    auth.reauthResult = const Success(null);
    await tester.tap(find.byKey(const Key('reauth-continue')));
    await tester.pumpAndSettle();
    expect(auth.calls, ['reauth', 'reauth']);
    expect(find.text(l10n.deleteAccountConfirmTitle), findsOne);
  });

  testWidgets('editing the password clears the server error', (tester) async {
    final l10n = await trL10n();
    auth.reauthResult = failed(
      const Failure.auth(AuthErrorCode.invalidCredentials),
    );
    await tester.pumpScreen(const SettingsScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('settings-delete-account')));
    await tester.pumpAndSettle();
    await enterPassword(tester, 'wrong123');
    await tester.tap(find.byKey(const Key('reauth-continue')));
    await tester.pumpAndSettle();
    await enterPassword(tester, 'other123');
    await tester.pump();
    expect(find.text(l10n.errorInvalidCredentials), findsNothing);
  });
}
