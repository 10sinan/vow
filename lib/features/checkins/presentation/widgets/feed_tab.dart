import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_tile.dart';

/// Everybody's check-ins in a challenge, the latest day first.
class FeedTab extends ConsumerWidget {
  const new({required this.challenge, super.key});

  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(activeUidProvider) ?? '';
    final feed = ref.watch(feedProvider(challenge.id));
    final provider = feedOfProvider(me, challenge.id);
    final waiting = loadingOrError(context, [
      feed,
    ], onRetry: () => ref.invalidate(provider));
    if (waiting != null) return PaperSheet(child: waiting);
    final (:items, :hasMore, :loadingMore, :moreFailure) = feed.requireValue;
    Future<void> refresh() async {
      try {
        ref.invalidate(provider);
        await ref.read(provider.future);
      } on Failure catch (failure) {
        // The list that is already there stays (docs/05 L5).
        if (context.mounted) showSnack(context, failureMessage(l10n, failure));
      }
    }

    if (items.isEmpty) {
      final card = todayCard(
        challenge,
        ref.watch(myCheckInsProvider(challenge.id)).value ?? const [],
        me: me,
        now: ref.watch(minuteClockProvider),
      );
      final isOpen = card?.state == TodayState.open;
      return RefreshIndicator(
        onRefresh: refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: PaperSheet(
                child: AppEmptyView(
                  icon: Icons.photo_library_outlined,
                  title: l10n.feedEmptyTitle,
                  description: l10n.feedEmptyBody,
                  actionLabel: isOpen ? l10n.checkInAdd : null,
                  onAction: isOpen
                      ? () => unawaited(
                          context.push(AppRoutes.addCheckIn(challenge.id)),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      );
    }
    void more() => unawaited(ref.read(provider.notifier).loadMore());
    // A page at a time, so the feed is not live: pull to refresh.
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        key: const PageStorageKey('challenge-feed'),
        padding: const EdgeInsets.fromLTRB(14, 0, 14, AppSpacing.md),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length + (hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i < items.length) {
            final c = items[i];
            final tile = CheckInTile(
              key: Key('feed-${c.id}'),
              checkIn: c,
              isActive: challenge.status == ChallengeStatus.active,
              showsFeedback: true,
              onTap: () => unawaited(context.push(AppRoutes.checkIn(c.id))),
            );
            // Grouped by day (US-08), also from one page to the next.
            return i > 0 && items[i - 1].day == c.day
                ? tile
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GroundHeading(
                        ChallengeFormat.of(context).shortDay(c.day),
                      ),
                      tile,
                    ],
                  );
          }
          if (moreFailure != null && !loadingMore) {
            return PaperCard(
              child: InlineError(
                message: failureMessage(l10n, moreFailure),
                onRetry: more,
              ),
            );
          }
          // Reaching the end asks for the next page, once.
          if (!loadingMore) {
            WidgetsBinding.instance.addPostFrameCallback((_) => more());
          }
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: CircularProgressIndicator(
                color: TicketColors.of(context).onGround,
              ),
            ),
          );
        },
      ),
    );
  }
}
