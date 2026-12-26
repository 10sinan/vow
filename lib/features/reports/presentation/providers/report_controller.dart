import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/reports/data/reports_data_providers.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

part 'report_controller.g.dart';

@riverpod
class ReportController extends _$ReportController {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> report(
    ReportTargetType type,
    String targetId,
    String reason,
  ) async {
    final me = ref.read(activeUidProvider);
    if (state.isLoading || me == null) return false;
    final analytics = ref.read(analyticsProvider);
    state = const AsyncLoading();
    final result = await ref
        .read(reportRepositoryProvider)
        .create(
          reporterId: me,
          targetType: type,
          targetId: targetId,
          reason: reason,
        );
    if (ref.mounted) state = asyncFromResult(result);
    if (result.isSuccess) await analytics.log('${type.name}_reported');
    return result.isSuccess;
  }
}
