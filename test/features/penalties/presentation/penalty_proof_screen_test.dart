import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

import '../../../helpers/fake_check_ins.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/challenge_samples.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../../checkins/check_in_samples.dart';
import '../../checkins/presentation/check_in_app.dart';
import 'penalty_app.dart';

void main() {
  const id = 'c1_u1_20270112';
  const proof = '/penalties/$id/proof';
  const target = 'penalty:$id';

  late Fakes fakes;
  setUp(() {
    fakes = runningFakes();
    fakes.penalties.single(id).emit(penalty());
    fakes.penalties.of('c1').emit([penalty()]);
  });

  Future<void> addPhoto(WidgetTester tester, {String source = 'camera'}) async {
    await tester.tapKey('photo-add');
    await tester.tapKey('photo-$source');
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.settle();
  }

  FilledButton sendButton(WidgetTester tester) => tester.widget(
    find.descendant(
      of: tester.byKey('penalty-send'),
      matching: find.byType(FilledButton),
    ),
  );

  testWidgets('sends the photos, from camera or gallery', (tester) async {
    // "Camera only" is for check-ins (BR-23).
    fakes = runningFakes(
      activeChallenge(settings: sampleSettings.copyWith(cameraOnly: true)),
    )..penalties.single(id).emit(penalty());
    fakes.penalties.of('c1').emit([penalty()]);
    final l10n = await tester.openApp('/challenges/c1/penalties', fakes);
    await tester.tapKey('penalty-proof-$id');
    expect(find.text(l10n.checkInFirstPhoto), findsOne);
    await addPhoto(tester);
    await addPhoto(tester, source: 'gallery');
    expect(fakes.proofPhotos.uploads, isEmpty);
    expect(fakes.proofPicker.asked, const [
      (ProofSource.camera, target),
      (ProofSource.gallery, target),
    ]);
    await tester.tapKey('penalty-send');
    expect(fakes.proofPhotos.uploads.map((u) => u.path), [
      'penalties/c1/u1/$id/new-1.jpg',
      'penalties/c1/u1/$id/new-2.jpg',
    ]);
    expect(fakes.penalties.calls, ['submitProof $id new-1,new-2']);
    expect(find.text(l10n.penaltyProofSent), findsOne);
    expect(tester.byKey('penalty-proof'), findsNothing);
    expect(tester.byKey('penalties'), findsOne);
    final event = fakes.analytics.events.indexOf('penalty_proof_submitted');
    expect(fakes.analytics.parameters[event], {'photo_count': 2});
  });

  testWidgets('loading', (tester) async {
    fakes.penalties.single(id).clear();
    await tester.openApp(proof, fakes);
    expect(find.byType(Skeleton), findsWidgets);
    expect(tester.byKey('photo-add'), findsNothing);
  });

  testWidgets('an error with retry', (tester) async {
    fakes.penalties.single(id).fail(const Failure.network());
    final l10n = await tester.openApp(proof, fakes);
    expect(find.byType(AppErrorView), findsOne);
    fakes.penalties.single(id).emit(penalty());
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(tester.byKey('photo-add'), findsOne);
  });

  testWidgets('gone: said so, no form', (tester) async {
    for (final failure in const [Failure.notFound(), Failure.permission()]) {
      fakes.penalties.single(id).fail(failure);
      await tester.pumpWidget(const SizedBox());
      final l10n = await tester.openApp(proof, fakes);
      expect(find.text(l10n.errorPenaltyNotFound), findsOne);
      expect(tester.byKey('photo-add'), findsNothing);
    }
  });

  testWidgets('not mine, answered or frozen: said so, no form', (tester) async {
    for (final (value, status, text) in [
      (penalty(userId: 'u2'), ChallengeStatus.active, 'Bu ceza sana ait değil'),
      (
        penalty(status: PenaltyStatus.proofSubmitted),
        ChallengeStatus.active,
        'Bu ceza sonuçlandı veya artık değiştirilemez',
      ),
      (
        penalty(),
        ChallengeStatus.frozen,
        'Düello donduruldu; şu an kanıt gönderilemez',
      ),
    ]) {
      fakes = runningFakes(activeChallenge(status: status));
      fakes.penalties.single(value.id).emit(value);
      fakes.proofPicker.lost = (penaltyPhotoTarget(value.id), preparedPhoto());
      await tester.pumpWidget(const SizedBox());
      await tester.openApp('/penalties/${value.id}/proof', fakes);
      expect(find.text(text), findsOne);
      expect(tester.byKey('photo-add'), findsNothing);
      expect(fakes.proofPicker.lost, isNotNull);
    }
  });

  testWidgets('the photo taken when the app was closed comes back', (
    tester,
  ) async {
    fakes.proofPicker.lost = (target, preparedPhoto());
    await tester.openApp(proof, fakes);
    expect(tester.byKey('photo-remove-new-1'), findsOne);
  });

  testWidgets('a check-in photo does not come here', (tester) async {
    fakes.proofPicker.lost = (id, preparedPhoto());
    await tester.openApp(proof, fakes);
    expect(tester.byKey('photo-remove-new-1'), findsNothing);
    expect(fakes.proofPicker.lost, isNotNull);
  });

  testWidgets('needs a photo, takes three at most', (tester) async {
    final l10n = await tester.openApp(proof, fakes);
    await tester.tapKey('penalty-send');
    expect(find.text(l10n.checkInPhotoRequired), findsOne);
    expect(fakes.penalties.calls, isEmpty);
    for (var i = 0; i < 3; i++) {
      await addPhoto(tester);
    }
    expect(tester.byKey('photo-add'), findsNothing);
    await tester.tapKey('photo-remove-new-2');
    await tester.tapKey('penalty-send');
    expect(fakes.penalties.calls, ['submitProof $id new-1,new-3']);
  });

  testWidgets('progress and cancel; photos stay', (tester) async {
    fakes.proofPhotos.autoUpload = false;
    final l10n = await tester.openApp(proof, fakes);
    await addPhoto(tester);
    await addPhoto(tester);
    await tester.tapKey('penalty-send');
    final uploads = fakes.proofPhotos.uploads;
    uploads.single.progressController.add(0.5);
    await tester.settle();
    expect(find.text(l10n.photoUploading(25)), findsOne);
    uploads.single.finish();
    await tester.settle();
    await tester.tapKey('upload-cancel');
    expect(uploads.last.cancelled, isTrue);
    expect(fakes.penalties.calls, isEmpty);
    expect(tester.byKey('photo-remove-new-1'), findsOne);
    fakes.proofPhotos.autoUpload = true;
    await tester.tapKey('penalty-send');
    expect(fakes.penalties.calls, ['submitProof $id new-1,new-3']);
  });

  testWidgets('a lost answer is followed by the same request', (tester) async {
    fakes.penalties.results.add(const Err(Failure.network()));
    final l10n = await tester.openApp(proof, fakes);
    await addPhoto(tester);
    await tester.tapKey('penalty-send');
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(tester.byKey('photo-remove-new-1'), findsOne);
    await tester.tapKey('penalty-send');
    expect(fakes.proofPhotos.uploads, hasLength(1));
    expect(fakes.penalties.calls, List.filled(2, 'submitProof $id new-1'));
    expect(find.text(l10n.penaltyProofSent), findsOne);
  });

  testWidgets('closes when the saved proof arrives after all', (tester) async {
    fakes.penalties.results.add(const Err(Failure.network()));
    final l10n = await tester.openApp(proof, fakes);
    await addPhoto(tester);
    await tester.tapKey('penalty-send');
    await goBack(tester);
    expect(find.text(l10n.checkInLeaveTitle), findsOne);
    fakes.penalties
        .single(id)
        .emit(
          penalty(
            status: PenaltyStatus.proofSubmitted,
            proofMediaIds: ['new-1'],
          ),
        );
    await tester.settle();
    expect(find.text(l10n.checkInLeaveTitle), findsNothing);
    expect(tester.byKey('penalty-proof'), findsNothing);
    expect(find.text(l10n.penaltyProofSent), findsOne);
    expect(fakes.analytics.events, ['penalty_proof_submitted']);
  });

  testWidgets('also when it arrives while another photo is chosen', (
    tester,
  ) async {
    fakes.penalties.results.add(const Err(Failure.network()));
    final l10n = await tester.openApp(proof, fakes);
    await addPhoto(tester);
    await tester.tapKey('penalty-send');
    final picker = fakes.proofPicker.pending = Completer();
    await addPhoto(tester);
    fakes.penalties
        .single(id)
        .emit(
          penalty(
            status: PenaltyStatus.proofSubmitted,
            proofMediaIds: ['new-1'],
          ),
        );
    await tester.settle();
    picker.complete();
    await tester.settle();
    expect(tester.byKey('penalty-proof'), findsNothing);
    expect(find.text(l10n.penaltyProofSent), findsOne);
    expect(fakes.analytics.events, ['penalty_proof_submitted']);
  });

  testWidgets('the saved proof may arrive before the answer', (tester) async {
    fakes.penalties.pending = Completer();
    fakes.penalties.results.add(const Err(Failure.network()));
    final l10n = await tester.openApp(proof, fakes);
    await addPhoto(tester);
    await tester.tapKey('penalty-send');
    fakes.penalties
        .single(id)
        .emit(
          penalty(
            status: PenaltyStatus.proofSubmitted,
            proofMediaIds: ['new-1'],
          ),
        );
    await tester.settle();
    // Still on its way: no other screen in between.
    expect(tester.byKey('penalty-send'), findsOne);
    fakes.penalties.pending!.complete();
    await tester.settle();
    expect(tester.byKey('penalty-proof'), findsNothing);
    expect(find.text(l10n.penaltyProofSent), findsOne);
  });

  testWidgets('photo-missing: another file name', (tester) async {
    fakes.penalties.results.add(
      const Err(Failure.checkIn(CheckInErrorCode.photoMissing)),
    );
    final l10n = await tester.openApp(proof, fakes);
    await addPhoto(tester);
    await tester.tapKey('penalty-send');
    expect(find.text(l10n.errorPhotoMissing), findsOne);
    await tester.tapKey('penalty-send');
    expect(fakes.proofPhotos.uploads.map((u) => u.path.split('/').last), [
      'new-1.jpg',
      'new-2.jpg',
    ]);
  });

  testWidgets('penalty-closed: said, and current again', (tester) async {
    fakes.penalties.results.add(
      const Err(Failure.checkIn(CheckInErrorCode.penaltyClosed)),
    );
    final l10n = await tester.openApp(proof, fakes);
    await addPhoto(tester);
    final before = fakes.penalties.watchedSingle.length;
    await tester.tapKey('penalty-send');
    expect(find.text(l10n.errorPenaltyClosed), findsOne);
    expect(fakes.penalties.watchedSingle.length, greaterThan(before));
    fakes.penalties.single(id).emit(penalty(status: PenaltyStatus.waived));
    await tester.settle();
    expect(find.text(l10n.errorPenaltyClosed), findsOne);
    expect(sendButton(tester).onPressed, isNull);
    expect(tester.byKey('photo-remove-new-1'), findsOne);
  });

  testWidgets('penalty-not-found: asked for again, and gone', (tester) async {
    fakes.penalties.results.add(
      const Err(Failure.checkIn(CheckInErrorCode.penaltyNotFound)),
    );
    final l10n = await tester.openApp(proof, fakes);
    await addPhoto(tester);
    final before = fakes.penalties.watchedSingle.length;
    await tester.tapKey('penalty-send');
    expect(find.text(l10n.errorPenaltyNotFound), findsOne);
    expect(fakes.penalties.watchedSingle.length, greaterThan(before));
    fakes.penalties.single(id).fail(const Failure.permission());
    await tester.settle();
    expect(find.text(l10n.errorPenaltyNotFound), findsWidgets);
    expect(tester.byKey('photo-add'), findsNothing);
  });

  testWidgets('leaving asks first only with unsent photos', (tester) async {
    final l10n = await tester.openApp('/challenges/c1/penalties', fakes);
    await tester.tapKey('penalty-proof-$id');
    await goBack(tester);
    expect(tester.byKey('penalty-proof'), findsNothing);
    await tester.tapKey('penalty-proof-$id');
    await addPhoto(tester);
    await goBack(tester);
    expect(find.text(l10n.checkInLeaveTitle), findsOne);
    await tester.tapKey('confirm-action');
    expect(tester.byKey('penalty-proof'), findsNothing);
  });

  testWidgets('signing out during the upload sends nothing', (tester) async {
    fakes.proofPhotos.autoUpload = false;
    final auth = FakeAuthRepository(initial: verifiedUser);
    await tester.openApp(proof, fakes, auth: auth);
    await addPhoto(tester);
    await tester.tapKey('penalty-send');
    auth.emit(null);
    await tester.settle();
    fakes.proofPhotos.uploads.single.finish();
    await tester.settle();
    expect(fakes.penalties.calls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['tr', 'en']) {
    testWidgets('fits at 200% text size ($language)', (tester) async {
      tester.useLargeText();
      fakes.penalties
          .single(id)
          .emit(penalty(socialText: 'Uzun bir görev metni ' * 9));
      fakes.penalties.results.add(const Err(Failure.network()));
      await tester.openApp(proof, fakes);
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      await tester.settle();
      expect(
        find.text(language == 'tr' ? 'Ceza kanıtı' : 'Penalty proof'),
        findsOne,
      );
      // Below a long task, where the list has not built it yet.
      await tester.scrollUntilVisible(
        tester.byKey('photo-add'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await addPhoto(tester);
      await tester.tapKey('penalty-send');
      expect(tester.takeException(), isNull);
    });
  }
}
