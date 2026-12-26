import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// Every day of the challenge with what the player did (§9.2); a day with a
/// check-in opens it.
class CheckInCalendar extends StatelessWidget {
  const new(this.days, {super.key});

  final List<ChallengeDay> days;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xxs,
    runSpacing: AppSpacing.xxs,
    children: [for (final day in days) _Day(day)],
  );
}

class _Day extends StatelessWidget {
  const new(this.day);

  final ChallengeDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (:icon, :color, :label) = dayLook(context, day.state);
    final checkIn = day.checkIn;
    final text = l10n.dayLabel(
      ChallengeFormat.of(context).shortDay(day.day),
      label,
    );
    return Tooltip(
      message: text,
      excludeFromSemantics: true,
      child: Semantics(
        // Read day by day, not all in one go.
        container: true,
        label: text,
        button: checkIn != null,
        excludeSemantics: true,
        onTap: checkIn == null ? null : () => _open(context, checkIn.id),
        child: InkWell(
          key: Key('day-${day.day.key}'),
          borderRadius: BorderRadius.circular(AppRadius.chip),
          onTap: checkIn == null ? null : () => _open(context, checkIn.id),
          child: Container(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.all(AppSpacing.xxs),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.chip),
              border: Border.all(
                color: day.state == DayState.today
                    ? scheme.primary
                    : scheme.outlineVariant,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${day.day.day}'),
                Icon(icon, size: 18, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, String id) =>
      unawaited(context.push(AppRoutes.checkIn(id)));
}
