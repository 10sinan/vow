import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/ticket_colors.dart';

/// The way from the first to the last day with a runner on it. Shows the day,
/// not the score. A picture only: the day is also written next to it.
class RouteLine extends StatefulWidget {
  const new({required this.progress, required this.entrance, super.key});

  /// How much of the challenge is over, from 0 to 1.
  final double progress;

  /// Takes the runner there when the screen opens.
  final Animation<double> entrance;

  @override
  State<RouteLine> createState() => _RouteLineState();
}

class _RouteLineState extends State<RouteLine>
    with SingleTickerProviderStateMixin {
  late final _step = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  late double _from = widget.progress;

  double get _eased => Curves.easeInOutCubic.transform(_step.value);

  @override
  void didUpdateWidget(RouteLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress == widget.progress) return;
    _from += (oldWidget.progress - _from) * _eased;
    if (MediaQuery.disableAnimationsOf(context)) {
      _step.value = 1;
    } else {
      _step.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TicketColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      // The runner moves while the ticket around it stays the same.
      child: RepaintBoundary(
        child: AspectRatio(
          aspectRatio: _RoutePainter.box.width / _RoutePainter.box.height,
          child: CustomPaint(
            painter: _RoutePainter(
              repaint: Listenable.merge([widget.entrance, _step]),
              progress: () =>
                  (_from + (widget.progress - _from) * _eased) *
                  widget.entrance.value,
              // Up and down with the steps, still at both ends.
              lift: () => sin(widget.entrance.value * pi * 5).abs() * 4,
              line: scheme.primary,
              runner: scheme.onPrimary,
              rest: colors.faded,
              paper: colors.paper,
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const new({
    required Listenable repaint,
    required this.progress,
    required this.lift,
    required this.line,
    required this.runner,
    required this.rest,
    required this.paper,
  }) : super(repaint: repaint);

  static const box = Size(240, 92);
  static const _start = Offset(14, 76);
  static const _bend = Offset(120, -2);
  static const _end = Offset(226, 76);
  static const _dots = 26;

  final double Function() progress;
  final double Function() lift;
  final Color line;
  final Color runner;
  final Color rest;
  final Color paper;

  static Offset _at(double t) => Offset.lerp(
    Offset.lerp(_start, _bend, t),
    Offset.lerp(_bend, _end, t),
    t,
  )!;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / box.width);
    final t = progress().clamp(0.0, 1.0);
    final fill = Paint()..color = rest;
    for (var i = 1; i < _dots; i++) {
      if (i / _dots > t) canvas.drawCircle(_at(i / _dots), 1.6, fill);
    }
    canvas
      ..drawCircle(_end, 6, fill..color = paper)
      ..drawCircle(
        _end,
        6,
        Paint()
          ..color = rest
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    // The first part of the curve is a curve of the same kind.
    final (at, bend) = (_at(t), Offset.lerp(_start, _bend, t)!);
    canvas
      ..drawPath(
        Path()
          ..moveTo(_start.dx, _start.dy)
          ..quadraticBezierTo(bend.dx, bend.dy, at.dx, at.dy),
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 5,
      )
      ..drawCircle(_start, 6, fill..color = line)
      ..translate(at.dx, at.dy - 8 - lift())
      ..drawCircle(Offset.zero, 21, fill)
      ..translate(1, 9)
      ..drawCircle(const Offset(5, -20), 4.6, fill..color = runner)
      ..drawPath(
        _limbs,
        Paint()
          ..color = runner
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 3.4,
      );
  }

  static final Path _limbs = Path()
    ..moveTo(2, -13)
    ..lineTo(-3, -3)
    ..moveTo(-3, -3)
    ..lineTo(5, 2)
    ..lineTo(3, 11)
    ..moveTo(-3, -3)
    ..lineTo(-8, 4)
    ..lineTo(-15, 4)
    ..moveTo(1, -11)
    ..lineTo(-8, -12)
    ..lineTo(-12, -6)
    ..moveTo(1, -11)
    ..lineTo(7, -5)
    ..lineTo(13, -7);

  @override
  bool shouldRepaint(_RoutePainter old) => true;
}
