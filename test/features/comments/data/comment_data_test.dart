import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/comments/data/datasources/comment_firestore_data_source.dart';
import 'package:vow/features/comments/data/repositories/comment_repository_impl.dart';

class _MockStore extends Mock implements CommentFirestoreDataSource;

void main() {
  late FakeFirebaseFirestore firestore;
  late CommentRepositoryImpl comments;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    comments = CommentRepositoryImpl(CommentFirestoreDataSource(firestore));
  });

  Future<void> store(
    String id, {
    String checkInId = 'k',
    String status = 'visible',
    int minute = 0,
  }) => firestore.doc('comments/$id').set({
    'challengeId': 'c1',
    'checkInId': checkInId,
    'authorId': 'u2',
    'text': id,
    'status': status,
    'authorSnapshot': {
      'username': 'bora',
      'displayName': 'Bora',
      'photoUrl': null,
    },
    'createdAt': Timestamp.fromDate(DateTime.utc(2027, 1, 13, 9, minute)),
  });

  test('visible ones of one check-in, the latest first', () async {
    await store('a', minute: 1);
    await store('b', minute: 2);
    await store('gone', status: 'deleted', minute: 3);
    await store('hidden', status: 'hidden', minute: 4);
    await store('other', checkInId: 'x', minute: 5);
    final page = await comments.watch('c1', 'k', limit: 30).first;
    expect([for (final c in page.items) c.id], ['b', 'a']);
    expect(page.hasMore, isFalse);
    expect(page.items.first.author.displayName, 'Bora');
    expect(
      page.items.first.createdAt?.toUtc(),
      DateTime.utc(2027, 1, 13, 9, 2),
    );
  });

  test('knows whether there are older ones', () async {
    for (var i = 0; i < 3; i++) {
      await store('k$i', minute: i);
    }
    final two = await comments.watch('c1', 'k', limit: 2).first;
    expect([for (final c in two.items) c.id], ['k2', 'k1']);
    expect(two.hasMore, isTrue);
    final three = await comments.watch('c1', 'k', limit: 3).first;
    expect(three.hasMore, isFalse);
  });

  test(
    'writes what the rules ask for, with the profile as it is now',
    () async {
      await firestore.doc('users/u1').set({
        'username': 'ayse',
        'displayName': 'Ayşe',
        'bio': 'not copied',
      });
      final result = await comments.add(
        'c1',
        'k',
        authorId: 'u1',
        text: ' Bravo ',
      );
      expect(result.isSuccess, isTrue);
      final data = (await firestore.collection('comments').get()).docs.single
          .data();
      expect(data.remove('createdAt'), isNotNull);
      expect(data.remove('updatedAt'), isNotNull);
      expect(data, {
        'challengeId': 'c1',
        'checkInId': 'k',
        'authorId': 'u1',
        'text': 'Bravo',
        'status': 'visible',
        'authorSnapshot': {
          'username': 'ayse',
          'displayName': 'Ayşe',
          'photoUrl': null,
        },
      });
    },
  );

  test('deleting and hiding change only the status', () async {
    await store('a');
    await store('b');
    await comments.delete('a');
    await comments.hide('b', by: 'mod');
    Future<Map<String, dynamic>> read(String id) async =>
        (await firestore.doc('comments/$id').get()).data()!;
    expect(await read('a'), containsPair('status', 'deleted'));
    expect((await read('a')).containsKey('hiddenBy'), isFalse);
    expect(await read('b'), containsPair('status', 'hidden'));
    expect(await read('b'), containsPair('hiddenBy', 'mod'));
    expect(await read('b'), containsPair('text', 'b'));
  });

  group('a write that fails', () {
    Future<Failure?> failureOf(String code) async {
      final store = _MockStore();
      when(() => store.add(any(), any(), any(), any())).thenAnswer(
        (_) async =>
            throw FirebaseException(plugin: 'cloud_firestore', code: code),
      );
      final result = await CommentRepositoryImpl(store)
          .add('c1', 'k', authorId: 'u1', text: 'x');
      return switch (result) {
        Err(:final failure) => failure,
        Success() => null,
      };
    }

    test('refused: the state has changed (§11)', () async {
      expect(await failureOf('permission-denied'), isA<ConflictFailure>());
    });

    test('offline: said to have failed', () async {
      expect(await failureOf('unavailable'), isA<NetworkFailure>());
    });
  });
}
