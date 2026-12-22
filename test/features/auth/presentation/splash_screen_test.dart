import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/features/auth/presentation/screens/splash_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows a spinner, then an error with retry after the timeout', (
    tester,
  ) async {
    final l10n = await trL10n();
    final auth = FakeAuthRepository(initial: verifiedUser);
    await tester.pumpScreen(const SplashScreen(), auth: auth);
    expect(find.byType(CircularProgressIndicator), findsOne);

    await tester.pump(const Duration(seconds: 10));
    expect(find.byKey(const Key('splash-error')), findsOne);
    expect(find.text(l10n.splashLoadFailed), findsOne);

    await tester.tap(find.text(l10n.retry));
    await tester.pump();
    expect(find.byKey(const Key('splash-error')), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOne);
    await tester.pump(const Duration(seconds: 10));
  });
}
