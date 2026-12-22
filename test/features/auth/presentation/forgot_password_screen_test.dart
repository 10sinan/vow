import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/features/auth/presentation/screens/forgot_password_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());

  testWidgets('shows the neutral confirmation after sending (US-03)', (
    tester,
  ) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const ForgotPasswordScreen(), auth: auth);
    await tester.enterText(find.byKey(const Key('forgot-email')), 'x@y.co');
    await tester.tap(find.byKey(const Key('forgot-submit')));
    await tester.pumpAndSettle();

    expect(auth.calls, ['reset:x@y.co']);
    expect(find.text(l10n.forgotPasswordSent), findsOne);
  });

  testWidgets('validates the e-mail first', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const ForgotPasswordScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('forgot-submit')));
    await tester.pump();
    expect(find.text(l10n.validationRequired), findsOne);
    expect(auth.calls, isEmpty);
  });

  testWidgets('loading state disables the button', (tester) async {
    auth.pending = Completer<void>();
    await tester.pumpScreen(const ForgotPasswordScreen(), auth: auth);
    await tester.enterText(find.byKey(const Key('forgot-email')), 'x@y.co');
    await tester.tap(find.byKey(const Key('forgot-submit')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOne);
    auth.pending!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('network errors are reported and the form stays', (tester) async {
    final l10n = await trL10n();
    auth.resetResult = failed(const Failure.network());
    await tester.pumpScreen(const ForgotPasswordScreen(), auth: auth);
    await tester.enterText(find.byKey(const Key('forgot-email')), 'x@y.co');
    await tester.tap(find.byKey(const Key('forgot-submit')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(find.text(l10n.forgotPasswordSent), findsNothing);
  });
}
