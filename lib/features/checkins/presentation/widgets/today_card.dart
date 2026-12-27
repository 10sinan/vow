import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/widgets/approval_celebration.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// What there is to do today in one challenge (§9.1).
class TodayCardView extends ConsumerWidget {
  const new({
    required this.challenge,
    required this.card,
    required this.title,
    this.week,
    super.key,
  });

  final Challenge challenge;
  final TodayCard card;
  final WeekProgress? week;

  /// The challenge on the home screen, "Today" on that of the challenge.
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(minuteClockProvider);
    final (:state, :checkIn, :until) = card;
    final week = this.week;
    final isOpen = state == TodayState.open;
    final isMoreProof = state == TodayState.needsMoreProof;
    final left = until == null
        ? null
        : durationText(l10n, until.difference(now));
    final look = checkIn != null
        ? switch (state) {
            TodayState.appealed when !checkIn.isOverdue(now) => (
              icon: Icons.balance_rounded,
              color: statusColorsOf(context).pending,
              label: l10n.todayAppealed,
            ),
            _ => statusLook(
              context,
              checkIn.status,
              isOverdue: checkIn.isOverdue(now),
            ),
          }
        : switch (state) {
            TodayState.notOpenYet => (
              icon: Icons.schedule_rounded,
              color: theme.colorScheme.outline,
              label: l10n.todayOpensAt(
                ChallengeFormat.of(context).clock(
                  until!,
                  challenge.settings.timezone,
                  ref.watch(deviceTimezoneProvider).value,
                ),
              ),
            ),
            TodayState.weekComplete => (
              icon: Icons.check_circle_rounded,
              color: statusColorsOf(context).approved,
              label: l10n.todayWeekComplete,
            ),
            TodayState.open => (
              icon: Icons.timer_outlined,
              color: theme.colorScheme.primary,
              label: l10n.timeLeft(left!),
            ),
            _ => (
              icon: Icons.timer_off_outlined,
              color: statusColorsOf(context).missed,
              label: l10n.todayClosed,
            ),
          };
    return ApprovalCelebration(
      checkIn: checkIn,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // Without a check-in there is only the button.
          onTap: checkIn == null
              ? null
              : () => unawaited(context.push(AppRoutes.checkIn(checkIn.id))),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xxs,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                StatusRow(look),
                if (checkIn != null && left != null)
                  Text(
                    isMoreProof
                        ? l10n.timeLeft(left)
                        : l10n.appealTimeLeft(left),
                  ),
                if (week != null)
                  Text(l10n.weekProgress(week.done, week.target)),
                if (isOpen)
                  FilledButton.icon(
                    key: Key('check-in-${challenge.id}'),
                    onPressed: () => unawaited(
                      context.push(AppRoutes.addCheckIn(challenge.id)),
                    ),
                    icon: const Icon(Icons.add_a_photo_rounded),
                    label: Text(l10n.checkInAdd),
                  ),
                // Not once the time is up.
                if (isMoreProof && left != null)
                  FilledButton.icon(
                    key: Key('add-proof-${challenge.id}'),
                    onPressed: () => unawaited(
                      context.push(AppRoutes.editCheckIn(checkIn!.id)),
                    ),
                    icon: const Icon(Icons.add_a_photo_rounded),
                    label: Text(l10n.checkInAddProof),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
