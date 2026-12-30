import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/tear_off_ticket.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/home/presentation/landing_ticket.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/real_fonts.dart';
import '../../challenges/challenge_samples.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../check_in_samples.dart';
import 'check_in_app.dart';

/// The proof form as a ticket, and its stub that is torn off (Prompt 11 C).
void main() {
  setUpAll(loadRealFonts);

  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  const today = 'c1_u1_20270113';
  const frame = Duration(milliseconds: 16);

  void phone(WidgetTester tester, {double width = 390, double height = 800}) {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// The form over home, with a photo.
  Future<AppLocalizations> fill(WidgetTester tester) async {
    final l10n = await tester.openApp('/home', fakes);
    await tester.tapKey('check-in-c1');
    await tester.tapKey('photo-add');
    await tester.tapKey('photo-camera');
    return l10n;
  }

  Future<void> send(WidgetTester tester) async {
    await tester.tap(tester.byKey('check-in-send'));
    await tester.pump();
  }

  /// Where the middle of the stub is painted; `null` without the form.
  Offset? stub(WidgetTester tester) {
    final finder = find.descendant(
      of: find.byType(TearOffTicket),
      matching: find.byWidgetPredicate((w) => w is TicketPiece && w.isStub),
    );
    return finder.evaluate().isEmpty ? null : tester.getCenter(finder);
  }

  testWidgets('the stub flies away, then the form closes', (tester) async {
    phone(tester);
    final l10n = await fill(tester);
    final rest = stub(tester)!;
    final body = tester.getRect(tester.byKey('check-in-note'));
    await send(tester);
    var last = rest;
    var frames = 0;
    while (stub(tester) != null && frames < 200) {
      final now = stub(tester)!;
      if (now.dy < -200) break;
      // No jump, also not where the two parts of the motion meet.
      expect((now - last).distance, lessThan(75), reason: 'frame $frames');
      // Nothing is laid out again; the page itself slides when it closes.
      final field = tester.getRect(tester.byKey('check-in-note'));
      expect((field.top, field.size), (body.top, body.size));
      last = now;
      frames++;
      await tester.pump(frame);
    }
    expect(last.dy, lessThan(0));
    expect(frames * 16, inInclusiveRange(700, 1100));
    await tester.settle();
    expect(tester.byKey('check-in-form'), findsNothing);
    expect(find.text(l10n.checkInSent), findsOne);
    expect(fakes.checkIns.calls, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  group('back on home', () {
    final onHome = find.descendant(
      of: find.byType(LandingTicket),
      matching: find.byWidgetPredicate((w) => w is TicketPiece && w.isStub),
    );

    /// Sends it; the server shows the check-in before it answers.
    Future<void> hand(WidgetTester tester) async {
      fakes.checkIns.pending = Completer();
      await fill(tester);
      await send(tester);
      await tester.pump(frame);
      fakes.checkIns.put([checkIn()]);
      await tester.pump(frame);
      fakes.checkIns.pending!.complete();
    }

    testWidgets('the new stub drops into place, once', (tester) async {
      phone(tester);
      final l10n = await tester.openApp('/home', fakes);
      final rest = tester.getCenter(onHome);
      await hand(tester);
      final way = <Offset>[];
      for (var i = 0; i < 200; i++) {
        await tester.pump(frame);
        if (onHome.evaluate().isEmpty) continue;
        // It goes to where it starts while nothing of it can be seen.
        final opacity = tester.widget<Opacity>(
          find.ancestor(of: onHome, matching: find.byType(Opacity)).first,
        );
        if (opacity.opacity == 0) {
          way.clear();
          continue;
        }
        final now = tester.getCenter(onHome);
        if (way.isNotEmpty) {
          expect((now - way.last).distance, lessThan(25), reason: 'frame $i');
        }
        way.add(now);
      }
      // Seen from the start, not under the form that closes.
      expect(way.map((p) => p.dy).reduce(min), closeTo(rest.dy - 130, 15));
      expect(way.last, rest);
      expect(find.text(l10n.checkInStatusInReview), findsOne);
      await tester.settle();

      // Not again for the same check-in.
      goTo(tester, '/challenges');
      await tester.settle();
      goTo(tester, '/home');
      for (var i = 0; i < 60; i++) {
        await tester.pump(frame);
        if (onHome.evaluate().isNotEmpty) {
          expect(tester.getCenter(onHome).dy, closeTo(rest.dy, 0.1));
        }
      }
    });

    testWidgets('it is just there with reduced motion', (tester) async {
      phone(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final l10n = await tester.openApp('/home', fakes);
      final rest = tester.getCenter(onHome);
      await hand(tester);
      for (var i = 0; i < 100; i++) {
        await tester.pump(frame);
        if (onHome.evaluate().isNotEmpty) {
          expect(tester.getCenter(onHome).dy, rest.dy);
        }
      }
      expect(find.text(l10n.checkInStatusInReview), findsOne);
    });
  });

  testWidgets('it waits for the server', (tester) async {
    phone(tester);
    fakes.checkIns.pending = Completer();
    final l10n = await fill(tester);
    final rest = stub(tester)!;
    await send(tester);
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
      expect(stub(tester)!.dx, rest.dx);
    }
    expect(find.text(l10n.checkInSending), findsOne);
    fakes.checkIns.pending!.complete();
    for (var i = 0; i < 20; i++) {
      await tester.pump(frame);
    }
    expect(stub(tester)!.dx, isNot(rest.dx));
    await tester.settle();
    expect(tester.byKey('check-in-form'), findsNothing);
  });

  testWidgets('nothing is torn when it fails', (tester) async {
    phone(tester);
    fakes.checkIns.failures.add(const Failure.network());
    final l10n = await fill(tester);
    final rest = stub(tester)!;
    await tester.enterText(tester.byKey('check-in-note'), 'Bitti');
    await send(tester);
    for (var i = 0; i < 100; i++) {
      await tester.pump(frame);
      expect(stub(tester)!.dx, rest.dx);
    }
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(find.text('Bitti'), findsOne);
    expect(tester.byKey('photo-remove-new-1'), findsOne);
  });

  testWidgets('going back does not wait for it', (tester) async {
    phone(tester);
    final l10n = await fill(tester);
    await send(tester);
    for (var i = 0; i < 20; i++) {
      await tester.pump(frame);
    }
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(tester.byKey('check-in-form'), findsNothing);
    // Only the form was closed.
    expect(tester.byKey('check-in-c1'), findsOne);
    expect(find.text(l10n.checkInSent), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with reduced motion the form just closes', (tester) async {
    phone(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final l10n = await fill(tester);
    final rest = stub(tester)!;
    await send(tester);
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
      if (stub(tester) case final now?) expect(now.dy, rest.dy);
    }
    expect(tester.byKey('check-in-form'), findsNothing);
    expect(find.text(l10n.checkInSent), findsOne);
  });

  testWidgets('extra proof is torn off too', (tester) async {
    phone(tester);
    fakes.checkIns.put([checkIn(status: CheckInStatus.needsMoreProof)]);
    final l10n = await tester.openApp('/check-ins/$today/edit', fakes);
    expect(find.text(l10n.checkInOldPhotosStay), findsOne);
    await tester.tapKey('photo-add');
    await tester.tapKey('photo-camera');
    final rest = stub(tester)!;
    await send(tester);
    for (var i = 0; i < 50; i++) {
      await tester.pump(frame);
    }
    expect(stub(tester)!.dy, lessThan(rest.dy));
    await tester.settle();
    expect(tester.byKey('check-in-form'), findsNothing);
    expect(find.text(l10n.checkInProofSent), findsOne);
  });

  testWidgets('the button stays in sight above the keyboard', (tester) async {
    phone(tester, width: 320, height: 568);
    await fill(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.settle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(tester.byKey('check-in-send')).bottom,
      lessThanOrEqualTo(568 - 250),
    );
  });

  for (final locale in ['tr', 'en']) {
    for (final scale in [1.0, 1.3, 2.0]) {
      for (final brightness in Brightness.values) {
        testWidgets('fits: 320 dp, $locale, $scale, ${brightness.name}', (
          tester,
        ) async {
          phone(tester, width: 320, height: 568);
          tester.platformDispatcher
            ..textScaleFactorTestValue = scale
            ..platformBrightnessTestValue = brightness;
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          fakes = runningFakes(
            activeChallenge(
              settings: sampleSettings.copyWith(
                title:
                    'Her sabah güneş doğmadan önce sahilde en az beş '
                    'kilometre koş',
                cameraOnly: true,
                noteRequired: true,
              ),
            ),
          );
          fakes.proofPhotos.autoUpload = false;
          await tester.openApp('/challenges/c1/check-in', fakes);
          tester.platformDispatcher.localesTestValue = [Locale(locale)];
          await tester.settle();
          expect(tester.takeException(), isNull);
          // What is missing is said.
          await tester.tapKey('check-in-send');
          expect(tester.takeException(), isNull);
          await tester.tapKey('photo-add');
          await tester.enterText(tester.byKey('check-in-note'), 'Bitti ' * 40);
          await tester.tapKey('check-in-send');
          expect(tester.byKey('upload-cancel'), findsOne);
          expect(tester.takeException(), isNull);
          fakes.checkIns.failures.add(const Failure.network());
          fakes.proofPhotos.uploads.single.finish();
          await tester.settle();
          expect(tester.takeException(), isNull);
          await tester.tapKey('check-in-send');
          await tester.settle();
          expect(tester.byKey('check-in-form'), findsNothing);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
