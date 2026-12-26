import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/providers/check_in_controller.dart';
import 'package:vow/features/checkins/presentation/screens/check_in_screen.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_details.dart';
import 'package:vow/features/checkins/presentation/widgets/reason_dialog.dart';
import 'package:vow/features/reviews/presentation/providers/reviews_providers.dart';
import 'package:vow/features/reviews/presentation/screens/review_queue_screen.dart';

/// S15: the moderator decides about one check-in after the other. Whoever
/// cannot decide about it sees the check-in as everybody does.
class ReviewScreen extends ConsumerStatefulWidget {
  const new({required this.id, super.key});

  /// The first one.
  final String id;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  /// The one on the screen; `null` once nothing is left.
  late String? _id = widget.id;

  /// Known once the first one has loaded.
  String? _challengeId;

  /// Settled here, as the queue may take a moment to notice.
  final _done = <String>{};

  void _next() {
    _done.add(_id!);
    final queue = ref.read(reviewQueueProvider(_challengeId!)).value;
    setState(
      () => _id = queue?.where((c) => !_done.contains(c.id)).firstOrNull?.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = _id;
    // Empty, or why it is not known what comes next.
    if (id == null) return ReviewQueueScreen(challengeId: _challengeId!);
    return CheckInLoader(
      key: ValueKey(id),
      id: id,
      builder: (checkIn, challenge) {
        _challengeId = checkIn.challengeId;
        return _Review(checkIn: checkIn, challenge: challenge, onDone: _next);
      },
      // The player deleted it meanwhile (§11).
      gone: () {
        final l10n = AppLocalizations.of(context);
        return _challengeId == null
            ? const CheckInGoneView()
            : AppEmptyView(
                icon: Icons.hide_image_rounded,
                title: l10n.checkInGone,
                actionLabel: l10n.reviewNext,
                onAction: _next,
              );
      },
    );
  }
}

class _Review extends ConsumerStatefulWidget {
  const new({
    required this.checkIn,
    required this.challenge,
    required this.onDone,
  });

  final CheckIn checkIn;
  final Challenge challenge;
  final VoidCallback onDone;

  @override
  ConsumerState<_Review> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<_Review> {
  Future<void> _decide(ReviewDecision decision) async {
    final l10n = AppLocalizations.of(context);
    // What the moderator is looking at. If the player changes it while the
    // question is open, the server refuses the decision (BR-11).
    final seen = widget.checkIn;
    final question = switch (decision) {
      ReviewDecision.reject => (
        l10n.reviewRejectTitle,
        l10n.reviewRejectBody,
        l10n.reviewReject,
      ),
      ReviewDecision.appealReject => (
        l10n.reviewAppealRejectTitle,
        l10n.reviewAppealRejectBody,
        l10n.reviewAppealReject,
      ),
      ReviewDecision.requestMoreProof => (
        l10n.reviewMoreProofTitle,
        l10n.reviewMoreProofBody,
        l10n.reviewMoreProof,
      ),
      _ => null,
    };
    String? reason;
    if (question case (final title, final body, final action)) {
      reason = await askReason(
        context,
        title: title,
        body: body,
        action: action,
        isRequired: decision.needsReason,
      );
      if (reason == null || !mounted) return;
    }
    final result = await ref
        .read(checkInControllerProvider(seen.id).notifier)
        .decide(
          seen,
          decision,
          reason: reason == null || reason.isEmpty ? null : reason,
        );
    if (result == null || !mounted) return;
    showSnack(
      context,
      result.when(
        success: (_) => l10n.reviewDone,
        failure: (f) => failureMessage(l10n, f),
      ),
    );
    final isOver = switch (result) {
      Success() => true,
      // Nothing is left to decide about this one.
      Err(
        failure: CheckInFailure(
          code: CheckInErrorCode.notFound ||
              CheckInErrorCode.closed ||
              CheckInErrorCode.deadlinePassed,
        ),
      ) =>
        true,
      _ => false,
    };
    if (isOver) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final c = widget.checkIn;
    final busy = ref.watch(checkInControllerProvider(c.id)).isLoading;
    // Kept up to date, so that the next one is known right after a decision.
    ref.watch(reviewQueueProvider(c.challengeId));
    final actions = checkInActions(
      c,
      widget.challenge,
      me: ref.watch(activeUidProvider) ?? '',
      now: ref.watch(minuteClockProvider),
    );
    final offered = [
      for (final (action, decision, label) in [
        (CheckInAction.approve, ReviewDecision.approve, l10n.reviewApprove),
        (
          CheckInAction.approveAppeal,
          ReviewDecision.appealApprove,
          l10n.reviewAppealApprove,
        ),
        (
          CheckInAction.requestMoreProof,
          ReviewDecision.requestMoreProof,
          l10n.reviewMoreProof,
        ),
        (CheckInAction.reject, ReviewDecision.reject, l10n.reviewReject),
        (
          CheckInAction.rejectAppeal,
          ReviewDecision.appealReject,
          l10n.reviewAppealReject,
        ),
      ])
        if (actions.contains(action)) (decision, label),
    ];
    // While a decision is on its way, its result may already show.
    if (offered.isEmpty && !busy) {
      return CheckInView(checkIn: c, challenge: widget.challenge);
    }
    return Scaffold(
      key: const Key('review'),
      appBar: AppBar(title: Text(l10n.checkInReview)),
      body: Column(
        children: [
          Expanded(
            child: CheckInDetails(
              checkIn: c,
              challenge: widget.challenge,
              isTextFirst: true,
            ),
          ),
          if (busy) const LinearProgressIndicator(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [
                  for (final (decision, label) in offered)
                    _button(decision, label, scheme, isEnabled: !busy),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _button(
    ReviewDecision decision,
    String label,
    ColorScheme scheme, {
    required bool isEnabled,
  }) {
    final key = Key('decide-${decision.name}');
    final onPressed = isEnabled ? () => unawaited(_decide(decision)) : null;
    return switch (decision) {
      ReviewDecision.approve ||
      ReviewDecision.appealApprove => FilledButton.icon(
        key: key,
        onPressed: onPressed,
        icon: const Icon(Icons.check_rounded),
        label: Text(label),
      ),
      ReviewDecision.requestMoreProof => OutlinedButton.icon(
        key: key,
        onPressed: onPressed,
        icon: const Icon(Icons.add_a_photo_rounded),
        label: Text(label),
      ),
      _ => OutlinedButton.icon(
        key: key,
        style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
        onPressed: onPressed,
        icon: const Icon(Icons.close_rounded),
        label: Text(label),
      ),
    };
  }
}
