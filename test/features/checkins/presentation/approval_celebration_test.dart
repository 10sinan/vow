import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';

import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../check_in_samples.dart';
import 'check_in_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = runningFakes()..checkIns.put([checkIn()]));

  const screen = '/challenges/c1';
  final celebration = find.byKey(const Key('approval-celebration'));

  void decide([CheckInStatus status = CheckInStatus.approved]) =>
      fakes.checkIns.put([checkIn(status: status, left: null)]);

  /// The new record arrives and the card rebuilds.
  Future<void> arrive(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  for (final status in [CheckInStatus.approved, CheckInStatus.autoApproved]) {
    testWidgets('plays once when it becomes ${status.name}', (tester) async {
      await tester.openApp(screen, fakes);
      expect(celebration, findsNothing);
      decide(status);
      await arrive(tester);
      expect(celebration, findsOne);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(celebration, findsNothing);
      // The same news again is not news.
      decide(status);
      await arrive(tester);
      expect(celebration, findsNothing);
    });
  }

  testWidgets('once per check-in, even if it is approved again', (
    tester,
  ) async {
    await tester.openApp(screen, fakes);
    decide();
    await arrive(tester);
    expect(celebration, findsOne);
    await tester.settle();
    await tester.settle();
    fakes.checkIns.put([checkIn()]);
    await tester.settle();
    decide();
    await arrive(tester);
    expect(celebration, findsNothing);
  });

  testWidgets('not for a card that starts approved', (tester) async {
    decide();
    await tester.openApp(screen, fakes);
    expect(celebration, findsNothing);
  });

  testWidgets('not with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.openApp(screen, fakes);
    decide();
    await arrive(tester);
    expect(celebration, findsNothing);
  });

  testWidgets('once, with Home below the challenge', (tester) async {
    await tester.openApp('/home', fakes);
    router(tester).push<void>(screen).ignore();
    await tester.settle();
    decide();
    await arrive(tester);
    expect(celebration, findsOne);
    await tester.settle();
    await tester.settle();
    router(tester).pop();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(celebration, findsNothing);
    }
  });

  for (final start in ['/home', screen]) {
    testWidgets('never for what was decided while $start was covered', (
      tester,
    ) async {
      await tester.openApp(start, fakes);
      router(tester).push<void>('/settings').ignore();
      await tester.settle();
      decide();
      await tester.settle();
      router(tester).pop();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(celebration, findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('plays on Home too', (tester) async {
    await tester.openApp('/home', fakes);
    decide();
    await arrive(tester);
    expect(celebration, findsOne);
    await tester.settle();
    await tester.settle();
  });

  testWidgets('leaving in the middle leaves nothing behind', (tester) async {
    await tester.openApp(screen, fakes);
    decide();
    await arrive(tester);
    expect(celebration, findsOne);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
