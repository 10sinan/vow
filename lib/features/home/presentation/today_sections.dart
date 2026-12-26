import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_tile.dart';
import 'package:vow/features/checkins/presentation/widgets/today_card.dart';
import 'package:vow/features/reviews/presentation/providers/reviews_providers.dart';

/// What the running challenges ask for today. Every card loads and fails on
/// its own (modules/checkins-review §9).
class TodaySections extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayCardsProvider);
    final questions = ref.watch(needsMyAnswerProvider);
    final reviews = [
      for (final c in ref.watch(moderatedChallengesProvider))
        (challenge: c, count: ref.watch(pendingReviewCountProvider(c.id))),
    ];
    // Nothing is said while it loads or if nothing waits.
    final waiting = [
      for (final r in reviews)
        if ((r.count.value ?? 0) > 0 ||
            (r.count.hasError && !r.count.isLoading && !r.count.hasValue))
          r,
    ];
    void retry(void Function(String uid) invalidate) {
      final me = ref.read(activeUidProvider);
      if (me != null) invalidate(me);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (questions.isNotEmpty) SectionHeader(l10n.sectionNeedsAnswer),
        for (final (:challenge, :checkIn) in questions)
          CheckInTile(
            key: Key('answer-${checkIn.id}'),
            checkIn: checkIn,
            title: challenge.title,
            showsTimeLeft: true,
            onTap: () => unawaited(context.push(AppRoutes.checkIn(checkIn.id))),
          ),
        if (today.isNotEmpty) SectionHeader(l10n.sectionToday),
        for (final (:challenge, :today) in today)
          if (today.value case (:final card, :final week)?)
            TodayCardView(
              key: Key('today-${challenge.id}'),
              challenge: challenge,
              card: card,
              week: week,
              title: challenge.title,
            )
          else if (today.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Skeleton(height: 120, radius: AppRadius.card),
            )
          else
            _FailedCard(
              challenge: challenge,
              error: today.error!,
              onRetry: () => retry(
                (me) =>
                    ref.invalidate(recentCheckInsOfProvider(me, challenge.id)),
              ),
            ),
        if (waiting.isNotEmpty) SectionHeader(l10n.sectionReviews),
        for (final (:challenge, :count) in waiting)
          if (count.value case final count?)
            Card(
              margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                key: Key('reviews-${challenge.id}'),
                leading: const Icon(Icons.gavel_rounded),
                title: Text(challenge.title),
                subtitle: Text(l10n.reviewsWaiting(count)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => unawaited(
                  context.push(AppRoutes.reviewQueue(challenge.id)),
                ),
              ),
            )
          else
            _FailedCard(
              challenge: challenge,
              error: count.error!,
              onRetry: () => retry(
                (me) => ref.invalidate(reviewQueueOfProvider(me, challenge.id)),
              ),
            ),
      ],
    );
  }
}

class _FailedCard extends StatelessWidget {
  const new({
    required this.challenge,
    required this.error,
    required this.onRetry,
  });

  final Challenge challenge;
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(challenge.title, style: Theme.of(context).textTheme.titleMedium),
          InlineError(
            message: failureMessage(AppLocalizations.of(context), error),
            onRetry: onRetry,
          ),
        ],
      ),
    ),
  );
}
