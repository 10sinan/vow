import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Whether an entrance was played. Kept by the screen, so that another tab or
/// new data does not play it again.
class Entrance {
  bool _wasPlayed = false;
}

/// Folds its items open one after the other, like the flaps of a departure
/// board (docs/05 §6). One clock for all, about a second whatever the number,
/// and only a transform changes.
class Unfolding extends StatefulWidget {
  const new({
    required this.entrance,
    required this.count,
    required this.builder,
    super.key,
  });

  final Entrance entrance;
  final int count;

  /// Wraps item `index` with the given function.
  final Widget Function(
    BuildContext context,
    Widget Function(int index, Widget child) unfold,
  )
  builder;

  @override
  State<Unfolding> createState() => _UnfoldingState();
}

class _UnfoldingState extends State<Unfolding>
    with SingleTickerProviderStateMixin {
  static const _item = 460;
  static const _longestStep = 90;
  static const _allSteps = 560;

  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _item + _allSteps),
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.entrance._wasPlayed) return;
    widget.entrance._wasPlayed = true;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _clock.value = 0;
    // Counts from the end of the first frame, which takes the longest.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _clock.forward();
    });
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// Falls down, swings a little too far and hangs still.
  static double _height(double t) {
    double gently(double t) => (1 - cos(pi * t)) / 2;
    final angle = t < 0.7
        ? -90 + 112 * gently(t / 0.7)
        : 22 * (1 - gently((t - 0.7) / 0.3));
    return cos(angle * pi / 180).clamp(0, 1);
  }

  Widget _unfold(int index, Widget child) {
    final step = widget.count < 2
        ? 0.0
        : min(_longestStep, _allSteps / (widget.count - 1)).toDouble();
    return AnimatedBuilder(
      animation: _clock,
      builder: (_, child) {
        final passed = _clock.value * (_item + _allSteps) - index * step;
        return Transform.scale(
          alignment: Alignment.topCenter,
          // Never larger than at rest: letters are then drawn once.
          scaleY: _clock.isCompleted
              ? 1
              : _height((passed / _item).clamp(0, 1)),
          child: child,
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _unfold);
}
