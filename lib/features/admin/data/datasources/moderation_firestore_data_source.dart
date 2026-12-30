import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/features/admin/data/models/moderation_dtos.dart';

/// What only admins read. Functions write all of it (modules/admin §7).
class ModerationFirestoreDataSource {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection('reports');

  CollectionReference<Map<String, dynamic>> get _comments =>
      _firestore.collection('comments');

  Future<int> count(String collection, String status) async {
    final found = await _firestore
        .collection(collection)
        .where('status', isEqualTo: status)
        .count()
        .get()
        .timeout(onlineTimeout);
    return found.count ?? 0;
  }

  Stream<List<ReportDto>> watchOpenReports(int limit) => watchList(
    _reports
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt')
        .limit(limit),
    _parseReport,
  );

  Stream<ReportDto> watchReport(String id) =>
      watchOne(_reports.doc(id), _parseReport);

  /// Not ordered: there is no index for that (§5).
  Stream<List<ReportDto>> watchOpenReportsOf(String type, String targetId) =>
      watchList(
        _reports
            .where('targetType', isEqualTo: type)
            .where('targetId', isEqualTo: targetId)
            .where('status', isEqualTo: 'open'),
        _parseReport,
      );

  static ReportDto _parseReport(JsonDoc doc) =>
      ReportDto.fromJson({...doc.data()!, 'id': doc.id});

  Stream<ModeratedCommentDto> watchComment(String id) =>
      watchOne(_comments.doc(id), _parseComment);

  /// Not ordered: there is no index for that (§5).
  Stream<List<ModeratedCommentDto>> watchHiddenComments(String uid) =>
      watchList(
        _comments
            .where('authorId', isEqualTo: uid)
            .where('status', isEqualTo: 'hidden'),
        _parseComment,
      );

  static ModeratedCommentDto _parseComment(JsonDoc doc) =>
      ModeratedCommentDto.fromJson({...doc.data()!, 'id': doc.id});

  /// `null` for a check-in that is gone.
  Future<DateTime?> checkInCreatedAt(String id) async =>
      _createdAt(await _firestore.collection('dailyCheckIns').doc(id).get());

  Stream<Map<String, DateTime>> watchPhotoTimes(
    String challengeId,
    String checkInId,
  ) => watchList(
    _firestore
        .collection('proofMedia')
        .where('challengeId', isEqualTo: challengeId)
        .where('checkInId', isEqualTo: checkInId),
    (doc) => (doc.id, _createdAt(doc)),
  ).map((media) => {for (final (id, at) in media) id: ?at});

  static DateTime? _createdAt(JsonDoc doc) => switch (doc.data()) {
    {'createdAt': final Timestamp at} => at.toDate(),
    _ => null,
  };

  Stream<List<ModerationActionDto>> watchHistory(String uid, int limit) =>
      watchList(
        _firestore
            .collection('moderationActions')
            .where('subjectId', isEqualTo: uid)
            .orderBy('createdAt', descending: true)
            .limit(limit),
        (doc) => ModerationActionDto.fromJson({...doc.data()!, 'id': doc.id}),
      );

  /// 20 random characters.
  String newActionId() => _firestore.collection('moderationActions').doc().id;
}
