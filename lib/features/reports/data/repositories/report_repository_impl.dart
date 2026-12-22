import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/reports/domain/entities/report.dart';
import 'package:vow/features/reports/domain/repositories/report_repository.dart';

class ReportRepositoryImpl implements ReportRepository {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<Result<void>> create({
    required String reporterId,
    required ReportTargetType targetType,
    required String targetId,
    required String reason,
  }) async {
    try {
      final report = _firestore.collection('reports').doc();
      await onlineWrite(
        _firestore,
        // Users cannot read reports; their own profile stands in as the read
        // that proves there is a connection.
        read: _firestore.collection('users').doc(reporterId),
        write: (tx, _) => tx.set(report, {
          'reporterId': reporterId,
          'targetType': targetType.name,
          'targetId': targetId,
          'reason': ReportReason.normalize(reason),
          'status': 'open',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );
      return const Success(null);
    } on Object catch (e) {
      return Err(mapFirebaseFailure(e));
    }
  }
}
