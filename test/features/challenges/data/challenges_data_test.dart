import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/callable_failure_mapper.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/firebase/plain_json.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/challenges/data/datasources/challenge_firestore_data_source.dart';
import 'package:vow/features/challenges/data/datasources/challenge_functions_data_source.dart';
import 'package:vow/features/challenges/data/repositories/challenge_repository_impl.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';

import '../challenge_samples.dart';

class _MockFunctions extends Mock implements ChallengeFunctionsDataSource;

class _MockStore extends Mock implements ChallengeFirestoreDataSource;

FirebaseFunctionsException _error(
  String code,
  String message, [
  Object? details,
]) =>
    FirebaseFunctionsException(code: code, message: message, details: details);

void main() {
  late FakeFirebaseFirestore firestore;
  late _MockFunctions functions;
  late ChallengeRepositoryImpl repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    functions = _MockFunctions();
    repo = ChallengeRepositoryImpl(
      ChallengeFirestoreDataSource(firestore),
      functions,
    );
    registerFallbackValue(<String, Object?>{});
    registerFallbackValue(sampleSettings);
  });

  Future<Map<String, dynamic>?> stored([String id = 'c1']) async =>
      (await firestore.doc('challenges/$id').get()).data();
  void answer(Object result) =>
      when(() => functions.call(any(), any()))
          .thenAnswer((_) async => plainObject(result));
  void fail(Object error) =>
      when(() => functions.call(any(), any())).thenThrow(error);
  Map<String, Object?> sent(String name) =>
      verify(() => functions.call(name, captureAny())).captured.single
          as Map<String, Object?>;
  T value<T>(Result<T> result) => (result as Success<T>).value;
  Failure failure(Result<Object?> result) => (result as Err).failure;

  final draftSettings = ChallengeSettings(
    title: ' Morning run ',
    categoryId: 'fitness',
    rules: 'Show the app',
    moderatorId: 'mert',
    allowModeratorAsPlayer: true,
    firstDay: CalendarDay(2027, 9, 5),
    lastDay: CalendarDay(2027, 9, 11),
    timezone: 'America/Santiago',
    frequency: const Frequency(timesPerWeek: 3),
    noteRequired: true,
    penaltyRule: const PenaltyRule(
      type: PenaltyType.social,
      points: 7,
      socialText: ' Coffee ',
    ),
  );
  final fitnessCategory = categories.first;

  group('drafts', () {
    Future<Result<bool>> save([ChallengeSettings? settings]) => repo.saveDraft(
      'c1',
      ownerId: 'olivia',
      settings: settings ?? draftSettings,
      category: fitnessCategory,
    );

    // rules-tests writes the same file through the real rules.
    test('writes exactly the fields of the shared fixture', () async {
      expect(value(await save()), isTrue);
      final data = (await stored())!;
      expect(data.remove('createdAt'), isA<Timestamp>());
      expect(data.remove('updatedAt'), isA<Timestamp>());
      final plain = data.map(
        (key, value) => MapEntry(
          key,
          value is Timestamp ? value.toDate().toUtc().toIso8601String() : value,
        ),
      );
      final fixture = File('test/fixtures/challenge_draft.json');
      expect(plain, jsonDecode(fixture.readAsStringSync()));
    });

    test('saving again updates it and keeps createdAt', () async {
      await save();
      final created = Timestamp(1, 0);
      await firestore.doc('challenges/c1').update({'createdAt': created});
      await save(draftSettings.copyWith(title: 'Other'));
      final data = (await stored())!;
      expect((data['title'], data['createdAt']), ('Other', created));
      expect(data['status'], 'draft');
    });

    test('without a category the stored copy stays', () async {
      await save();
      await repo.saveDraft('c1', ownerId: 'olivia', settings: draftSettings);
      expect((await stored())!['categorySnapshot'], isNotNull);
    });

    test('does not touch what an earlier attempt published (§11)', () async {
      await firestore.doc('challenges/c1').set({'status': 'pending'});
      expect(value(await save()), isFalse);
      expect(await stored(), {'status': 'pending'});
    });

    test('refuses a challenge that is over', () async {
      await firestore.doc('challenges/c1').set({'status': 'cancelled'});
      expect(
        failure(await save()),
        const Failure.challenge(ChallengeErrorCode.notOpen),
      );
    });

    test('a denied write means that something changed meanwhile', () async {
      final store = _MockStore();
      when(
        () => store.saveDraft(
          any(),
          ownerId: any(named: 'ownerId'),
          settings: any(named: 'settings'),
          category: any(named: 'category'),
        ),
      ).thenThrow(
        FirebaseException(plugin: 'firestore', code: 'permission-denied'),
      );
      final result = await ChallengeRepositoryImpl(
        store,
        functions,
      ).saveDraft('c1', ownerId: 'u1', settings: draftSettings);
      expect(failure(result), const Failure.conflict());
    });

    test('cancel writes the status and nothing else, again is fine', () async {
      await save();
      final before = (await stored())!;
      expect((await repo.cancel('c1')).isSuccess, isTrue);
      final after = (await stored())!;
      expect(after['status'], 'cancelled');
      expect(
        {...after}..removeWhere((k, _) => k == 'status' || k == 'updatedAt'),
        {...before}..removeWhere((k, _) => k == 'status' || k == 'updatedAt'),
      );
      expect((await repo.cancel('c1')).isSuccess, isTrue);
      await firestore.doc('challenges/c1').update({'status': 'active'});
      expect(
        failure(await repo.cancel('c1')),
        const Failure.challenge(ChallengeErrorCode.notOpen),
      );
    });
  });

  group('reading', () {
    Future<void> seed(String id, Map<String, Object?> change) async {
      final fixture = jsonDecode(
        File('test/fixtures/challenge_draft.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      Timestamp at(String key) =>
          Timestamp.fromDate(DateTime.parse(fixture[key] as String));
      await firestore.doc('challenges/$id').set({
        ...fixture,
        'startDate': at('startDate'),
        'endDate': at('endDate'),
        'updatedAt': Timestamp(1, 0),
        ...change,
      });
    }

    List<String> ids(List<Challenge> list) => [for (final c in list) c.id];

    test('lists: mine only, by status, in order', () async {
      Timestamp day(int d) => Timestamp.fromDate(DateTime.utc(2027, 9, d));
      const mine = ['mod', 'u1'];
      await seed('late', {
        'status': 'active',
        'memberIds': mine,
        'startDate': day(6),
      });
      await seed('early', {
        'status': 'pending',
        'memberIds': mine,
        'startDate': day(5),
      });
      await seed('frozen', {
        'status': 'frozen',
        'memberIds': mine,
        'startDate': day(7),
      });
      await seed('other', {
        'status': 'active',
        'memberIds': ['x'],
      });
      await seed('done', {
        'status': 'completed',
        'memberIds': mine,
        'endDate': day(20),
      });
      await seed('off', {
        'status': 'cancelled',
        'memberIds': mine,
        'endDate': day(25),
        'cancelReason': 'not_enough_players',
      });
      await seed('draft1', {'ownerId': 'u1'});
      await seed('draft2', {'ownerId': 'u1', 'updatedAt': Timestamp(2, 0)});
      await seed('draft3', {'ownerId': 'x'});

      expect(ids(await repo.watchCurrent('u1').first), [
        'early',
        'late',
        'frozen',
      ]);
      expect(ids(await repo.watchDrafts('u1').first), ['draft2', 'draft1']);
      final page = value(await repo.finished('u1'));
      expect(ids(page.items), ['off', 'done']);
      expect(page.items.first.cancelReason, CancelReason.notEnoughPlayers);
      expect(page.next, isNull);
    });

    test('finished challenges come in pages', () async {
      for (var i = 0; i < 25; i++) {
        await seed('c$i', {
          'status': 'completed',
          'memberIds': ['u1'],
          'endDate': Timestamp(1000 - i, 0),
        });
      }
      final first = value(await repo.finished('u1'));
      expect(first.items, hasLength(20));
      final second = value(await repo.finished('u1', after: first.next));
      expect(ids(second.items), ['c20', 'c21', 'c22', 'c23', 'c24']);
      expect(second.next, isNull);
    });

    test('a challenge keeps its settings through a round trip', () async {
      await repo.saveDraft(
        'c1',
        ownerId: 'olivia',
        settings: draftSettings,
        category: fitnessCategory,
      );
      // The fake does not report writes of a transaction to listeners.
      await firestore.doc('challenges/c1').set((await stored())!);
      final c = await repo.watchChallenge('c1').first;
      expect(c.settings, draftSettings.normalized());
      expect(c.category, fitnessCategory.snapshot);
      expect((c.memberIds.length, c.inviteCode, c.termsVersion), (0, null, 1));
    });

    test('a zone the app does not know is no reason to crash', () async {
      await seed('c1', {'timezone': 'Mars/Base'});
      expect((await repo.watchChallenge('c1').first).settings.schedule.days, 7);
    });

    test('a missing challenge', () {
      expect(
        repo.watchChallenge('ghost').first,
        throwsA(const Failure.notFound()),
      );
    });

    test('what the server counts', () async {
      await firestore.doc('challengeParticipants/c1_u2').set({
        'challengeId': 'c1',
        'userId': 'u2',
        'role': 'player',
        'status': 'active',
        'score': -4,
        'currentStreak': 1,
        'longestStreak': 2,
        'approvedCount': 3,
        'rejectedCount': 4,
        'missedCount': 5,
        'penaltyCount': 6,
        'perfectBonus': 0,
        'rank': 2,
        'closedThrough': '20270112',
      });
      final p = (await repo.watchParticipants('c1').first).single;
      expect(
        (
          p.score,
          p.currentStreak,
          p.longestStreak,
          p.approvedCount,
          p.rejectedCount,
          p.missedCount,
          p.penaltyCount,
          p.rank,
        ),
        (-4, 1, 2, 3, 4, 5, 6, 2),
      );
    });

    test('the winners, once it is completed', () async {
      await seed('c1', {});
      expect((await repo.watchChallenge('c1').first).winnerIds, isEmpty);
      await seed('c2', {
        'status': 'completed',
        'winnerIds': ['u1', 'u2'],
      });
      expect((await repo.watchChallenge('c2').first).winnerIds, ['u1', 'u2']);
    });

    test('participants and invites', () async {
      await firestore.doc('challengeParticipants/c1_u2').set({
        'challengeId': 'c1',
        'userId': 'u2',
        'role': 'moderator',
        'status': 'active',
        'acceptedTermsVersion': 2,
        'userSnapshot': {'username': null, 'displayName': '', 'photoUrl': null},
        'joinedAt': Timestamp(1, 0),
      });
      final p = (await repo.watchParticipants('c1').first).single;
      expect(p.role, ChallengeRole.moderator);
      expect((p.person.isDeleted, p.acceptedTermsVersion), (true, 2));

      Map<String, Object?> record(String id, int start, String status) => {
        'challengeId': id,
        'inviterId': 'u2',
        'inviteeId': 'u1',
        'role': 'player',
        'status': status,
        'sendCount': 2,
        'declinedRoles': ['moderator'],
        'challengeSnapshot': {
          'title': 'T $id',
          'categorySnapshot': {
            'name': {'tr': 'Spor', 'en': 'Fitness'},
            'icon': 'run',
          },
          'startDate': Timestamp(start, 0),
          'endDate': Timestamp(start + 1, 0),
          'timezone': 'Europe/Istanbul',
        },
      };
      await firestore.doc('challengeInvites/a').set(record('a', 9, 'pending'));
      await firestore.doc('challengeInvites/b').set(record('b', 5, 'pending'));
      await firestore.doc('challengeInvites/c').set(record('c', 1, 'expired'));
      final open = await repo.watchPendingInvites('u1').first;
      expect([for (final i in open) i.title], ['T b', 'T a']);
      expect(open.first.declinedRoles, [ChallengeRole.moderator]);
      expect(open.first.category.nameTr, 'Spor');
      expect(await repo.watchInvites('a', ownerId: 'u2').first, hasLength(1));
      expect(await repo.watchInvites('a', ownerId: 'x').first, isEmpty);
    });

    test('categories: active ones in order', () async {
      Future<void> add(String id, int order, {bool active = true}) =>
          firestore.doc('challengeCategories/$id').set({
            'name': {'tr': id, 'en': id},
            'icon': id,
            'order': order,
            'isActive': active,
          });
      await add('b', 2);
      await add('a', 1);
      await add('old', 0, active: false);
      final list = await ChallengeCategoryRepositoryImpl(
        CategoryFirestoreDataSource(firestore),
      ).watchActive().first;
      expect([for (final c in list) c.id], ['a', 'b']);
    });
  });

  group('callables', () {
    test('publish', () async {
      answer({'inviteCode': 'ABC234'});
      expect(value(await repo.publish('c1', ['u2'])), 'ABC234');
      expect(sent('publishChallenge'), {
        'challengeId': 'c1',
        'inviteeIds': ['u2'],
      });
    });

    test('update sends days, not instants', () async {
      answer({'termsVersion': 2});
      await repo.update('c1', draftSettings);
      final settings = sent('updateChallenge')['settings']! as Map;
      expect(settings.keys, {
        'title',
        'description',
        'categoryId',
        'rules',
        'moderatorId',
        'allowModeratorAsPlayer',
        'firstDay',
        'lastDay',
        'timezone',
        'frequency',
        'checkInWindow',
        'proofRequirements',
        'penaltyRule',
        'maxParticipants',
      });
      expect(
        (settings['firstDay'], settings['lastDay']),
        ('20270905', '20270911'),
      );
      expect(settings['penaltyRule'], {
        'type': 'social',
        'points': 0,
        'socialText': 'Coffee',
        'escalation': false,
      });
    });

    test('invite reports per person; an unknown reason is still one', () async {
      answer({
        'results': [
          {'userId': 'a', 'error': null},
          {'userId': 'b', 'error': 'invite-declined'},
          {'userId': 'c', 'error': 'something-new'},
        ],
      });
      expect(value(await repo.invite('c1', ['a', 'b', 'c'])), {
        'a': null,
        'b': ChallengeErrorCode.inviteDeclined,
        'c': ChallengeErrorCode.notAllowed,
      });
    });

    test('preview', () async {
      // The shape previewHandler returns (functions/src/callable).
      answer({
        'challengeId': 'c1',
        'title': 'Sabah koşusu',
        'description': null,
        'categorySnapshot': {
          'name': {'tr': 'Spor', 'en': 'Fitness'},
          'icon': 'fitness_center',
        },
        'rules': 'Uygulama ekranını göster',
        'startMs': sampleSettings.schedule.start.millisecondsSinceEpoch,
        'endMs': sampleSettings.schedule.end.millisecondsSinceEpoch,
        'timezone': 'Europe/Istanbul',
        'frequency': {'type': 'daily'},
        'checkInWindow': {'startMinute': 300, 'endMinute': 1439},
        'proofRequirements': {
          'minPhotos': 1,
          'maxPhotos': 3,
          'noteRequired': false,
          'cameraOnly': false,
        },
        'penaltyRule': {'type': 'points', 'points': 5, 'escalation': false},
        'maxParticipants': 10,
        'participantCount': 2,
        'allowModeratorAsPlayer': false,
        'moderatorAccepted': true,
        'termsVersion': 3,
        'owner': {'username': 'bora', 'displayName': 'Bora', 'photoUrl': null},
        'moderator': {
          'username': 'mod',
          'displayName': 'Hakan',
          'photoUrl': null,
        },
        'isMember': false,
        'inviteRole': 'moderator',
      });
      expect(
        value(await repo.previewByCode('ABC234')),
        preview(termsVersion: 3, inviteRole: ChallengeRole.moderator),
      );
      expect(sent('previewChallenge'), {'code': 'ABC234'});
      await repo.previewInvite('c1');
      expect(sent('previewChallenge'), {'challengeId': 'c1'});
    });

    test('the rest', () async {
      answer({'challengeId': 'c9'});
      await repo.acceptInvite('c1', termsVersion: 2);
      expect(sent('respondToInvite'), {
        'challengeId': 'c1',
        'accept': true,
        'termsVersion': 2,
      });
      await repo.declineInvite('c1', ChallengeRole.moderator);
      expect(sent('respondToInvite'), {
        'challengeId': 'c1',
        'accept': false,
        'role': 'moderator',
      });
      expect(value(await repo.joinByCode('ABC234', termsVersion: 2)), 'c9');
      expect(sent('joinChallengeByCode'), {
        'code': 'ABC234',
        'termsVersion': 2,
      });
      await repo.leave('c1');
      expect(sent('leaveChallenge'), {'challengeId': 'c1'});
      await repo.removePlayer('c1', 'u2');
      expect(sent('removeParticipant'), {'challengeId': 'c1', 'userId': 'u2'});
      await repo.withdrawInvite('c1', 'u2');
      expect(sent('withdrawInvite'), {'challengeId': 'c1', 'inviteeId': 'u2'});
    });

    test('failures come back as results', () async {
      fail(_error('not-found', 'invalid-code', <Object?, Object?>{}));
      expect(
        failure(await repo.previewByCode('ABC234')),
        const Failure.challenge(
          ChallengeErrorCode.invalidCode,
          message: 'invalid-code',
        ),
      );
    });
  });

  group('error mapping (§11)', () {
    // Every name the server can send; the list is part of the contract.
    final source = File('functions/src/domain/challengeError.ts')
        .readAsStringSync()
        .split('/** What the error')
        .first;
    final names = [
      for (final m in RegExp('"([a-z-]+)"').allMatches(source)) m.group(1)!,
    ];

    test('knows exactly the names of the server', () {
      expect(names, hasLength(16));
      expect({for (final c in ChallengeErrorCode.values) c.wire}, {...names});
    });

    test('carries what the error is about', () {
      Failure map(String name, Map<Object?, Object?> details) =>
          mapChallengeFailure(_error('failed-precondition', name, details));
      expect(
        map('invalid-settings', {'field': 'title'}),
        const Failure.challenge(
          ChallengeErrorCode.invalidSettings,
          field: 'title',
          message: 'invalid-settings',
        ),
      );
      expect(
        map('not-friends', {'userId': 'u2'}),
        const Failure.challenge(
          ChallengeErrorCode.notFriends,
          userId: 'u2',
          message: 'not-friends',
        ),
      );
      expect(
        map('already-member', {'challengeId': 'c1', 'field': 5}),
        const Failure.challenge(
          ChallengeErrorCode.alreadyMember,
          challengeId: 'c1',
          message: 'already-member',
        ),
      );
    });

    test('account and transport problems', () {
      Failure map(String code, [String message = '']) =>
          mapChallengeFailure(_error(code, message));
      expect(
        map('failed-precondition', 'email-not-verified'),
        isA<AuthFailure>().having(
          (f) => f.code,
          'code',
          AuthErrorCode.emailNotVerified,
        ),
      );
      expect(
        map('permission-denied', 'account-blocked'),
        isA<PermissionFailure>(),
      );
      expect(map('unauthenticated'), isA<PermissionFailure>());
      expect(map('unavailable'), isA<NetworkFailure>());
      expect(map('deadline-exceeded'), isA<NetworkFailure>());
      expect(map('internal'), isA<UnknownFailure>());
      expect(mapChallengeFailure(StateError('x')), isA<UnknownFailure>());
    });
  });

  test('plainJson converts nested maps and lists', () {
    final raw = <Object?, Object?>{
      'a': <Object?>[
        <Object?, Object?>{'b': 1},
      ],
    };
    final plain = plainObject(raw);
    expect((plain['a'] as List).first, isA<Map<String, dynamic>>());
    expect(plainObject(null), isEmpty);
  });
}
