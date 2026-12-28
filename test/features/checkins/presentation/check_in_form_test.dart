import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';

import '../../../helpers/fake_check_ins.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/challenge_samples.dart';
import '../../challenges/presentation/challenge_app.dart';
import '../check_in_samples.dart';
import 'check_in_app.dart';

void main() {
  late Fakes fakes;
  setUp(() => fakes = runningFakes());

  const today = 'c1_u1_20270113';
  const add = '/challenges/c1/check-in';
  const edit = '/check-ins/$today/edit';

  Future<void> addPhoto(WidgetTester tester, {String source = 'camera'}) async {
    await tester.tapKey('photo-add');
    await tester.tapKey('photo-$source');
  }

  /// Presses the back button of the phone.
  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.settle();
  }

  FilledButton sendButton(WidgetTester tester) => tester.widget(
    find.descendant(
      of: tester.byKey('check-in-send'),
      matching: find.byType(FilledButton),
    ),
  );

  testWidgets('sends the photos and the note', (tester) async {
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await tester.tapKey('check-in-c1');
    expect(find.text(l10n.checkInFirstPhoto), findsOne);
    // Nothing is uploaded before it is sent (§11).
    await addPhoto(tester);
    await addPhoto(tester, source: 'gallery');
    expect(fakes.proofPhotos.uploads, isEmpty);
    expect(fakes.proofPicker.asked, const [
      (ProofSource.camera, today),
      (ProofSource.gallery, today),
    ]);
    await tester.enterText(tester.byKey('check-in-note'), '  5 km ');
    await tester.tapKey('check-in-send');
    expect(fakes.proofPhotos.uploads.map((u) => u.path), [
      'proofs/c1/u1/$today/new-1.jpg',
      'proofs/c1/u1/$today/new-2.jpg',
    ]);
    expect(fakes.checkIns.calls, ['submit c1 20270113 5 km new-1,new-2']);
    expect(find.text(l10n.checkInSent), findsOne);
    expect(tester.byKey('check-in-form'), findsNothing);
    expect(tester.byKey('challenge'), findsOne);
    final event = fakes.analytics.events.indexOf('checkin_submitted');
    expect(fakes.analytics.parameters[event], {
      'photo_count': 2,
      'has_note': 1,
      'source': 'mixed',
    });
  });

  testWidgets('says what is missing', (tester) async {
    fakes = runningFakes(
      activeChallenge(settings: sampleSettings.copyWith(noteRequired: true)),
    );
    final l10n = await tester.openApp(add, fakes);
    await tester.tapKey('check-in-send');
    expect(find.text(l10n.checkInPhotoRequired), findsOne);
    expect(find.text(l10n.errorNoteRequired), findsOne);
    expect(fakes.checkIns.calls, isEmpty);
  });

  testWidgets('three photos at most, and one can be taken out', (tester) async {
    await tester.openApp(add, fakes);
    for (var i = 0; i < 3; i++) {
      await addPhoto(tester);
    }
    expect(tester.byKey('photo-add'), findsNothing);
    await tester.tapKey('photo-remove-new-2');
    expect(tester.byKey('photo-add'), findsOne);
    await tester.tapKey('check-in-send');
    expect(fakes.checkIns.calls, ['submit c1 20270113 null new-1,new-3']);
  });

  testWidgets('camera only: opens the camera without asking', (tester) async {
    fakes = runningFakes(
      activeChallenge(settings: sampleSettings.copyWith(cameraOnly: true)),
    );
    await tester.openApp(add, fakes);
    await tester.tapKey('photo-add');
    expect(tester.byKey('photo-gallery'), findsNothing);
    expect(fakes.proofPicker.asked, const [(ProofSource.camera, today)]);
    expect(tester.byKey('photo-remove-new-1'), findsOne);
  });

  testWidgets('a photo that is being prepared, refused and backed out of', (
    tester,
  ) async {
    final pending = fakes.proofPicker.pending = Completer();
    final l10n = await tester.openApp(add, fakes);
    await addPhoto(tester);
    expect(tester.byKey('photo-preparing'), findsOne);
    expect(sendButton(tester).onPressed, isNull);
    fakes.proofPicker
      ..pending = null
      ..result = const Err(Failure.photoAccess());
    pending.complete();
    await tester.settle();
    expect(tester.byKey('photo-preparing'), findsNothing);
    expect(sendButton(tester).onPressed, isNotNull);
    expect(find.text(l10n.errorPhotoAccess), findsOne);
    fakes.proofPicker.result = const Success(null);
    await addPhoto(tester);
    expect(find.text(l10n.errorPhotoAccess), findsNothing);
    expect(find.text(l10n.checkInFirstPhoto), findsOne);
  });

  testWidgets('progress and cancel; stored photos are not sent again', (
    tester,
  ) async {
    fakes.proofPhotos.autoUpload = false;
    final l10n = await tester.openApp(add, fakes);
    await addPhoto(tester);
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    final uploads = fakes.proofPhotos.uploads;
    uploads.single.progressController.add(0.5);
    await tester.settle();
    expect(find.text(l10n.photoUploading(25)), findsOne);
    uploads.single.finish();
    await tester.settle();
    expect(find.text(l10n.photoUploading(50)), findsOne);
    await tester.tapKey('upload-cancel');
    expect(uploads.last.cancelled, isTrue);
    expect(fakes.checkIns.calls, isEmpty);
    // Nobody knows what became of the second one: it gets another name.
    fakes.proofPhotos.autoUpload = true;
    await tester.tapKey('check-in-send');
    expect(uploads.map((u) => u.path.split('/').last), [
      'new-1.jpg',
      'new-2.jpg',
      'new-3.jpg',
    ]);
    expect(fakes.checkIns.calls, ['submit c1 20270113 null new-1,new-3']);
  });

  testWidgets('a lost answer is followed by the same request', (tester) async {
    fakes.checkIns.failures.add(const Failure.network());
    final l10n = await tester.openApp(add, fakes);
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    expect(find.text(l10n.errorNetwork), findsOne);
    await tester.tapKey('check-in-send');
    expect(fakes.proofPhotos.uploads, hasLength(1));
    expect(
      fakes.checkIns.calls,
      List.filled(2, 'submit c1 20270113 null new-1'),
    );
  });

  group('saved, but the answer is lost (§11)', () {
    setUp(() => fakes.checkIns.failures.add(const Failure.network()));

    testWidgets('closes when the check-in arrives', (tester) async {
      final l10n = await tester.openApp('/challenges/c1', fakes);
      await tester.tapKey('check-in-c1');
      await addPhoto(tester);
      await tester.enterText(tester.byKey('check-in-note'), 'Bitti');
      await tester.tapKey('check-in-send');
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.checkIns.put([
        checkIn(mediaIds: ['new-1']),
      ]);
      await tester.settle();
      expect(tester.byKey('check-in-form'), findsNothing);
      expect(tester.byKey('challenge'), findsOne);
      expect(find.text(l10n.checkInSent), findsOne);
      expect(fakes.checkIns.calls, hasLength(1));
      expect(fakes.analytics.events, ['checkin_submitted']);
    });

    testWidgets('also when it arrives before the error', (tester) async {
      fakes.checkIns.pending = Completer();
      final l10n = await tester.openApp(add, fakes);
      await addPhoto(tester);
      await tester.enterText(tester.byKey('check-in-note'), 'Bitti');
      await tester.tapKey('check-in-send');
      fakes.checkIns.put([
        checkIn(mediaIds: ['new-1']),
      ]);
      await tester.pump();
      expect(tester.byKey('check-in-form'), findsOne);
      fakes.checkIns.pending!.complete();
      await tester.settle();
      expect(tester.byKey('check-in-form'), findsNothing);
      expect(tester.byKey('check-in'), findsOne);
      expect(find.text(l10n.checkInSent), findsOne);
    });

    testWidgets('extra proof', (tester) async {
      final asked = checkIn(status: CheckInStatus.needsMoreProof);
      fakes.checkIns.put([asked]);
      final l10n = await tester.openApp(edit, fakes);
      await addPhoto(tester);
      await tester.tapKey('check-in-send');
      expect(find.text(l10n.errorNetwork), findsOne);
      fakes.checkIns.put([
        asked.copyWith(
          status: CheckInStatus.pendingReview,
          mediaIds: [...asked.mediaIds, 'new-1'],
          revision: 'r2',
        ),
      ]);
      await tester.settle();
      expect(tester.byKey('check-in-form'), findsNothing);
      expect(find.text(l10n.checkInProofSent), findsOne);
    });

    testWidgets('extra proof that was taken out again is not sent', (
      tester,
    ) async {
      final asked = checkIn(status: CheckInStatus.needsMoreProof);
      fakes.checkIns.put([asked]);
      final l10n = await tester.openApp(edit, fakes);
      await addPhoto(tester);
      await tester.tapKey('check-in-send');
      await tester.tapKey('photo-remove-new-1');
      fakes.checkIns.put([asked.copyWith(revision: 'r2')]);
      await tester.settle();
      expect(tester.byKey('check-in-form'), findsOne);
      expect(find.text(l10n.checkInProofSent), findsNothing);
    });

    testWidgets('somebody else’s photos are no answer', (tester) async {
      final l10n = await tester.openApp(add, fakes);
      await addPhoto(tester);
      await tester.tapKey('check-in-send');
      fakes.checkIns.put([checkIn()]);
      await tester.settle();
      expect(tester.byKey('check-in-form'), findsOne);
      expect(find.text(l10n.errorAlreadySubmitted), findsOne);
    });

    testWidgets('a further edit builds on the saved one', (tester) async {
      fakes.checkIns.put([checkIn()]);
      final l10n = await tester.openApp(edit, fakes);
      await tester.enterText(tester.byKey('check-in-note'), 'Bir');
      await tester.tapKey('check-in-send');
      expect(find.text(l10n.errorNetwork), findsOne);
      await tester.enterText(tester.byKey('check-in-note'), 'İki');
      fakes.checkIns.put([checkIn(note: 'Bir', revision: 'r2')]);
      await tester.settle();
      expect(tester.byKey('check-in-form'), findsOne);
      await tester.tapKey('check-in-send');
      expect(fakes.checkIns.calls, [
        'edit $today r1 Bir photo-1',
        'edit $today r2 İki photo-1',
      ]);
    });

    testWidgets('a photo of the lost edit is not added twice', (tester) async {
      fakes.checkIns.put([checkIn()]);
      await tester.openApp(edit, fakes);
      await addPhoto(tester);
      await tester.tapKey('check-in-send');
      await tester.enterText(tester.byKey('check-in-note'), 'İki');
      fakes.checkIns.put([
        checkIn(mediaIds: ['photo-1', 'new-1'], revision: 'r2'),
      ]);
      await tester.settle();
      await tester.tapKey('check-in-send');
      expect(fakes.checkIns.calls.last, 'edit $today r2 İki photo-1,new-1');
      expect(fakes.checkIns.photos, everyElement(isA<SavedPhoto>()));
      expect(fakes.proofPhotos.uploads, hasLength(1));
    });

    testWidgets('failing again does not lose track of it', (tester) async {
      fakes.checkIns.failures.addAll([
        // The stream was late: the second one still named the old version.
        const Failure.checkIn(CheckInErrorCode.changed),
        const Failure.network(),
      ]);
      fakes.checkIns.put([checkIn()]);
      await tester.openApp(edit, fakes);
      await tester.enterText(tester.byKey('check-in-note'), 'Bir');
      await tester.tapKey('check-in-send');
      await tester.enterText(tester.byKey('check-in-note'), 'İki');
      await tester.tapKey('check-in-send');
      fakes.checkIns.put([checkIn(note: 'Bir', revision: 'r2')]);
      await tester.settle();
      await tester.tapKey('check-in-send');
      await tester.tapKey('check-in-send');
      expect(fakes.checkIns.calls, [
        'edit $today r1 Bir photo-1',
        'edit $today r1 İki photo-1',
        'edit $today r2 İki photo-1',
        'edit $today r2 İki photo-1',
      ]);
    });
  });

  testWidgets('sent while asking whether to leave: the form closes', (
    tester,
  ) async {
    fakes.proofPhotos.autoUpload = false;
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await tester.tapKey('check-in-c1');
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.text(l10n.checkInLeaveTitle), findsOne);
    fakes.proofPhotos.uploads.single.finish();
    await tester.settle();
    expect(find.text(l10n.checkInLeaveTitle), findsNothing);
    expect(tester.byKey('check-in-form'), findsNothing);
    expect(tester.byKey('challenge'), findsOne);
    expect(find.text(l10n.checkInSent), findsOne);
  });

  testWidgets('says why the first photo could not be added', (tester) async {
    fakes.proofPicker.result = const Err(Failure.validation());
    final l10n = await tester.openApp(add, fakes);
    await addPhoto(tester);
    expect(find.text(l10n.photoInvalid), findsOne);
    await tester.tapKey('check-in-send');
    expect(find.text(l10n.photoInvalid), findsOne);
    expect(find.text(l10n.genericError), findsNothing);
  });

  testWidgets('only the missing photo is uploaded again', (tester) async {
    fakes.checkIns.failures.add(
      const Failure.checkIn(CheckInErrorCode.photoMissing, mediaId: 'new-2'),
    );
    final l10n = await tester.openApp(add, fakes);
    await addPhoto(tester);
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    expect(find.text(l10n.errorPhotoMissing), findsOne);
    await tester.tapKey('check-in-send');
    expect(fakes.proofPhotos.uploads, hasLength(3));
    expect(fakes.checkIns.calls.last, 'submit c1 20270113 null new-1,new-3');
  });

  testWidgets('an upload that fails keeps everything', (tester) async {
    fakes.proofPhotos.uploadResults.add(const Err(Failure.network()));
    final l10n = await tester.openApp(add, fakes);
    await addPhoto(tester);
    await tester.enterText(tester.byKey('check-in-note'), 'Bitti');
    await tester.tapKey('check-in-send');
    expect(find.text(l10n.errorNetwork), findsOne);
    expect(fakes.checkIns.calls, isEmpty);
    await tester.tapKey('check-in-send');
    expect(fakes.checkIns.calls, ['submit c1 20270113 Bitti new-2']);
  });

  testWidgets('opens the check-in that is there already', (tester) async {
    fakes.checkIns
      ..failures.add(const Failure.checkIn(CheckInErrorCode.alreadySubmitted))
      ..live(today).emit(checkIn());
    await tester.openApp(add, fakes);
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    expect(tester.byKey('check-in'), findsOne);
  });

  testWidgets('leaving asks only if something would be lost', (tester) async {
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await tester.tapKey('check-in-c1');
    await goBack(tester);
    expect(tester.byKey('check-in-form'), findsNothing);
    await tester.tapKey('check-in-c1');
    await addPhoto(tester);
    await goBack(tester);
    expect(find.text(l10n.checkInLeaveTitle), findsOne);
    await tester.tap(find.text(l10n.cancel));
    await tester.settle();
    expect(tester.byKey('photo-remove-new-1'), findsOne);
    await goBack(tester);
    await tester.tapKey('confirm-action');
    expect(tester.byKey('check-in-form'), findsNothing);
    expect(tester.byKey('challenge'), findsOne);
  });

  testWidgets('leaving stops the upload', (tester) async {
    fakes.proofPhotos.autoUpload = false;
    await tester.openApp('/challenges/c1', fakes);
    await tester.tapKey('check-in-c1');
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    await goBack(tester);
    await tester.tapKey('confirm-action');
    expect(fakes.proofPhotos.uploads.single.cancelled, isTrue);
    expect(fakes.checkIns.calls, isEmpty);
    expect(tester.byKey('challenge'), findsOne);
  });

  testWidgets('cannot be left or sent twice while the server answers', (
    tester,
  ) async {
    fakes.checkIns.pending = Completer();
    final l10n = await tester.openApp('/challenges/c1', fakes);
    await tester.tapKey('check-in-c1');
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    expect(find.text(l10n.checkInSending), findsOne);
    await goBack(tester);
    expect(tester.byKey('check-in-form'), findsOne);
    expect(find.byType(AlertDialog), findsNothing);
    // The server shows it before it answers.
    fakes.checkIns.put([checkIn()]);
    await tester.settle();
    expect(find.text(l10n.errorAlreadySubmitted), findsNothing);
    fakes.checkIns.pending!.complete();
    await tester.settle();
    expect(fakes.checkIns.calls, hasLength(1));
    expect(tester.byKey('check-in-form'), findsNothing);
  });

  group('when nothing can be sent', () {
    Future<void> shows(
      WidgetTester tester,
      String Function(AppLocalizations l10n) text,
    ) async {
      final l10n = await tester.openApp(add, fakes);
      expect(find.text(text(l10n)), findsOne);
      expect(tester.byKey('check-in-send'), findsNothing);
    }

    testWidgets('too early', (tester) async {
      fakes = runningFakes(
        activeChallenge(
          settings: sampleSettings.copyWith(
            checkInWindow: const CheckInWindow(
              startMinute: 13 * 60,
              endMinute: 14 * 60,
            ),
          ),
        ),
      );
      await shows(tester, (l10n) => l10n.todayOpensAt('13:00'));
    });

    testWidgets('too late', (tester) async {
      fakes = runningFakes(
        activeChallenge(
          settings: sampleSettings.copyWith(
            checkInWindow: const CheckInWindow(
              startMinute: 7 * 60,
              endMinute: 8 * 60,
            ),
          ),
        ),
      );
      await shows(
        tester,
        (l10n) => l10n.checkInWindowIs(l10n.timeRange('07:00', '08:00')),
      );
    });

    testWidgets('after the last day', (tester) async {
      fakes.now = DateTime.utc(2027, 1, 20, 9);
      await shows(tester, (l10n) => l10n.errorChallengeNotActive);
    });

    testWidgets('there is one already', (tester) async {
      fakes.checkIns.put([checkIn()]);
      await shows(tester, (l10n) => l10n.errorAlreadySubmitted);
    });
  });

  testWidgets('the day changes while it is written: nothing is lost', (
    tester,
  ) async {
    final l10n = await tester.openApp(add, fakes);
    await addPhoto(tester);
    // Half past midnight, before the window opens.
    fakes.now = DateTime.utc(2027, 1, 13, 21, 30);
    await tester.pump(const Duration(minutes: 1));
    await tester.settle();
    expect(tester.byKey('photo-remove-new-1'), findsOne);
    expect(find.text(l10n.errorDayChanged), findsOne);
    fakes.now = DateTime.utc(2027, 1, 14, 9);
    await tester.pump(const Duration(minutes: 1));
    await tester.tapKey('check-in-send');
    expect(
      fakes.proofPhotos.uploads.single.path,
      'proofs/c1/u1/c1_u1_20270114/new-1.jpg',
    );
    expect(fakes.checkIns.calls, ['submit c1 20270114 null new-1']);
  });

  testWidgets('files of yesterday are not used for today', (tester) async {
    fakes.checkIns.failures.add(
      const Failure.checkIn(CheckInErrorCode.dayChanged),
    );
    final l10n = await tester.openApp(add, fakes);
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    expect(find.text(l10n.errorDayChanged), findsOne);
    fakes.now = DateTime.utc(2027, 1, 14, 9);
    await tester.pump(const Duration(minutes: 1));
    await tester.tapKey('check-in-send');
    expect(
      fakes.proofPhotos.uploads.last.path,
      'proofs/c1/u1/c1_u1_20270114/new-2.jpg',
    );
    expect(fakes.checkIns.calls.last, 'submit c1 20270114 null new-2');
  });

  testWidgets('the photo from before Android closed the app', (tester) async {
    fakes.proofPicker.lost = (today, preparedPhoto());
    await tester.openApp(add, fakes);
    expect(tester.byKey('photo-remove-new-1'), findsOne);
  });

  testWidgets('nothing is sent before a lost photo is ready', (tester) async {
    fakes.proofPicker
      ..lost = (today, preparedPhoto())
      ..lostPending = Completer();
    fakes.checkIns.put([checkIn()]);
    await tester.openApp('/home', fakes);
    goTo(tester, edit);
    // The placeholder never stops moving.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.byKey('photo-preparing'), findsOne);
    expect(sendButton(tester).onPressed, isNull);
    fakes.proofPicker.lostPending!.complete();
    await tester.settle();
    expect(tester.byKey('photo-preparing'), findsNothing);
    await tester.tapKey('check-in-send');
    expect(fakes.checkIns.calls, ['edit $today r1 Bitti photo-1,new-1']);
  });

  testWidgets('a lost photo of another check-in stays away', (tester) async {
    fakes.proofPicker.lost = ('c2_u1_20270113', preparedPhoto());
    await tester.openApp(add, fakes);
    expect(tester.byKey('photo-remove-new-1'), findsNothing);
    expect(fakes.proofPicker.lost, isNotNull);
  });

  testWidgets('editing keeps, removes and adds', (tester) async {
    fakes.checkIns.put([
      checkIn(mediaIds: ['photo-1', 'photo-2']),
    ]);
    final l10n = await tester.openApp('/check-ins/$today', fakes);
    await tester.tapKey('check-in-edit');
    expect(find.text('Bitti'), findsWidgets);
    await tester.tapKey('photo-remove-photo-1');
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    expect(fakes.proofPhotos.uploads, hasLength(1));
    expect(fakes.checkIns.calls, ['edit $today r1 Bitti photo-2,new-1']);
    expect(find.text(l10n.checkInEdited), findsOne);
    expect(tester.byKey('check-in'), findsOne);
    expect(fakes.analytics.events, contains('checkin_edited'));
  });

  testWidgets('an edit is based on the version it was opened with', (
    tester,
  ) async {
    fakes.checkIns.put([checkIn()]);
    await tester.openApp(edit, fakes);
    await tester.enterText(tester.byKey('check-in-note'), 'Yeni');
    fakes.checkIns.put([checkIn(revision: 'r2', note: 'Başka')]);
    await tester.settle();
    expect(find.text('Yeni'), findsOne);
    await tester.tapKey('check-in-send');
    expect(fakes.checkIns.calls, ['edit $today r1 Yeni photo-1']);
  });

  testWidgets('comments and reactions do not disturb an edit', (tester) async {
    fakes.checkIns.put([checkIn()]);
    final l10n = await tester.openApp(edit, fakes);
    await tester.enterText(tester.byKey('check-in-note'), 'Yeni');
    await addPhoto(tester);
    fakes.checkIns.put([
      checkIn().copyWith(reactions: {'u2': Reaction.fire}, commentCount: 1),
    ]);
    await tester.settle();
    expect(tester.byKey('check-in-form'), findsOne);
    expect(find.text('Yeni'), findsOne);
    expect(find.text(l10n.errorCheckInChanged), findsNothing);
    await tester.tapKey('check-in-send');
    expect(fakes.checkIns.calls, ['edit $today r1 Yeni photo-1,new-1']);
  });

  testWidgets('decided while it is edited', (tester) async {
    fakes.checkIns.put([checkIn()]);
    final l10n = await tester.openApp(edit, fakes);
    await tester.enterText(tester.byKey('check-in-note'), 'Yeni');
    fakes.checkIns.put([
      checkIn(status: CheckInStatus.approved, left: null, lastReviewId: 'x'),
    ]);
    await tester.settle();
    expect(find.text(l10n.errorCheckInClosed), findsOne);
    expect(find.text('Yeni'), findsOne);
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('extra proof only adds photos, also for an earlier day', (
    tester,
  ) async {
    final asked = checkIn(
      day: activeDay.addDays(-1),
      status: CheckInStatus.needsMoreProof,
      extraProofUsed: true,
      lastReviewId: 'x',
    );
    fakes.checkIns.put([asked]);
    final l10n = await tester.openApp('/check-ins/${asked.id}/edit', fakes);
    expect(find.text(l10n.checkInAddProof), findsOne);
    expect(tester.byKey('check-in-note'), findsNothing);
    expect(tester.byKey('photo-remove-photo-1'), findsNothing);
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    expect(
      fakes.proofPhotos.uploads.single.path,
      'proofs/c1/u1/${asked.id}/new-1.jpg',
    );
    expect(fakes.checkIns.calls, ['addProof ${asked.id} new-1']);
    expect(fakes.analytics.events, contains('extra_proof_submitted'));
  });

  testWidgets('loading, an error with retry, and no access', (tester) async {
    final l10n = await tester.openApp(edit, fakes);
    expect(find.byType(Skeleton), findsWidgets);
    fakes.checkIns.live(today).fail(const Failure.network());
    await tester.settle();
    expect(find.text(l10n.errorNetwork), findsOne);
    fakes.checkIns.live(today).emit(checkIn());
    await tester.tap(find.text(l10n.retry));
    await tester.settle();
    expect(tester.byKey('check-in-send'), findsOne);
    fakes.checkIns.live('other').fail(const Failure.permission());
    goTo(tester, '/check-ins/other/edit');
    await tester.settle();
    expect(find.text(l10n.checkInGone), findsOne);
  });

  testWidgets('fits at 200% text size', (tester) async {
    tester.useLargeText();
    fakes.checkIns.failures.add(const Failure.network());
    await tester.openApp(add, fakes);
    await addPhoto(tester);
    await tester.tapKey('check-in-send');
    expect(tester.takeException(), isNull);
  });
}
