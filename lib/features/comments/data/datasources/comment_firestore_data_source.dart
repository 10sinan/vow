import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/features/comments/data/models/comment_dto.dart';

class CommentFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _comments =>
      _firestore.collection('comments');

  /// The rules only accept a query that names the challenge and asks for
  /// visible comments (modules/badges-comments §5).
  Stream<List<CommentDto>> watch(
    String challengeId,
    String checkInId,
    int limit,
  ) => watchList(
    _comments
        .where('challengeId', isEqualTo: challengeId)
        .where('checkInId', isEqualTo: checkInId)
        .where('status', isEqualTo: 'visible')
        .orderBy('createdAt', descending: true)
        .limit(limit),
    (doc) => CommentDto.fromJson({...doc.data()!, 'id': doc.id}),
  );

  /// The rules compare the copied name and photo with the profile, so they
  /// come from the server and not from what the app has at hand (§8.2).
  Future<void> add(
    String challengeId,
    String checkInId,
    String authorId,
    String text,
  ) {
    final comment = _comments.doc();
    return onlineWrite<void>(
      _firestore,
      read: _firestore.collection('users').doc(authorId),
      write: (tx, profile) {
        final author = profile.data() ?? const {};
        tx.set(comment, {
          'challengeId': challengeId,
          'checkInId': checkInId,
          'authorId': authorId,
          'text': text,
          'status': 'visible',
          'authorSnapshot': {
            for (final field in ['username', 'displayName', 'photoUrl'])
              field: author[field],
          },
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      },
    );
  }

  /// Takes a comment away for good; its text stays for admins (BR-05).
  Future<void> remove(String id, Map<String, Object> change) {
    final comment = _comments.doc(id);
    return onlineWrite<void>(
      _firestore,
      read: comment,
      write: (tx, _) => tx.update(comment, {
        ...change,
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }
}
