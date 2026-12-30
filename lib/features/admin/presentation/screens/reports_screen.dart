import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/repositories/moderation_repository.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';
import 'package:vow/features/admin/presentation/widgets/admin_format.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';
import 'package:vow/features/friends/presentation/widgets/user_tile.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_format.dart';

/// S23: open reports, whoever has waited longest first (BR-05).
class ReportsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  static const pageSize = 20;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _limit = ReportsScreen.pageSize;

  /// Stays while a longer list loads.
  ReportPage? _shown;

  void _retry() => ref.invalidate(reportQueueProvider(_limit));

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(reportQueueProvider(_limit));
    if (page.hasValue) _shown = page.value;
    return Scaffold(
      key: const Key('reports'),
      appBar: AppBar(title: Text(AppLocalizations.of(context).adminReports)),
      body: _body(page, page.value ?? _shown),
    );
  }

  Widget _body(AsyncValue<ReportPage> page, ReportPage? shown) {
    final l10n = AppLocalizations.of(context);
    final isLoading = page.isLoading && !page.hasValue;
    final error = page.hasValue || page.isLoading ? null : page.error;
    if (shown == null) {
      return error == null
          ? const UserListSkeleton()
          : AppErrorView(message: failureMessage(l10n, error), onRetry: _retry);
    }
    if (shown.items.isEmpty && !shown.hasMore) {
      return AppEmptyView(
        icon: Icons.flag_outlined,
        title: l10n.adminReportsEmpty,
      );
    }
    return ListView.builder(
      itemCount: shown.items.length + 1,
      itemBuilder: (context, i) {
        if (i < shown.items.length) return _ReportTile(shown.items[i]);
        if (isLoading) return const DelayedLoading(child: UserTileSkeleton());
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: error != null
              ? InlineError(
                  message: failureMessage(l10n, error),
                  onRetry: _retry,
                )
              : shown.hasMore
              ? TextButton(
                  key: const Key('reports-more'),
                  onPressed: () =>
                      setState(() => _limit += ReportsScreen.pageSize),
                  child: Text(l10n.adminReportsMore),
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }
}

class _ReportTile extends ConsumerWidget {
  const new(this.report);

  final Report report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ago = timeAgo(
      l10n,
      ChallengeFormat.of(context),
      report.createdAt,
      now: ref.watch(minuteClockProvider),
      timezone: ref.watch(deviceTimezoneProvider).value ?? 'UTC',
    );
    return ListTile(
      key: Key('report-${report.id}'),
      leading: Icon(targetIcon(report.targetType)),
      title: Text(targetLabel(l10n, report.targetType)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(report.reason, maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(ago),
        ],
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => unawaited(context.push(AppRoutes.adminReport(report.id))),
    );
  }
}
