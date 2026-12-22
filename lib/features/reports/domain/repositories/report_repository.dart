import 'package:vow/core/result/result.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

/// Creates `reports` entries; only admins can read them (FR-SOC-04).
abstract interface class ReportRepository {
  Future<Result<void>> create({
    required String reporterId,
    required ReportTargetType targetType,
    required String targetId,
    required String reason,
  });
}
