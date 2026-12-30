import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// How today's card tells its state, and how long the player can still answer;
/// the same wherever it is drawn (§9.1).
({StatusLook look, String? left}) todayLook(
  BuildContext context,
  WidgetRef ref,
  Challenge challenge,
  TodayCard card,
) {
  final l10n = AppLocalizations.of(context);
  final scheme = Theme.of(context).colorScheme;
  final now = ref.watch(minuteClockProvider);
  final (:state, :checkIn, :until) = card;
  final left = until == null ? null : durationText(l10n, until.difference(now));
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
            color: scheme.outline,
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
            color: scheme.primary,
            label: l10n.timeLeft(left!),
          ),
          _ => (
            icon: Icons.timer_off_outlined,
            color: statusColorsOf(context).missed,
            label: l10n.todayClosed,
          ),
        };
  return (
    look: look,
    left: checkIn == null || left == null
        ? null
        : state == TodayState.needsMoreProof
        ? l10n.timeLeft(left)
        : l10n.appealTimeLeft(left),
  );
}
