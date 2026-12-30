import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/services/moderation_rules.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';
import 'package:vow/features/admin/presentation/providers/moderation_controller.dart';
import 'package:vow/features/admin/presentation/widgets/admin_format.dart';
import 'package:vow/features/admin/presentation/widgets/admin_user_tile.dart';
import 'package:vow/features/admin/presentation/widgets/async_section.dart';
import 'package:vow/features/admin/presentation/widgets/decision_form.dart';
import 'package:vow/features/admin/presentation/widgets/reported_content.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

/// S23: one report, what it is about and what to do (BR-06).
class ReportScreen extends ConsumerWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final report = ref.watch(adminReportProvider(id));
    return Scaffold(
      key: const Key('report'),
      appBar: AppBar(
        title: Text(
          report.hasValue
              ? targetLabel(l10n, report.requireValue.targetType)
              : l10n.adminReports,
        ),
      ),
      body: report.hasValue
          ? _Report(report.requireValue)
          : report.isLoading
          ? const UserListSkeleton()
          : report.error is NotFoundFailure
          ? AppEmptyView(icon: Icons.flag_outlined, title: l10n.adminReportGone)
          : AppErrorView(
              message: failureMessage(l10n, report.error!),
              onRetry: () => ref.invalidate(adminReportProvider(id)),
            ),
    );
  }
}

class _Report extends ConsumerStatefulWidget {
  const new(this.report);

  final Report report;

  @override
  ConsumerState<_Report> createState() => _ReportState();
}

class _ReportState extends ConsumerState<_Report> {
  ReportTargetType get _type => widget.report.targetType;
  String get _targetId => widget.report.targetId;

  Future<void> _decide(
    ModerationDecision decision, {
    required String? revision,
    required DateTime reportsUntil,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(moderationControllerProvider(_type, _targetId).notifier)
        .decide(decision, revision: revision, reportsUntil: reportsUntil);
    if (!mounted || result is! Success) return;
    showSnack(
      context,
      decision.doesNothing ? l10n.adminDismissed : l10n.adminDone,
    );
    // The admin may have opened the account or a photo meanwhile.
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adminReports);
    }
  }

  void _retryTarget() {
    final me = ref.read(activeUidProvider);
    switch (_type) {
      case ReportTargetType.user:
        ref.invalidate(userProfileProvider(_targetId));
      case ReportTargetType.comment:
        ref.invalidate(moderatedCommentProvider(_targetId));
      case ReportTargetType.checkin:
        if (me != null) ref.invalidate(checkInOfProvider(me, _targetId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final report = widget.report;
    final sent = ref.watch(moderationControllerProvider(_type, _targetId));
    final others =
        ref.watch(openReportsOfProvider(_type, _targetId)).value ?? const [];
    // What the admin can see now; a later report stays open (BR-07).
    final reportsUntil = [
      report.createdAt,
      for (final r in others) r.createdAt,
    ].reduce((a, b) => a.isAfter(b) ? a : b);
    final target = ref.watch(reportTargetProvider(_type, _targetId));
    final subjectId = target.value?.subjectId;
    final subject = subjectId == null
        ? null
        : ref.watch(userProfileProvider(subjectId));

    // Not a lazy list: the reason must survive scrolling.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(l10n.adminReportReason),
          Text(report.reason),
          const SizedBox(height: AppSpacing.xs),
          Text(
            [
              localTime(context, ref, report.createdAt),
              if (others.isNotEmpty) l10n.adminReportCount(others.length),
            ].join(' · '),
            style: theme.textTheme.bodySmall,
          ),
          SectionHeader(l10n.adminContent),
          AsyncSection(
            value: target,
            onRetry: _retryTarget,
            builder: (target) =>
                ReportedContent(target: target, reportedAt: report.createdAt),
          ),
          if (target.hasValue) ...[
            SectionHeader(l10n.adminSubject),
            if (subject == null)
              Text(l10n.adminSubjectGone)
            else
              AsyncSection(
                value: subject,
                onRetry: () => ref.invalidate(userProfileProvider(subjectId!)),
                builder: (user) => user == null
                    ? Text(l10n.adminSubjectGone)
                    : AdminUserTile(
                        // The photo may be what was reported.
                        _type == ReportTargetType.user
                            ? user.copyWith(photoUrl: null)
                            : user,
                        key: const Key('report-subject'),
                        onTap: () => unawaited(
                          context.push(AppRoutes.adminUser(user.uid)),
                        ),
                      ),
              ),
            SectionHeader(l10n.adminDecision),
            // While a decision is on its way, its result may already show.
            if (!report.isOpen && !sent.isLoading)
              Text(l10n.adminReportClosed)
            else if (subject == null || subject.hasValue)
              _decision(
                target.requireValue,
                subject?.value,
                sent,
                reportsUntil,
              ),
          ],
        ],
      ),
    );
  }

  Widget _decision(
    ReportTarget target,
    AppUser? subject,
    AsyncValue<void> sent,
    DateTime reportsUntil,
  ) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(activeUidProvider) ?? '';
    if (target.subjectId == me) return Text(l10n.adminOwnSubject);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (subject?.globalRole == GlobalRole.admin)
          Text(l10n.adminSubjectIsAdmin),
        DecisionForm(
          type: _type,
          contentOptions: contentActions(target),
          accountOptions: accountActions(subject, me: me),
          canClose: true,
          isBusy: sent.isLoading,
          failure: switch (sent.error) {
            final Failure failure when !sent.isLoading => failure,
            _ => null,
          },
          onSubmit: (decision) => unawaited(
            _decide(
              decision,
              revision: switch (target) {
                CheckInTarget(:final checkIn) => checkIn.revision,
                _ => null,
              },
              reportsUntil: reportsUntil,
            ),
          ),
        ),
      ],
    );
  }
}
