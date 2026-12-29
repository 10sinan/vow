import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/moderation_error_code.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/data/datasources/admin_functions_data_source.dart';
import 'package:vow/features/admin/data/datasources/moderation_firestore_data_source.dart';
import 'package:vow/features/admin/data/repositories/moderation_repository_impl.dart';
import 'package:vow/features/admin/data/repositories/role_repository_impl.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/repositories/moderation_repository.dart';
import 'package:vow/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../admin_samples.dart';

class _MockFunctions extends Mock implements AdminFunctionsDataSource;

class _MockAuth extends Mock implements FirebaseAuthDataSource;

void main() {
  late FakeFirebaseFirestore firestore;
  late _MockFunctions functions;
  late ModerationRepositoryImpl repo;

  setUp(() {
    registerFallbackValue(<String, Object?>{});
    firestore = FakeFirebaseFirestore();
    functions = _MockFunctions();
    repo = ModerationRepositoryImpl(
      ModerationFirestoreDataSource(firestore),
      functions,
    );
    when(() => functions.call(any(), any())).thenAnswer((_) async => {});
  });

  Timestamp at(int minutes) =>
      Timestamp.fromDate(reportedAt.add(Duration(minutes: minutes)));

  Future<void> seedReport(
    String id, {
    int minutes = 0,
    String status = 'open',
    String type = 'comment',
    String targetId = 'k1',
  }) => firestore.doc('reports/$id').set({
    'reporterId': 'u9',
    'targetType': type,
    'targetId': targetId,
    'reason': 'Hakaret',
    'status': status,
    'createdAt': at(minutes),
    'updatedAt': at(minutes),
  });

  group('reports', () {
    test('the queue: open ones, the oldest first, a page at a time', () async {
      await seedReport('late', minutes: 2);
      await seedReport('early');
      await seedReport('closed', minutes: -5, status: 'resolved');
      final page = await repo.watchReports(limit: 1).first;
      expect(page.items.map((r) => r.id), ['early']);
      expect(page.hasMore, isTrue);
      final all = await repo.watchReports(limit: 2).first;
      expect(all.items.map((r) => r.id), ['early', 'late']);
      expect(all.hasMore, isFalse);
      expect(all.items.first.targetType, ReportTargetType.comment);
      expect(all.items.first.createdAt.isAtSameMomentAs(reportedAt), isTrue);
    });

    test('one, also once it is closed', () async {
      await seedReport('r1', status: 'dismissed');
      expect((await repo.watchReport('r1').first).isOpen, isFalse);
      await expectLater(
        repo.watchReport('nope').first,
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('the open ones about the same thing', () async {
      await seedReport('r1');
      await seedReport('r2', minutes: 1);
      await seedReport('other', targetId: 'k2');
      await seedReport('user', type: 'user');
      await seedReport('closed', status: 'resolved');
      final same = await repo
          .watchOpenReportsOf(ReportTargetType.comment, 'k1')
          .first;
      expect(same.map((r) => r.id).toSet(), {'r1', 'r2'});
    });
  });

  test('counts', () async {
    await seedReport('r1');
    await seedReport('r2', status: 'resolved');
    for (final (id, status) in [
      ('a', 'active'),
      ('b', 'suspended'),
      ('c', 'banned'),
      ('d', 'banned'),
    ]) {
      await firestore.doc('users/$id').set({'status': status});
    }
    await firestore.doc('challenges/c1').set({'status': 'active'});
    Future<int> count(AdminCount what) async =>
        (await repo.count(what) as Success<int>).value;
    expect(await count(AdminCount.openReports), 1);
    expect(await count(AdminCount.suspendedUsers), 1);
    expect(await count(AdminCount.bannedUsers), 2);
    expect(await count(AdminCount.activeChallenges), 1);
  });

  group('comments', () {
    Future<void> seedComment(
      String id, {
      required String status,
      int minutes = 0,
      String authorId = 'u2',
      String checkInId = 'c1_u1_20270112',
    }) => firestore.doc('comments/$id').set({
      'challengeId': 'c1',
      'checkInId': checkInId,
      'authorId': authorId,
      'text': 'Metin $id',
      'status': status,
      'createdAt': at(minutes),
    });

    test('by ID, whatever its status', () async {
      await seedComment('k1', status: 'deleted');
      final comment = await repo.watchComment('k1').first;
      expect(
        (comment.status, comment.text),
        (CommentStatus.deleted, 'Metin k1'),
      );
      await expectLater(
        repo.watchComment('nope').first,
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('hidden ones say whether their check-in is still the same', () async {
      await firestore.doc('dailyCheckIns/c1_u1_20270112').set({
        'createdAt': at(-10),
      });
      await seedComment('old', status: 'hidden');
      await seedComment('new', status: 'hidden', minutes: 5);
      await seedComment('gone', status: 'hidden', minutes: 1, checkInId: 'x');
      await seedComment('shown', status: 'visible');
      await seedComment('theirs', status: 'hidden', authorId: 'u3');
      final hidden = await repo.watchHiddenComments('u2').first;
      expect(hidden.map((c) => c.id), ['new', 'gone', 'old']);
      expect(hidden[1].checkInCreatedAt, isNull);
      expect(
        hidden[0].checkInCreatedAt!.isAtSameMomentAs(at(-10).toDate()),
        isTrue,
      );
      final one = await repo.watchComment('old').first;
      expect(one.checkInCreatedAt, hidden[0].checkInCreatedAt);
    });
  });

  test('when each photo was added', () async {
    await firestore.doc('proofMedia/m1').set({
      'challengeId': 'c1',
      'checkInId': 'x1',
      'createdAt': at(1),
    });
    await firestore.doc('proofMedia/m2').set({
      'challengeId': 'c1',
      'checkInId': 'x2',
      'createdAt': at(2),
    });
    final times = await repo.watchPhotoTimes('c1', 'x1').first;
    expect(times.keys, ['m1']);
    expect(times['m1']!.isAtSameMomentAs(at(1).toDate()), isTrue);
  });

  test('the history of an account, newest first; cleared reasons', () async {
    Future<void> seed(String id, Map<String, Object?> data) =>
        firestore.doc('moderationActions/$id').set({
          'adminId': 'root',
          'subjectId': 'u2',
          'targetType': 'user',
          'targetId': 'u2',
          'content': 'none',
          'account': 'none',
          'days': null,
          'reason': null,
          'reportCount': 0,
          ...data,
        });
    await seed('a1', {
      'account': 'suspend',
      'days': 7,
      'reason': 'Hakaret',
      'createdAt': at(0),
    });
    await seed('a2', {'account': 'grant_admin', 'createdAt': at(3)});
    await seed('a3', {
      'content': 'remove',
      'targetType': 'comment',
      'createdAt': at(1),
    });
    await seed('a4', {'subjectId': 'u3', 'createdAt': at(1)});
    final history = await repo.watchHistory('u2', limit: 10).first;
    expect(history.map((a) => a.id), ['a2', 'a3', 'a1']);
    expect(history.first.account, AccountAction.grantAdmin);
    expect(history[1].content, ContentAction.remove);
    expect((history.last.days, history.last.reason), (7, 'Hakaret'));
    expect(await repo.watchHistory('u2', limit: 1).first, hasLength(1));
  });

  group('moderate', () {
    Map<String, Object?> sent() =>
        verify(() => functions.call('moderate', captureAny())).captured.single
            as Map<String, Object?>;

    test('sends the decision', () async {
      await repo.moderate(
        ModerationRequest(
          actionId: 'a1',
          targetType: ReportTargetType.checkin,
          targetId: 'c1_u2_20270113',
          decision: const ModerationDecision(
            content: ContentAction.remove,
            account: AccountAction.suspend,
            length: SuspensionLength.week,
            reason: '  Uygunsuz fotoğraf ',
          ),
          revision: 'r1',
          reportsUntil: reportedAt,
        ),
      );
      expect(sent(), {
        'actionId': 'a1',
        'targetType': 'checkin',
        'targetId': 'c1_u2_20270113',
        'content': 'remove',
        'account': 'suspend',
        'days': 7,
        'reason': 'Uygunsuz fotoğraf',
        'revision': 'r1',
        'reportsUntil': reportedAt.millisecondsSinceEpoch,
      });
    });

    test('days only for a suspension, no reason for closing', () async {
      await repo.moderate(
        ModerationRequest(
          actionId: 'a1',
          targetType: ReportTargetType.user,
          targetId: 'u2',
          decision: const ModerationDecision(reason: 'yarım'),
          reportsUntil: reportedAt,
        ),
      );
      final input = sent();
      expect((input['days'], input['reason']), (null, null));
      expect((input['content'], input['account']), ('none', 'none'));
    });

    test('names what went wrong', () async {
      Future<Failure> failing(FirebaseFunctionsException e) async {
        when(() => functions.call(any(), any())).thenThrow(e);
        final result = await repo.moderate(
          const ModerationRequest(
            actionId: 'a1',
            targetType: ReportTargetType.user,
            targetId: 'u2',
            decision: ModerationDecision(),
          ),
        );
        return (result as Err<void>).failure;
      }

      for (final code in ModerationErrorCode.values) {
        final failure = await failing(
          FirebaseFunctionsException(message: code.wire, code: 'aborted'),
        );
        expect(failure, isA<ModerationFailure>());
        expect((failure as ModerationFailure).code, code);
      }
      final invalid = await failing(
        FirebaseFunctionsException(
          message: 'invalid-content',
          code: 'invalid-argument',
          details: const {'field': 'reason'},
        ),
      );
      expect((invalid as ModerationFailure).field, 'reason');
      expect(
        await failing(
          FirebaseFunctionsException(message: 'x', code: 'unavailable'),
        ),
        isA<NetworkFailure>(),
      );
      // Blocked, or signed out: not a decision about this one.
      expect(
        await failing(
          FirebaseFunctionsException(
            message: 'account-blocked',
            code: 'permission-denied',
          ),
        ),
        isA<PermissionFailure>(),
      );
    });

    test('every call has an ID of its own', () {
      expect(repo.newActionId(), isNot(repo.newActionId()));
    });
  });

  group('roles', () {
    late _MockAuth auth;
    late RoleRepositoryImpl roles;
    setUp(() {
      auth = _MockAuth();
      roles = RoleRepositoryImpl(auth, functions);
    });

    /// [claims]: what the token says before and after it is renewed.
    void token({required bool cached, bool renewed = false}) {
      when(() => auth.hasAdminClaim(refresh: false))
          .thenAnswer((_) async => cached);
      when(() => auth.hasAdminClaim(refresh: true))
          .thenAnswer((_) async => renewed);
    }

    test('a token that says so is left alone', () async {
      token(cached: true);
      expect((await roles.prepareAccess()).isSuccess, isTrue);
      verifyNever(() => auth.hasAdminClaim(refresh: true));
    });

    test('one from before the role is renewed once', () async {
      token(cached: false, renewed: true);
      expect((await roles.prepareAccess()).isSuccess, isTrue);
      verify(() => auth.hasAdminClaim(refresh: true)).called(1);
    });

    test('still without: no permission', () async {
      token(cached: false);
      final result = await roles.prepareAccess();
      expect((result as Err<void>).failure, isA<PermissionFailure>());
    });

    test('gives and takes the role', () async {
      await roles.setAdmin('u2', isAdmin: true, actionId: 'a1');
      await roles.setAdmin('u2', isAdmin: false, actionId: 'a2');
      expect(
        verify(() => functions.call('setUserRole', captureAny())).captured,
        [
          {'userId': 'u2', 'role': 'admin', 'actionId': 'a1'},
          {'userId': 'u2', 'role': 'user', 'actionId': 'a2'},
        ],
      );
    });
  });
}
