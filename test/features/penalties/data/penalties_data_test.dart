import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/penalties/data/datasources/penalty_firestore_data_source.dart';
import 'package:vow/features/penalties/data/datasources/penalty_functions_data_source.dart';
import 'package:vow/features/penalties/data/repositories/penalty_repository_impl.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

import '../../../helpers/fake_check_ins.dart';

class _MockFunctions extends Mock implements PenaltyFunctionsDataSource;

void main() {
  late FakeFirebaseFirestore firestore;
  late _MockFunctions functions;
  late PenaltyRepositoryImpl penalties;

  setUp(() {
    registerFallbackValue(<String, Object?>{});
    firestore = FakeFirebaseFirestore();
    functions = _MockFunctions();
    penalties = PenaltyRepositoryImpl(
      PenaltyFirestoreDataSource(firestore),
      functions,
    );
    when(() => functions.call(any(), any())).thenAnswer((_) async => {});
  });

  Map<String, Object?> sent(String name) =>
      verify(() => functions.call(name, captureAny())).captured.single
          as Map<String, Object?>;

  test('the penalties of one challenge', () async {
    final at = DateTime.utc(2027, 1, 13);
    await firestore.doc('penalties/c1_u1_20270112').set({
      'challengeId': 'c1',
      'userId': 'u1',
      'checkInId': 'c1_u1_20270112',
      'reason': 'rejected',
      'type': 'both',
      'points': 5,
      'socialText': 'Kahve ısmarla',
      'status': 'proof_submitted',
      'proofMediaIds': ['m1'],
      'resolvedBy': null,
      'resolvedAt': null,
      'waiveReason': null,
      'createdAt': Timestamp.fromDate(at),
      'updatedAt': Timestamp.fromDate(at),
    });
    await firestore.doc('penalties/c2_u1_20270112').set({
      'challengeId': 'c2',
      'userId': 'u1',
      'checkInId': 'c2_u1_20270112',
      'reason': 'missed',
      'type': 'points',
      'points': 5,
      'socialText': null,
      'status': 'applied',
      'proofMediaIds': <String>[],
    });
    final p = (await penalties.watch('c1').first).single;
    expect(p.id, 'c1_u1_20270112');
    expect(p.reason, PenaltyReason.rejected);
    expect(p.type, PenaltyType.both);
    expect(p.status, PenaltyStatus.proofSubmitted);
    expect((p.points, p.socialText), (5, 'Kahve ısmarla'));
    expect(p.proofMediaIds, ['m1']);
    expect(p.createdAt?.isAtSameMomentAs(at), isTrue);
  });

  test('one penalty, by its ID', () async {
    await firestore.doc('penalties/c1_u1_20270112').set({
      'challengeId': 'c1',
      'userId': 'u1',
      'checkInId': 'c1_u1_20270112',
      'reason': 'missed',
      'type': 'social',
      'points': 0,
      'status': 'pending',
    });
    final p = await penalties.watchOne('c1_u1_20270112').first;
    expect((p.id, p.status), ('c1_u1_20270112', PenaltyStatus.pending));
    await expectLater(
      penalties.watchOne('c1_u1_20270113').first,
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('sending proof', () async {
    final photo = NewPhoto('m1', preparedPhoto());
    final result = await penalties.submitProof('p1', [photo]);
    expect(result, isA<Success<void>>());
    expect(sent('submitPenaltyProof'), {
      'penaltyId': 'p1',
      'photos': [
        {'mediaId': 'm1', 'width': 1, 'height': 1, 'source': 'camera'},
      ],
    });
  });

  test('completing and waiving', () async {
    await penalties.complete('p1');
    expect(sent('resolvePenalty'), {'penaltyId': 'p1', 'decision': 'complete'});
    await penalties.waive('p1', 'Hastaydı, raporu var');
    expect(sent('resolvePenalty'), {
      'penaltyId': 'p1',
      'decision': 'waive',
      'reason': 'Hastaydı, raporu var',
    });
  });

  for (final code in [
    CheckInErrorCode.penaltyNotFound,
    CheckInErrorCode.penaltyClosed,
  ]) {
    test('the server says ${code.wire}', () async {
      when(() => functions.call(any(), any())).thenThrow(
        FirebaseFunctionsException(
          code: 'failed-precondition',
          message: code.wire,
        ),
      );
      final result = await penalties.complete('p1');
      final failure = (result as Err<void>).failure;
      expect((failure as CheckInFailure).code, code);
    });
  }
}
