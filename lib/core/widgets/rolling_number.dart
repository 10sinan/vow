import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// A number that moves when it changes: it counts up or down to the new value,
/// or, without [counts], swells for a moment. The first value just appears.
class RollingNumber extends StatefulWidget {
  const new({
    required this.value,
    required this.format,
    required this.style,
    this.counts = true,
    this.unitStyle,
    super.key,
  });

  final int value;
  final String Function(int value) format;
  final TextStyle? style;
  final bool counts;

  /// For what [format] writes around the number.
  final TextStyle? unitStyle;

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber>
    with SingleTickerProviderStateMixin {
  late final _change = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
    value: 1,
  );

  /// Late, because a stamp usually lands at the same time.
  late final _count = CurvedAnimation(
    parent: _change,
    curve: const Interval(0.45, 1, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 1.3,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.3,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 60,
    ),
  ]).chain(CurveTween(curve: const Interval(0.45, 0.8))).animate(_change);

  late int _from = widget.value;

  int get _shown => widget.counts
      ? lerpDouble(_from, widget.value, _count.value)!.round()
      : _count.value == 0
      ? _from
      : widget.value;

  @override
  void didUpdateWidget(RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _change.value = 1;
      return;
    }
    // From what can be seen, so a change on the way does not jump.
    _from = widget.counts
        ? lerpDouble(_from, oldWidget.value, _count.value)!.round()
        : oldWidget.value;
    _change.forward(from: 0);
  }

  @override
  void dispose() {
    _count.dispose();
    _change.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _change,
      builder: (context, _) {
        // Digits of one width, so that nothing next to it moves.
        final style = widget.style?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final shown = widget.format(_shown);
        final number = widget.unitStyle == null
            ? null
            : RegExp(r'[-−]?\d+').firstMatch(shown);
        final text = number == null
            ? Text(shown, maxLines: 1, style: style)
            : Text.rich(
                TextSpan(
                  style: widget.unitStyle,
                  children: [
                    TextSpan(text: shown.substring(0, number.start)),
                    TextSpan(text: number[0], style: style),
                    TextSpan(text: shown.substring(number.end)),
                  ],
                ),
                maxLines: 1,
              );
        return widget.counts
            ? text
            : ScaleTransition(scale: _scale, child: text);
      },
    ),
  );
}
