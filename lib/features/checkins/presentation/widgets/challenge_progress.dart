import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_calendar.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/today_card.dart';
import 'package:vow/features/reviews/presentation/providers/reviews_providers.dart';

/// The own part in a challenge that has started: what waits for the moderator,
/// today's card and the calendar.
class ChallengeProgress extends ConsumerWidget {
  const new({required this.challenge, super.key});

  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(activeUidProvider);
    if (me == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (challenge.status == ChallengeStatus.active &&
            isModerating(challenge, me))
          _QueueButton(challenge.id),
        if (isPlaying(challenge, me)) _Mine(challenge: challenge, me: me),
      ],
    );
  }
}

class _QueueButton extends ConsumerWidget {
  const new(this.challengeId);

  final String challengeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = ref.watch(pendingReviewCountProvider(challengeId)).value ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: OutlinedButton.icon(
        key: const Key('open-queue'),
        icon: const Icon(Icons.gavel_rounded),
        label: Text(count == 0 ? l10n.queueTitle : l10n.reviewsWaiting(count)),
        onPressed: () =>
            unawaited(context.push(AppRoutes.reviewQueue(challengeId))),
      ),
    );
  }
}

class _Mine extends ConsumerWidget {
  const new({required this.challenge, required this.me});

  final Challenge challenge;
  final String me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mine = ref.watch(myCheckInsProvider(challenge.id));
    final now = ref.watch(minuteClockProvider);
    final checkIns = mine.value;
    if (checkIns == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: mine.isLoading
            ? const Skeleton(height: 120, radius: AppRadius.card)
            : InlineError(
                message: failureMessage(l10n, mine.error!),
                onRetry: () =>
                    ref.invalidate(ownCheckInsOfProvider(me, challenge.id)),
              ),
      );
    }
    final card = todayCard(challenge, checkIns, me: me, now: now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (card != null)
          TodayCardView(
            challenge: challenge,
            card: card,
            week: currentWeek(challenge, checkIns, now),
            title: l10n.sectionToday,
          ),
        SectionHeader(l10n.calendarTitle),
        CheckInCalendar(calendarDays(challenge, checkIns, now)),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
