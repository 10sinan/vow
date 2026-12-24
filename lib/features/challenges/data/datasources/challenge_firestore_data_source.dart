import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/core/firebase/server_confirmed.dart';
import 'package:vow/features/challenges/data/models/challenge_dto.dart';
import 'package:vow/features/challenges/data/models/challenge_member_dto.dart';
import 'package:vow/features/challenges/domain/entities/challenge_category.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';

typedef _Query = Query<Map<String, dynamic>>;
typedef _Doc = DocumentSnapshot<Map<String, dynamic>>;

/// Challenge documents. Clients write drafts and cancel; everything else goes
/// through Cloud Functions (BR-06).
class ChallengeFirestoreDataSource {
  const new(this._firestore);

  static const pageSize = 20;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _challenges =>
      _firestore.collection('challenges');

  // ---- Reading ------------------------------------------------------------
  // The filters are what lets the rules accept each query.

  Stream<List<ChallengeDto>> watchCurrent(String uid) => _list(
    _challenges
        .where('memberIds', arrayContains: uid)
        .where('status', whereIn: ['active', 'frozen', 'pending'])
        .orderBy('startDate'),
    _challenge,
  );

  Stream<List<ChallengeDto>> watchDrafts(String uid) => _list(
    _challenges
        .where('ownerId', isEqualTo: uid)
        .where('status', isEqualTo: 'draft'),
    _challenge,
  ).map((drafts) => drafts..sort(_latestFirst));

  static int _latestFirst(ChallengeDto a, ChallengeDto b) {
    // No timestamp yet: being saved right now.
    final (x, y) = (a.updatedAt, b.updatedAt);
    if (x == null) return y == null ? 0 : -1;
    return y == null ? 1 : y.compareTo(x);
  }

  Stream<List<ChallengeInviteDto>> watchPendingInvites(String uid) => _list(
    _firestore
        .collection('challengeInvites')
        .where('inviteeId', isEqualTo: uid)
        .where('status', isEqualTo: 'pending'),
    _invite,
  );

  Stream<List<ChallengeInviteDto>> watchInvites(String id, String ownerId) =>
      _list(
        _firestore
            .collection('challengeInvites')
            .where('challengeId', isEqualTo: id)
            .where('inviterId', isEqualTo: ownerId),
        _invite,
      );

  Stream<List<ChallengeParticipantDto>> watchParticipants(String id) => _list(
    _firestore
        .collection('challengeParticipants')
        .where('challengeId', isEqualTo: id),
    (doc) => ChallengeParticipantDto.fromJson(doc.data()!),
  );

  Stream<ChallengeDto> watchChallenge(String id) =>
      serverConfirmed(
        _challenges.doc(id).snapshots(includeMetadataChanges: true),
        unconfirmed: (snap) => !snap.exists && snap.metadata.isFromCache,
      ).map((snap) {
        // ignore: only_throw_errors, the repository passes it on
        if (!snap.exists) throw const Failure.notFound();
        return _challenge(snap);
      }).distinct();

  Future<(List<ChallengeDto>, Object?)> finished(
    String uid,
    Object? after,
  ) async {
    var query = _challenges
        .where('memberIds', arrayContains: uid)
        .where('status', whereIn: ['completed', 'cancelled'])
        .orderBy('endDate', descending: true);
    if (after != null) query = query.startAfterDocument(after as _Doc);
    final page = await query.limit(pageSize).get().timeout(onlineTimeout);
    // Offline, "nothing in the cache" is not the same as "nothing there".
    if (page.docs.isEmpty && page.metadata.isFromCache) {
      throw TimeoutException('no answer from the server', onlineTimeout);
    }
    return (
      [for (final doc in page.docs) _challenge(doc)],
      page.docs.length < pageSize ? null : page.docs.last,
    );
  }

  static Stream<List<T>> _list<T>(_Query query, T Function(_Doc) parse) =>
      serverConfirmed(
        query.snapshots(includeMetadataChanges: true),
        unconfirmed: (page) => page.docs.isEmpty && page.metadata.isFromCache,
      ).map((page) => [for (final doc in page.docs) parse(doc)]);

  static ChallengeDto _challenge(_Doc doc) =>
      ChallengeDto.fromJson({...doc.data()!, 'id': doc.id});

  static ChallengeInviteDto _invite(_Doc doc) =>
      ChallengeInviteDto.fromJson(doc.data()!);

  // ---- Writing ------------------------------------------------------------

  String newId() => _challenges.doc().id;

  /// Creates or updates the draft, depending on what an earlier attempt left
  /// behind (modules/challenges §11). `false` if that already published it, so
  /// that nothing was written.
  Future<bool> saveDraft(
    String id, {
    required String ownerId,
    required ChallengeSettings settings,
    ChallengeCategory? category,
  }) async {
    final ref = _challenges.doc(id);
    final fields = {
      ...settingsToFirestore(settings),
      'categorySnapshot': ?switch (category) {
        null => null,
        final c => categorySnapshotToFirestore(c.snapshot),
      },
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (!await _exists(ref)) {
      await onlineWrite<void>(
        _firestore,
        // The rules hide a missing challenge, so the own profile stands in as
        // the read that proves there is a connection.
        read: _firestore.collection('users').doc(ownerId),
        write: (tx, _) => tx.set(ref, {
          ...fields,
          'ownerId': ownerId,
          'moderatorAccepted': false,
          'status': 'draft',
          'scoring': {
            'approvedPoints': 10,
            'streakBonusCap': 10,
            'perfectBonus': 50,
          },
          'visibility': 'private',
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
      return true;
    }
    return await onlineWrite(
      _firestore,
      read: ref,
      write: (tx, snap) {
        switch (snap.data()?['status']) {
          case 'draft':
            tx.update(ref, fields);
            return true;
          case 'pending':
            // An earlier attempt got through, only its answer was lost.
            return false;
          default:
            // ignore: only_throw_errors, the repository passes it on
            throw const Failure.challenge(ChallengeErrorCode.notOpen);
        }
      },
    );
  }

  Future<bool> _exists(DocumentReference<Map<String, dynamic>> ref) async {
    try {
      final snap = await ref
          .get(const GetOptions(source: Source.server))
          .timeout(onlineTimeout);
      return snap.exists;
    } on FirebaseException catch (e) {
      // How the rules answer for a document that is not there.
      if (e.code == 'permission-denied') return false;
      rethrow;
    }
  }

  /// Also how a draft is deleted: the rules know no deletion.
  Future<void> cancel(String id) {
    final ref = _challenges.doc(id);
    return onlineWrite(
      _firestore,
      read: ref,
      write: (tx, snap) {
        switch (snap.data()?['status']) {
          case 'draft' || 'pending':
            tx.update(ref, {
              'status': 'cancelled',
              'updatedAt': FieldValue.serverTimestamp(),
            });
          case 'cancelled':
            break;
          default:
            // ignore: only_throw_errors, the repository passes it on
            throw const Failure.challenge(ChallengeErrorCode.notOpen);
        }
      },
    );
  }
}

class CategoryFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<ChallengeCategory>> watchActive() =>
      serverConfirmed(
        _firestore
            .collection('challengeCategories')
            .where('isActive', isEqualTo: true)
            .snapshots(includeMetadataChanges: true),
        unconfirmed: (page) => page.docs.isEmpty && page.metadata.isFromCache,
      ).map(
        (page) => [
          for (final doc in page.docs)
            ChallengeCategory(
              id: doc.id,
              snapshot: categorySnapshotFrom(doc.data()),
              order: (doc.data()['order'] as num?)?.toInt() ?? 0,
            ),
        ]..sort((a, b) => a.order.compareTo(b.order)),
      );
}
