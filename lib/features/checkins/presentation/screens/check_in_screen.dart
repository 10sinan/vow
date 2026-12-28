import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/providers/check_in_controller.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_details.dart';
import 'package:vow/features/checkins/presentation/widgets/reason_dialog.dart';
import 'package:vow/features/comments/presentation/widgets/comments_section.dart';
import 'package:vow/features/reports/domain/entities/report.dart';
import 'package:vow/features/reports/presentation/widgets/report_dialog.dart';

/// Deleted, or not for this user (any more).
class CheckInGoneView extends StatelessWidget {
  const new({this.title, super.key});

  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyView(
      icon: Icons.hide_image_rounded,
      title: title ?? l10n.checkInGone,
      actionLabel: l10n.goBack,
      onAction: () => closeOrShowChallenges(context),
    );
  }
}

/// Loads a check-in with its challenge, for S13 and S15.
class CheckInLoader extends ConsumerWidget {
  const new({required this.id, required this.builder, this.gone, super.key});

  final String id;
  final Widget Function(CheckIn checkIn, Challenge challenge) builder;

  /// Shown instead of [CheckInGoneView].
  final Widget Function()? gone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final checkIn = ref.watch(checkInProvider(id));
    final challengeId = checkIn.value?.challengeId;
    final challenge = challengeId == null
        ? null
        : ref.watch(challengeProvider(challengeId));
    final isGone = [checkIn, ?challenge].any(
      (v) =>
          !v.isLoading &&
          (v.error is PermissionFailure || v.error is NotFoundFailure),
    );
    Widget scaffold(Widget body) => Scaffold(
      key: const Key('check-in-loading'),
      appBar: AppBar(title: Text(l10n.checkInTitle)),
      body: body,
    );
    if (isGone) return scaffold(gone?.call() ?? const CheckInGoneView());
    final waiting = loadingOrError(
      context,
      [checkIn, ?challenge],
      onRetry: () {
        final me = ref.read(activeUidProvider);
        if (me == null) return;
        ref.invalidate(checkInOfProvider(me, id));
        if (challengeId != null) {
          ref.invalidate(challengeOfProvider(me, challengeId));
        }
      },
    );
    return waiting != null
        ? scaffold(waiting)
        : builder(checkIn.requireValue, challenge!.requireValue);
  }
}

/// S13: one check-in with everything that was decided about it.
class CheckInScreen extends StatelessWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => CheckInLoader(
    id: id,
    builder: (checkIn, challenge) =>
        CheckInView(checkIn: checkIn, challenge: challenge),
  );
}

class CheckInView extends ConsumerStatefulWidget {
  const new({required this.checkIn, required this.challenge, super.key});

  final CheckIn checkIn;
  final Challenge challenge;

  @override
  ConsumerState<CheckInView> createState() => _CheckInViewState();
}

class _CheckInViewState extends ConsumerState<CheckInView> {
  CheckInController get _controller =>
      ref.read(checkInControllerProvider(widget.checkIn.id).notifier);

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    // The version on the screen, whatever arrives meanwhile.
    final checkIn = widget.checkIn;
    final controller = _controller;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final confirmed = await confirmDestructive(
      context,
      title: l10n.checkInDeleteTitle,
      body: l10n.checkInDeleteBody,
      action: l10n.delete,
    );
    if (!confirmed || !mounted) return;
    final result = await controller.delete(checkIn);
    if (result == null || !messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.when(
              success: (_) => l10n.checkInDeleted,
              failure: (f) => failureMessage(l10n, f),
            ),
          ),
        ),
      );
    // The check-in may be gone from the stream first, and this view with it.
    if (result.isSuccess && _isShown(router)) {
      router.canPop() ? router.pop() : router.go(AppRoutes.challenges);
    }
  }

  /// Whether this check-in is still the screen on top.
  bool _isShown(GoRouter router) =>
      router.routerDelegate.currentConfiguration.lastOrNull?.matchedLocation ==
      AppRoutes.checkIn(widget.checkIn.id);

  Future<void> _appeal() async {
    final l10n = AppLocalizations.of(context);
    final checkIn = widget.checkIn;
    final reason = await askReason(
      context,
      title: l10n.checkInAppealTitle,
      body: l10n.checkInAppealBody,
      action: l10n.checkInAppeal,
    );
    if (reason == null || !mounted) return;
    final result = await _controller.appeal(checkIn, reason);
    if (result == null || !mounted) return;
    showSnack(
      context,
      result.when(
        success: (_) => l10n.checkInAppealed,
        failure: (f) => failureMessage(l10n, f),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = widget.checkIn;
    final busy = ref.watch(checkInControllerProvider(c.id)).isLoading;
    final actions = checkInActions(
      c,
      widget.challenge,
      me: ref.watch(activeUidProvider) ?? '',
      now: ref.watch(minuteClockProvider),
    );
    final reviews =
        actions.contains(CheckInAction.approve) ||
        actions.contains(CheckInAction.approveAppeal);
    final buttons = [
      for (final (isOffered, key, icon, label, run) in [
        (
          actions.contains(CheckInAction.edit),
          'check-in-edit',
          Icons.edit_rounded,
          l10n.checkInEdit,
          () => unawaited(context.push(AppRoutes.editCheckIn(c.id))),
        ),
        (
          actions.contains(CheckInAction.addProof),
          'check-in-add-proof',
          Icons.add_a_photo_rounded,
          l10n.checkInAddProof,
          () => unawaited(context.push(AppRoutes.editCheckIn(c.id))),
        ),
        (
          actions.contains(CheckInAction.appeal),
          'check-in-appeal',
          Icons.balance_rounded,
          l10n.checkInAppeal,
          () => unawaited(_appeal()),
        ),
        (
          reviews,
          'check-in-review',
          Icons.gavel_rounded,
          l10n.checkInReview,
          () => unawaited(context.push(AppRoutes.review(c.id))),
        ),
      ])
        if (isOffered)
          FilledButton.icon(
            key: Key(key),
            onPressed: busy ? null : run,
            icon: Icon(icon),
            label: Text(label),
          ),
    ];
    final canDelete = actions.contains(CheckInAction.delete);
    final canReport = actions.contains(CheckInAction.report);
    return Scaffold(
      key: const Key('check-in'),
      appBar: AppBar(
        title: Text(l10n.checkInTitle),
        actions: [
          if (canDelete || canReport)
            PopupMenuButton<void>(
              key: const Key('check-in-menu'),
              tooltip: l10n.userMenu,
              enabled: !busy,
              itemBuilder: (_) => [
                if (canDelete)
                  PopupMenuItem(
                    key: const Key('check-in-delete'),
                    onTap: () => unawaited(_delete()),
                    child: Text(l10n.checkInDelete),
                  ),
                if (canReport)
                  PopupMenuItem(
                    key: const Key('check-in-report'),
                    onTap: () => unawaited(
                      showReportDialog(
                        context,
                        ScaffoldMessenger.of(context),
                        ReportTargetType.checkin,
                        c.id,
                      ),
                    ),
                    child: Text(l10n.checkInReport),
                  ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: CheckInDetails(
              checkIn: c,
              challenge: widget.challenge,
              footer: CommentsSection(
                key: ValueKey(c.id),
                checkIn: c,
                challenge: widget.challenge,
              ),
            ),
          ),
          if (buttons.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.xs,
                  children: buttons,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
