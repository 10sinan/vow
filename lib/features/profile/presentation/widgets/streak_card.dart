import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/profile/domain/entities/global_streak.dart';
import 'package:vow/features/profile/presentation/providers/streak_providers.dart';

/// The streak over all challenges on S19 and S20. It loads and fails by
/// itself, without taking the profile along.
class StreakCard extends ConsumerWidget {
  const new({required this.uid, required this.timezone, super.key});

  final String uid;

  /// Of the profile's owner: it says which day is today for them.
  final String timezone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final streak = ref.watch(globalStreakProvider(uid));
    final today = CalendarDay.at(ref.watch(minuteClockProvider), timezone);
    final value = streak.value;
    final Widget child;
    if (value != null) {
      child = MergeSemantics(
        child: Column(
          children: [
            Text(
              '${visibleStreak(value, today)}',
              style: theme.textTheme.titleLarge,
            ),
            Text(l10n.globalStreak, textAlign: TextAlign.center),
          ],
        ),
      );
    } else if (streak.isLoading) {
      return const DelayedLoading(
        child: Skeleton(height: 72, radius: AppRadius.card),
      );
    } else {
      child = Column(
        children: [
          Text(
            failureMessage(l10n, streak.error!),
            textAlign: TextAlign.center,
          ),
          TextButton(
            key: const Key('streak-retry'),
            onPressed: () => ref.invalidate(globalStreakProvider(uid)),
            child: Text(l10n.retry),
          ),
        ],
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
