import 'dart:async';
import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/core/widgets/unfolding.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// Every day of the challenge as a coupon with what the player did (§9.2); a
/// day with a check-in opens it. A row is a week of the challenge.
class CheckInCalendar extends StatefulWidget {
  const new(
    this.days, {
    required this.today,
    required this.entrance,
    super.key,
  });

  final List<ChallengeDay> days;
  final CalendarDay today;
  final Entrance entrance;

  /// So many weeks around today at first: what there is to do today should not
  /// be far below.
  static const int _fewWeeks = 4;

  /// A calendar only a week longer is shown whole: the button would take as
  /// much room.
  static bool _isLong(int weeks) => weeks > _fewWeeks + 1;

  static const double _largestText = 1.2;

  /// Roughly, for the placeholder while it loads.
  static double heightOf(BuildContext context, int days) {
    final weeks = (days / DateTime.daysPerWeek).ceil();
    final scale = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _largestText)
        .scale(1);
    final row = 14 + 3 + _Mark._size + 44 * scale;
    return _isLong(weeks) ? _fewWeeks * row + 48 : weeks * row;
  }

  @override
  State<CheckInCalendar> createState() => _CheckInCalendarState();
}

class _CheckInCalendarState extends State<CheckInCalendar> {
  static const int _week = DateTime.daysPerWeek;

  bool _showsAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = widget.days;
    final weeks = (days.length / _week).ceil();
    const few = CheckInCalendar._fewWeeks;
    final isLong = CheckInCalendar._isLong(weeks);
    var shown = days;
    if (isLong && !_showsAll) {
      final at = days.indexWhere((d) => d.day == widget.today);
      final week = at < 0
          ? (days.isEmpty || widget.today.compareTo(days.first.day) < 0
                ? 0
                : weeks - 1)
          : at ~/ _week;
      final first = (week - 2).clamp(0, weeks - few);
      shown = days.skip(first * _week).take(few * _week).toList();
    }
    final rows = (shown.length / _week).ceil();
    return PaperCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Seven columns have no room to grow; the days are read out in full.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: CheckInCalendar._largestText,
            child: CustomPaint(
              painter: _Folds(TicketColors.of(context).perforation, rows),
              child: Unfolding(
                entrance: widget.entrance,
                count: shown.length,
                builder: (_, unfold) => Column(
                  children: [
                    for (var row = 0; row < rows; row++)
                      Row(
                        children: [
                          for (var i = row * _week; i < (row + 1) * _week; i++)
                            Expanded(
                              child: i < shown.length
                                  ? unfold(
                                      i,
                                      _Coupon(
                                        shown[i],
                                        isToday: shown[i].day == widget.today,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (isLong)
            TextButton(
              key: const Key('calendar-more'),
              onPressed: () => setState(() => _showsAll = !_showsAll),
              child: Text(
                _showsAll ? l10n.calendarShowLess : l10n.calendarShowAll,
              ),
            ),
        ],
      ),
    );
  }
}

/// The dashed lines between the coupons.
class _Folds extends CustomPainter {
  const new(this.color, this.rows);

  final Color color;
  final int rows;

  @override
  void paint(Canvas canvas, Size size) {
    const columns = DateTime.daysPerWeek;
    for (var i = 1; i < columns; i++) {
      final x = size.width * i / columns;
      paintDashes(canvas, Offset(x, 0), Offset(x, size.height), color);
    }
    for (var i = 1; i < rows; i++) {
      final y = size.height * i / rows;
      paintDashes(canvas, Offset(0, y), Offset(size.width, y), color);
    }
  }

  @override
  bool shouldRepaint(_Folds old) => old.color != color || old.rows != rows;
}

class _Coupon extends StatelessWidget {
  const new(this.day, {required this.isToday});

  final ChallengeDay day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = TicketColors.of(context);
    final checkIn = day.checkIn;
    final label = l10n.dayLabel(
      ChallengeFormat.of(context).shortDay(day.day),
      dayLook(context, day.state).label,
    );
    final isUpcoming = day.state == DayState.upcoming;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        // Read day by day, not all in one go.
        container: true,
        label: label,
        button: checkIn != null,
        excludeSemantics: true,
        onTap: checkIn == null ? null : () => _open(context, checkIn.id),
        child: Material(
          color: isToday ? colors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: InkWell(
            key: Key('day-${day.day.key}'),
            borderRadius: BorderRadius.circular(AppRadius.chip),
            onTap: checkIn == null ? null : () => _open(context, checkIn.id),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      DateFormat.E(l10n.localeName)
                          .format(day.day.toLocalDate()),
                      style: text.labelMedium?.copyWith(
                        color: isToday ? colors.paper : colors.faded,
                        height: 1.1,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${day.day.day}',
                      style: text.titleLarge?.copyWith(
                        fontSize: 28,
                        height: 1.1,
                        color: isToday
                            ? colors.paper
                            : isUpcoming
                            ? colors.faded
                            : colors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  _Mark(day.state, isToday: isToday),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, String id) =>
      unawaited(context.push(AppRoutes.checkIn(id)));
}

/// What became of the day: an approved one is punched.
class _Mark extends StatelessWidget {
  const new(this.state, {required this.isToday});

  static const double _size = 32;

  final DayState state;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = TicketColors.of(context);
    final (:icon, :color, label: _) = dayLook(context, state);
    if (state == DayState.upcoming) {
      return CustomPaint(
        size: const Size.square(_size),
        painter: _DashedRing(colors.perforation),
      );
    }
    final isPunched = state == DayState.approved;
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isToday
            ? colors.paper
            : isPunched
            ? colors.ground
            : null,
      ),
      child: Icon(
        isPunched ? Icons.check_rounded : icon,
        size: 22,
        color: isPunched && !isToday ? colors.onGround : color,
      ),
    );
  }
}

class _DashedRing extends CustomPainter {
  const new(this.color);

  static const _dashes = 10;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Path();
    for (var i = 0; i < _dashes; i++) {
      ring.addArc(
        (Offset.zero & size).deflate(1),
        2 * pi * i / _dashes,
        2 * pi / _dashes * 0.6,
      );
    }
    canvas.drawPath(
      ring,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_DashedRing old) => old.color != color;
}
