import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/presentation/widgets/proof_photos.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/penalties/domain/services/penalty_rules.dart';

/// One penalty of S17: whose, which day, why, what it costs, how far it is,
/// and what can be done about it.
class PenaltyCard extends StatelessWidget {
  const new({
    required this.penalty,
    required this.name,
    required this.actions,
    required this.isDeciding,
    required this.onSendProof,
    required this.onComplete,
    required this.onWaive,
    super.key,
  });

  static const _photoSize = 88.0;

  final Penalty penalty;
  final String name;
  final Set<PenaltyAction> actions;

  /// While a decision is being made, about this or another penalty.
  final bool isDeciding;
  final VoidCallback onSendProof;
  final VoidCallback onComplete;
  final VoidCallback onWaive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final day = switch (penalty.day) {
      final day? => ChallengeFormat.of(context).shortDay(day),
      null => '',
    };
    final reason = switch (penalty.reason) {
      PenaltyReason.missed => l10n.penaltyReasonMissed,
      PenaltyReason.rejected => l10n.penaltyReasonRejected,
    };
    final (icon, status) = switch (penalty.status) {
      PenaltyStatus.applied => (
        Icons.remove_circle_outline_rounded,
        l10n.penaltyStatusApplied,
      ),
      PenaltyStatus.pending => (
        Icons.hourglass_empty_rounded,
        l10n.penaltyStatusPending,
      ),
      PenaltyStatus.proofSubmitted => (
        Icons.rate_review_rounded,
        l10n.penaltyStatusProofSubmitted,
      ),
      PenaltyStatus.completed => (
        Icons.check_circle_rounded,
        l10n.penaltyStatusCompleted,
      ),
      PenaltyStatus.waived => (
        Icons.volunteer_activism_rounded,
        l10n.penaltyStatusWaived,
      ),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xxs,
          children: [
            Text(name, style: theme.textTheme.titleMedium),
            Text('$day · $reason'),
            // Waived points came back unless the challenge was over (BR-21).
            // The record does not say which, so nothing is claimed.
            if (penalty.type != PenaltyType.social &&
                penalty.points > 0 &&
                penalty.status != PenaltyStatus.waived)
              Text(l10n.scorePoints(-penalty.points)),
            if (penalty.socialText case final task?)
              Text(l10n.penaltyTask(task)),
            Row(
              spacing: AppSpacing.xs,
              children: [
                Icon(icon, size: 18),
                Expanded(child: Text(status)),
              ],
            ),
            if (penalty.waiveReason case final waived?)
              Text(l10n.penaltyWaiveReason(waived)),
            if (penalty.proofMediaIds.isNotEmpty)
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final (i, mediaId) in penalty.proofMediaIds.indexed)
                    _photo(context, mediaId, day, i),
                ],
              ),
            if (actions.isNotEmpty)
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (actions.contains(PenaltyAction.submitProof))
                    FilledButton(
                      key: Key('penalty-proof-${penalty.id}'),
                      onPressed: onSendProof,
                      child: Text(l10n.penaltySendProof),
                    ),
                  if (actions.contains(PenaltyAction.complete))
                    FilledButton.tonal(
                      key: Key('penalty-complete-${penalty.id}'),
                      onPressed: isDeciding ? null : onComplete,
                      child: Text(l10n.penaltyComplete),
                    ),
                  if (actions.contains(PenaltyAction.waive))
                    OutlinedButton(
                      key: Key('penalty-waive-${penalty.id}'),
                      onPressed: isDeciding ? null : onWaive,
                      child: Text(l10n.penaltyWaive),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _photo(BuildContext context, String mediaId, String day, int index) {
    final l10n = AppLocalizations.of(context);
    final path = penalty.photoPath(mediaId);
    final label = l10n.penaltyPhotoLabel(
      name,
      day,
      index + 1,
      penalty.proofMediaIds.length,
    );
    return Semantics(
      button: true,
      label: label,
      onTapHint: l10n.photoEnlarge,
      child: GestureDetector(
        key: Key('penalty-photo-$mediaId'),
        onTap: () => unawaited(showProofPhoto(context, path, label)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: SizedBox.square(
            dimension: _photoSize,
            child: ProofImage(path, isSmall: true),
          ),
        ),
      ),
    );
  }
}
