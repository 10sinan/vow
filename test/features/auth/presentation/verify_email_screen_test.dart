import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/screens/verify_email_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository(initial: unverifiedUser));

  testWidgets('shows the address and the resend cooldown', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const VerifyEmailScreen(), auth: auth);
    expect(find.textContaining('a@b.co'), findsOne);
    expect(find.text(l10n.verifyEmailResendIn(60)), findsOne);

    await tester.pump(const Duration(seconds: 60));
    expect(find.text(l10n.verifyEmailResend), findsOne);
    await tester.tap(find.byKey(const Key('verify-resend')));
    await tester.pumpAndSettle();
    expect(auth.calls, contains('sendEmailVerification'));
    expect(find.text(l10n.verifyEmailResent), findsOne);
    expect(find.text(l10n.verifyEmailResendIn(60)), findsOne);
  });

  testWidgets('"I verified" while still unverified → snackbar', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const VerifyEmailScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('verify-confirm')));
    await tester.pumpAndSettle();
    expect(auth.calls, contains('reload'));
    expect(find.text(l10n.verifyEmailNotYet), findsOne);
  });

  testWidgets('"I verified" after verifying shows no error', (tester) async {
    final l10n = await trL10n();
    auth.reloadResult = const Success(verifiedUser);
    await tester.pumpScreen(const VerifyEmailScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('verify-confirm')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.verifyEmailNotYet), findsNothing);
    expect(auth.currentUser, verifiedUser);
  });

  testWidgets('reload failures are reported', (tester) async {
    final l10n = await trL10n();
    auth.reloadResult = failed(const Failure.network());
    await tester.pumpScreen(const VerifyEmailScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('verify-confirm')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.errorNetwork), findsOne);
  });

  testWidgets('can sign out', (tester) async {
    await tester.pumpScreen(const VerifyEmailScreen(), auth: auth);
    await tester.tap(find.byKey(const Key('verify-sign-out')));
    await tester.pumpAndSettle();
    expect(auth.calls, contains('signOut'));
  });
}
