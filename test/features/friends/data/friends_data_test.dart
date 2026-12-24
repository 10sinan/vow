import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/friends/data/datasources/friendship_firestore_data_source.dart';
import 'package:vow/features/friends/data/repositories/friendship_repository_impl.dart';
import 'package:vow/features/friends/data/repositories/user_search_repository_impl.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';

import '../../../helpers/fakes.dart';

class _MockSource extends Mock implements FriendshipFirestoreDataSource;

/// The fake database does not enforce the Security Rules, so these tests pin
/// the exact set of fields that firestore.rules accepts.
void main() {
  late FakeFirebaseFirestore firestore;
  late FriendshipRepositoryImpl repo;
  DocumentReference<Map<String, dynamic>> ref() =>
      firestore.doc('friendships/u1_u2');
  Future<Map<String, dynamic>?> stored() async => (await ref().get()).data();

  Future<void> seed(FriendRelation relation) async {
    final f = friendshipFor(relation, 'u2');
    if (f == null) return;
    await ref().set({
      'userIds': ['u1', 'u2'],
      'requesterId': f.requesterId,
      'addresseeId': f.addresseeId,
      'status': f.status.name,
      'blockedBy': ?f.blockedBy,
      'createdAt': Timestamp(1, 0),
      'updatedAt': Timestamp(1, 0),
    });
  }

  Future<Result<void>> perform(FriendAction action) =>
      repo.perform(action, me: 'u1', other: 'u2');

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = FriendshipRepositoryImpl(FriendshipFirestoreDataSource(firestore));
  });

  test(
    'add creates a pending request with exactly the allowed fields',
    () async {
      // From the side whose ID sorts last.
      await repo.perform(FriendAction.add, me: 'u2', other: 'u1');
      final data = await stored();
      expect(data!.keys, {
        'userIds',
        'requesterId',
        'addresseeId',
        'status',
        'createdAt',
        'updatedAt',
      });
      expect(data['userIds'], ['u1', 'u2']);
      expect(data['requesterId'], 'u2');
      expect(data['addresseeId'], 'u1');
      expect(data['status'], 'pending');
    },
  );

  test('blocking a stranger creates a blocked record (D1)', () async {
    expect((await perform(FriendAction.block)).isSuccess, isTrue);
    final data = await stored();
    expect(data!.keys, {
      'userIds',
      'requesterId',
      'addresseeId',
      'status',
      'blockedBy',
      'createdAt',
      'updatedAt',
    });
    expect((data['status'], data['blockedBy']), ('blocked', 'u1'));
  });

  test(
    'adding after having declined replaces the old record (BR-06)',
    () async {
      await seed(FriendRelation.declinedByMe);
      expect((await perform(FriendAction.add)).isSuccess, isTrue);
      final data = await stored();
      expect((data!['status'], data['requesterId']), ('pending', 'u1'));
    },
  );

  for (final (action, status) in [
    (FriendAction.accept, 'accepted'),
    (FriendAction.decline, 'declined'),
  ]) {
    test('${action.name} changes only the answer fields', () async {
      await seed(FriendRelation.incoming);
      final before = await stored();
      expect((await perform(action)).isSuccess, isTrue);
      final after = await stored();
      expect(after!['status'], status);
      expect(after['respondedAt'], isA<Timestamp>());
      expect(_changed(before!, after), {'status', 'respondedAt', 'updatedAt'});
    });
  }

  for (final relation in [
    FriendRelation.outgoing,
    FriendRelation.incoming,
    FriendRelation.friends,
    FriendRelation.declinedByMe,
  ]) {
    test('block from $relation changes only the block fields', () async {
      await seed(relation);
      final before = await stored();
      expect((await perform(FriendAction.block)).isSuccess, isTrue);
      final after = await stored();
      expect((after!['status'], after['blockedBy']), ('blocked', 'u1'));
      expect(_changed(before!, after), {'status', 'blockedBy', 'updatedAt'});
    });
  }

  for (final (action, relation) in [
    (FriendAction.withdraw, FriendRelation.outgoing),
    (FriendAction.remove, FriendRelation.friends),
    (FriendAction.unblock, FriendRelation.blockedByMe),
  ]) {
    test('${action.name} deletes the record', () async {
      await seed(relation);
      expect((await perform(action)).isSuccess, isTrue);
      expect(await stored(), isNull);
    });
  }

  test('a write the rules deny after all is a conflict (BR-09)', () async {
    final source = _MockSource();
    when(() => source.perform(FriendAction.add, 'u1', 'u2')).thenThrow(
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    );
    final result = await FriendshipRepositoryImpl(source)
        .perform(FriendAction.add, me: 'u1', other: 'u2');
    expect((result as Err<void>).failure, isA<ConflictFailure>());
  });

  // BR-09: the record changed behind the user's back.
  for (final relation in FriendRelation.values) {
    test(
      '$relation: every other action is a conflict and writes nothing',
      () async {
        for (final action in FriendAction.values) {
          if (allowedActions(relation).contains(action)) continue;
          await seed(relation);
          final before = await stored();
          final result = await perform(action);
          expect((result as Err<void>).failure, isA<ConflictFailure>());
          expect(await stored(), before);
        }
      },
    );
  }

  test('watchAll returns the records of one user', () async {
    await seed(FriendRelation.blockedByThem);
    await firestore.doc('friendships/u2_u3').set({
      'userIds': ['u2', 'u3'],
      'requesterId': 'u2',
      'addresseeId': 'u3',
      'status': 'accepted',
    });
    final records = await repo.watchAll('u1').first;
    expect(records, hasLength(1));
    expect(records.single.status, FriendshipStatus.blocked);
    expect(records.single.blockedBy, 'u2');
    expect(records.single.updatedAt, isNotNull);
  });

  test(
    'search returns at most 20 usernames with the prefix, in order',
    () async {
      Future<void> user(String id, String? username) =>
          firestore.doc('users/$id').set({
            'uid': id,
            'username': username,
            'displayName': id,
            'status': 'active',
          });
      await user('x', null);
      await user('y', 'alb');
      await user('z', 'alj');
      for (var i = 30; i > 0; i--) {
        await user('n$i', 'ali${i.toString().padLeft(2, '0')}');
      }
      final repo = UserSearchRepositoryImpl(UserFirestoreDataSource(firestore));
      final result = await repo.searchByUsername('ali');
      final names = [
        for (final u in (result as Success<List<AppUser>>).value) u.username,
      ];
      expect(names, hasLength(20));
      expect(names.first, 'ali01');
      expect(names.last, 'ali20');
    },
  );
}

Set<String> _changed(Map<String, dynamic> a, Map<String, dynamic> b) => {
  for (final key in {...a.keys, ...b.keys})
    if ('${a[key]}' != '${b[key]}') key,
};
