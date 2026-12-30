import 'package:material_ui/material_ui.dart';

/// How the home screen opens (docs/05 §6): the big ticket comes out of the
/// slot step by step, the runner goes to today's day, the pile slides up. One
/// clock for all of it, and only transforms and opacity change.
class HomeEntrance {
  new(TickerProvider vsync)
    : clock = AnimationController(vsync: vsync, duration: _total);

  static const _total = Duration(milliseconds: 1900);

  /// Rows below this one come together with it.
  static const _lastStaggered = 4;

  final AnimationController clock;

  static Interval _between(int from, int to, Curve curve) => Interval(
    from / _total.inMilliseconds,
    to / _total.inMilliseconds,
    curve: curve,
  );

  /// Where the ticket is, in parts of its own height. It rests between the
  /// steps, and every step starts and ends gently.
  late final Animation<Offset> ticket = TweenSequence([
    _feed(-1.1, -0.76, 22),
    _hold(-0.76, 5),
    _feed(-0.76, -0.44, 22),
    _hold(-0.44, 5),
    _feed(-0.44, -0.16, 20),
    _hold(-0.16, 4),
    _feed(-0.16, 0.012, 14),
    _feed(0.012, 0, 8),
  ]).chain(CurveTween(curve: _between(0, 1100, Curves.linear))).animate(clock);

  static TweenSequenceItem<Offset> _feed(double from, double to, double part) =>
      TweenSequenceItem(
        tween: Tween(
          begin: Offset(0, from),
          end: Offset(0, to),
        ).chain(CurveTween(curve: Curves.easeInOutSine)),
        weight: part,
      );

  static TweenSequenceItem<Offset> _hold(double at, double part) =>
      TweenSequenceItem(tween: ConstantTween(Offset(0, at)), weight: part);

  /// From the first day (0) to today (1).
  late final Animation<double> runner = CurvedAnimation(
    parent: clock,
    curve: _between(1000, 1900, Curves.easeInOutCubic),
  );

  late final List<Animation<double>> _rows = [
    for (var i = 0; i <= _lastStaggered; i++)
      CurvedAnimation(
        parent: clock,
        curve: _between(
          450 + i * 90,
          1050 + i * 90,
          const Cubic(0.22, 1.12, 0.42, 1),
        ),
      ),
  ];

  /// The way of a row below the ticket, from 0 to 1 and a little beyond.
  Animation<double> row(int index) => _rows[index.clamp(0, _lastStaggered)];

  void dispose() => clock.dispose();
}

/// Slides a row of the pile up into its place.
class RisingRow extends StatelessWidget {
  const new({required this.way, required this.child, super.key});

  static const double _distance = 220;

  final Animation<double> way;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: way,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, _distance * (1 - way.value)),
      child: Opacity(opacity: (way.value * 2.5).clamp(0, 1), child: child),
    ),
    child: RepaintBoundary(child: child),
  );
}
