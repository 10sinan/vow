import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/features/auth/presentation/screens/register_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

Finder _input(String key) => find.descendant(
  of: find.byKey(Key(key)),
  matching: find.byType(EditableText),
);

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());

  Future<void> fill(
    WidgetTester tester, {
    String email = 'a@b.co',
    String password = 'secret123',
    String? confirm,
    bool consent = true,
  }) async {
    await tester.enterText(_input('register-email'), email);
    await tester.enterText(_input('register-password'), password);
    await tester.enterText(_input('register-confirm'), confirm ?? password);
    if (consent) await tester.tap(find.byKey(const Key('register-consent')));
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('register-submit')));
    await tester.tap(find.byKey(const Key('register-submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('enforces the password policy (BR-01)', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const RegisterScreen(), auth: auth);
    await fill(tester, password: 'abcdefgh');
    await submit(tester);
    expect(find.text(l10n.validationPasswordDigit), findsOne);
    expect(auth.calls, isEmpty);
  });

  testWidgets('requires matching passwords', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const RegisterScreen(), auth: auth);
    await fill(tester, confirm: 'secret124');
    await submit(tester);
    expect(find.text(l10n.validationPasswordMismatch), findsOne);
    expect(auth.calls, isEmpty);
  });

  testWidgets('requires KVKK consent', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const RegisterScreen(), auth: auth);
    await fill(tester, consent: false);
    await submit(tester);
    expect(find.text(l10n.registerKvkkRequired), findsOne);
    expect(auth.calls, isEmpty);
  });

  testWidgets('creates the account', (tester) async {
    await tester.pumpScreen(const RegisterScreen(), auth: auth);
    await fill(tester);
    await submit(tester);
    expect(auth.calls, ['signUp:a@b.co']);
  });

  testWidgets('shows "e-mail in use" under the e-mail field', (tester) async {
    final l10n = await trL10n();
    auth.signUpResult = failed(const Failure.auth(AuthErrorCode.emailInUse));
    await tester.pumpScreen(const RegisterScreen(), auth: auth);
    await fill(tester);
    await submit(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('register-email')),
        matching: find.text(l10n.errorEmailInUse),
      ),
      findsOne,
    );
  });

  testWidgets('too many requests → snackbar', (tester) async {
    final l10n = await trL10n();
    auth.signUpResult = failed(
      const Failure.auth(AuthErrorCode.tooManyRequests),
    );
    await tester.pumpScreen(const RegisterScreen(), auth: auth);
    await fill(tester);
    await submit(tester);
    expect(find.text(l10n.errorTooManyRequests), findsOne);
  });

  testWidgets('can resubmit after a server-side field error', (tester) async {
    final l10n = await trL10n();
    auth.signUpResult = failed(const Failure.auth(AuthErrorCode.emailInUse));
    await tester.pumpScreen(const RegisterScreen(), auth: auth);
    await fill(tester);
    await submit(tester);
    expect(find.text(l10n.errorEmailInUse), findsOne);

    auth.signUpResult = null;
    await tester.enterText(_input('register-email'), 'new@b.co');
    await tester.pump();
    expect(find.text(l10n.errorEmailInUse), findsNothing);
    await submit(tester);
    expect(auth.calls, ['signUp:a@b.co', 'signUp:new@b.co']);
  });
}
