import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/screens/setup_profile_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeUserRepository users;

  setUp(() => users = FakeUserRepository());

  Future<void> fill(WidgetTester tester, String username, String name) async {
    await tester.enterText(find.byKey(const Key('setup-username')), username);
    await tester.enterText(find.byKey(const Key('setup-display-name')), name);
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('setup-submit')));
    await tester.tap(find.byKey(const Key('setup-submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('defaults the time zone to the device zone', (tester) async {
    await tester.pumpScreen(const SetupProfileScreen(), users: users);
    await tester.pumpAndSettle();
    expect(find.text('Europe/Istanbul'), findsOne);
  });

  testWidgets('validates the username (BR-03)', (tester) async {
    final l10n = await trL10n();
    await tester.pumpScreen(const SetupProfileScreen(), users: users);
    await fill(tester, '1abc', 'Ayşe');
    await submit(tester);
    expect(find.text(l10n.validationUsernameStart), findsOne);
    expect(users.calls, isEmpty);
  });

  testWidgets('completes the profile with normalized values', (tester) async {
    await tester.pumpScreen(const SetupProfileScreen(), users: users);
    await tester.pumpAndSettle();
    await fill(tester, 'Ayse_1', 'Ayşe');
    await submit(tester);
    expect(users.calls, ['complete:ayse_1:Ayşe:Europe/Istanbul']);
  });

  testWidgets('a taken username is shown under the field', (tester) async {
    final l10n = await trL10n();
    users.completeResult = failed(
      const Failure.auth(AuthErrorCode.usernameTaken),
    );
    await tester.pumpScreen(const SetupProfileScreen(), users: users);
    await fill(tester, 'ayse', 'Ayşe');
    await submit(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('setup-username')),
        matching: find.text(l10n.errorUsernameTaken),
      ),
      findsOne,
    );
  });

  testWidgets('the time zone can be changed from the picker', (tester) async {
    await tester.pumpScreen(const SetupProfileScreen(), users: users);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup-timezone')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'utc');
    await tester.pumpAndSettle();
    await tester.tap(find.text('UTC'));
    await tester.pumpAndSettle();

    await fill(tester, 'ayse', 'Ayşe');
    await submit(tester);
    expect(users.calls, ['complete:ayse:Ayşe:UTC']);
  });

  testWidgets('can pick another name after "taken"', (tester) async {
    final l10n = await trL10n();
    users.completeResult = failed(
      const Failure.auth(AuthErrorCode.usernameTaken),
    );
    await tester.pumpScreen(const SetupProfileScreen(), users: users);
    await tester.pumpAndSettle();
    await fill(tester, 'ayse', 'Ayşe');
    await submit(tester);
    expect(find.text(l10n.errorUsernameTaken), findsOne);

    users.completeResult = const Success(null);
    await tester.enterText(find.byKey(const Key('setup-username')), 'ayse_2');
    await tester.pumpAndSettle(); // let the error text fade out
    expect(find.text(l10n.errorUsernameTaken), findsNothing);
    await submit(tester);
    expect(users.calls, hasLength(2));
    expect(users.calls.last, startsWith('complete:ayse_2:'));
  });
}
