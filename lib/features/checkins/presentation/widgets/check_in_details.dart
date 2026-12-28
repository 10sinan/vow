import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/proof_photos.dart';
import 'package:vow/features/reviews/presentation/providers/reviews_providers.dart';

/// Everything there is to see about a check-in; the same for the player and
/// for the moderator who decides.
class CheckInDetails extends ConsumerWidget {
  const new({
    required this.checkIn,
    required this.challenge,
    this.isTextFirst = false,
    this.footer,
    super.key,
  });

  final CheckIn checkIn;
  final Challenge challenge;

  /// Puts what the player wrote above the photos. Whoever decides must not
  /// have to scroll to learn that there is something to read.
  final bool isTextFirst;

  /// Below everything else. The moderator decides without it.
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = checkIn;
    final name = memberName(
      l10n,
      ref.watch(participantsProvider(c.challengeId)).value,
      c.userId,
    );
    final day = ChallengeFormat.of(context).shortDay(c.day);
    final note = c.note;
    final appealReason = c.appealReason;
    // A missed day has no proof and nothing was decided about it.
    final isMissed = c.status == CheckInStatus.missed;
    final points = c.pointsAwarded;
    final photos = [
      if (!isMissed) ...[
        ProofGallery(checkIn: c, name: name, day: day),
        const SizedBox(height: AppSpacing.sm),
      ],
    ];
    final written = [
      if (note != null) ...[SectionHeader(l10n.checkInNote), Text(note)],
      if (appealReason != null) ...[
        SectionHeader(l10n.checkInAppealReason),
        Text(appealReason),
      ],
    ];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (!isTextFirst) ...photos,
        Text(
          name.isEmpty ? day : l10n.checkInOf(name, day),
          style: theme.textTheme.titleLarge,
        ),
        Text(challenge.title),
        const SizedBox(height: AppSpacing.xs),
        CheckInState(checkIn: c, challenge: challenge),
        if (points != null)
          Text(l10n.checkInPoints(points > 0 ? '+$points' : '$points')),
        ...written,
        if (isTextFirst) ...[const SizedBox(height: AppSpacing.md), ...photos],
        if (!isMissed) _History(checkIn: c, challenge: challenge),
        ?footer,
      ],
    );
  }
}

/// Where a check-in stands and how long the current step takes.
class CheckInState extends ConsumerWidget {
  const new({required this.checkIn, required this.challenge, super.key});

  final CheckIn checkIn;
  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(minuteClockProvider);
    final me = ref.watch(activeUidProvider) ?? '';
    final c = checkIn;
    final isOverdue = c.isOverdue(now);
    final active = challenge.status == ChallengeStatus.active;
    final isRejected = c.status == CheckInStatus.rejected;
    final canAppeal = checkInActions(
      c,
      challenge,
      me: me,
      now: now,
    ).contains(CheckInAction.appeal);
    final deadline = c.deadline;
    final left = deadline == null || isOverdue || !active
        ? null
        : durationText(l10n, deadline.difference(now));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nothing is settled while the challenge is frozen (§11).
        StatusRow(
          statusLook(context, c.status, isOverdue: isOverdue && active),
        ),
        if (left != null && canAppeal)
          Text(l10n.appealTimeLeft(left))
        else if (left != null && !isRejected)
          Text(l10n.timeLeft(left))
        else if (isRejected && c.userId == me && active)
          Text(l10n.checkInFinal),
      ],
    );
  }
}

class _History extends ConsumerWidget {
  const new({required this.checkIn, required this.challenge});

  final CheckIn checkIn;
  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = checkIn;
    final history = ref.watch(reviewHistoryProvider(c.challengeId, c.id));
    final entries = history.value;
    if (entries != null && entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.checkInHistory),
        if (entries != null)
          for (final e in entries) _entry(context, ref, e)
        else if (history.isLoading)
          const Skeleton(height: 48)
        else
          InlineError(
            message: failureMessage(l10n, history.error!),
            onRetry: () {
              final me = ref.read(activeUidProvider);
              if (me == null) return;
              ref.invalidate(reviewHistoryOfProvider(me, c.challengeId, c.id));
            },
          ),
      ],
    );
  }

  Widget _entry(BuildContext context, WidgetRef ref, CheckInReview entry) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final at = entry.createdAt;
    final reason = entry.reason;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              decisionLabel(l10n, entry.decision),
              style: theme.textTheme.titleSmall,
            ),
            // The reason of an appeal has its own section.
            if (reason != null && entry.decision != ReviewDecision.appeal)
              Text(reason),
            if (at != null)
              Text(
                ChallengeFormat.of(context).start(
                  at,
                  challenge.settings.timezone,
                  ref.watch(deviceTimezoneProvider).value,
                ),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
