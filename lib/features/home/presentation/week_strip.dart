import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// This week in the challenge of the big ticket. Weeks count from its first
/// day, like the weekly target does (BR-05).
class WeekStrip extends StatelessWidget {
  const new({
    required this.challenge,
    required this.checkIns,
    required this.now,
    super.key,
  });

  final Challenge challenge;

  /// `null` while they load: then the days carry no marks.
  final List<CheckIn>? checkIns;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final settings = challenge.settings;
    final today = CalendarDay.at(now, settings.timezone);
    final (first, _) = weekOf(settings.firstDay, today);
    final states = {
      if (checkIns case final checkIns?)
        for (final d in calendarDays(challenge, checkIns, now)) d.day: d.state,
    };
    // Seven columns have no room to grow; the days are read out in full.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: [
          for (var i = 0; i < DateTime.daysPerWeek; i++)
            Expanded(
              child: _Day(
                day: first.addDays(i),
                state: states[first.addDays(i)],
                isToday: first.addDays(i) == today,
              ),
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const new({required this.day, required this.state, required this.isToday});

  final CalendarDay day;

  /// `null` outside of the challenge.
  final DayState? state;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = TicketColors.of(context);
    final color = isToday ? colors.ink : colors.onGround;
    final look = switch (state) {
      final state? => dayLook(context, state),
      null => null,
    };
    final date = ChallengeFormat.of(context).shortDay(day);
    return Semantics(
      container: true,
      label: look == null ? date : l10n.dayLabel(date, look.label),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isToday ? colors.paper : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 5, 2, 4),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  DateFormat.E(l10n.localeName).format(day.toLocalDate()),
                  style: text.labelMedium?.copyWith(color: color, height: 1.1),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${day.day}',
                  style: text.titleLarge?.copyWith(
                    fontSize: 26,
                    color: color,
                    height: 1.05,
                  ),
                ),
              ),
              SizedBox(
                height: 18,
                child: switch (state) {
                  null => null,
                  DayState.upcoming => Icon(
                    Icons.circle,
                    size: 5,
                    color: color,
                  ),
                  DayState.approved => Icon(
                    Icons.check_rounded,
                    size: 17,
                    color: isToday ? look!.color : color,
                  ),
                  _ => Icon(
                    look!.icon,
                    size: 16,
                    color: isToday ? look.color : color,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
