import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/features/auth/presentation/screens/login_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());

  Future<void> fill(WidgetTester tester, String email, String password) async {
    await tester.enterText(find.byKey(const Key('login-email')), email);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('login-password')),
        matching: find.byType(EditableText),
      ),
      password,
    );
  }

  testWidgets('shows field errors and focuses the first invalid field', (
    tester,
  ) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const LoginScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();

    expect(find.text(l10n.validationRequired), findsNWidgets(2));
    final email = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login-email')),
        matching: find.byType(EditableText),
      ),
    );
    expect(email.focusNode.hasFocus, isTrue);
    expect(auth.calls, isEmpty);
  });

  testWidgets('rejects a malformed e-mail', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const LoginScreen(), auth: auth);
    await fill(tester, 'not-an-email', 'pw');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    expect(find.text(l10n.validationEmailInvalid), findsOne);
  });

  testWidgets('signs in with the entered credentials', (tester) async {
    await tester.pumpScreen(const LoginScreen(), auth: auth);
    await fill(tester, 'a@b.co', 'secret123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(auth.calls, ['signIn:a@b.co']);
  });

  testWidgets('shows a spinner and blocks double submits while loading', (
    tester,
  ) async {
    auth.pending = Completer<void>();
    await tester.pumpScreen(const LoginScreen(), auth: auth);
    await fill(tester, 'a@b.co', 'secret123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOne);
    final button = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('login-submit')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.onPressed, isNull);
    await tester.tap(find.byKey(const Key('login-submit')));
    expect(auth.calls, hasLength(1));

    auth.pending!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('wrong credentials → "E-posta veya şifre hatalı" (BR-10)', (
    tester,
  ) async {
    final l10n = await trL10n();
    auth.signInResult = failed(
      const Failure.auth(AuthErrorCode.invalidCredentials),
    );
    await tester.pumpScreen(const LoginScreen(), auth: auth);
    await fill(tester, 'a@b.co', 'wrong123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.errorInvalidCredentials), findsOne);
    expect(l10n.errorInvalidCredentials, contains('E-posta veya şifre hatalı'));
  });

  testWidgets('network failure shows the offline message', (tester) async {
    final l10n = await trL10n();
    auth.signInResult = failed(const Failure.network(message: 'raw-code'));
    await tester.pumpScreen(const LoginScreen(), auth: auth);
    await fill(tester, 'a@b.co', 'secret123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(find.textContaining('raw-code'), findsNothing);
  });
}
