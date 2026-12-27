import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// A short burst over today's card when its proof gets approved while the
/// card is on the screen (docs/05 §6): once per check-in, never for one that
/// is approved already, and not with reduced motion.
class ApprovalCelebration extends ConsumerStatefulWidget {
  const new({required this.checkIn, required this.child, super.key});

  final CheckIn? checkIn;
  final Widget child;

  @override
  ConsumerState<ApprovalCelebration> createState() =>
      _ApprovalCelebrationState();
}

class _ApprovalCelebrationState extends ConsumerState<ApprovalCelebration>
    with TickerProviderStateMixin {
  late final _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  /// Runs while the card catches up after it was covered: its data was paused,
  /// so what arrives then did not happen in front of the user.
  late final _catchingUp = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  String? _id;
  bool _wasApproved = false;
  bool _isShown = true;

  @override
  void initState() {
    super.initState();
    _remember();
  }

  /// Whether nothing covers the card: no other route, tab or dialog.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isShown =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (isShown == _isShown) return;
    _isShown = isShown;
    if (isShown) {
      _catchingUp.forward(from: 0);
    } else {
      _burst.reset();
    }
  }

  @override
  void didUpdateWidget(ApprovalCelebration oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (id, wasApproved) = (_id, _wasApproved);
    _remember();
    final becameApproved = id != null && id == _id && !wasApproved;
    if (!becameApproved ||
        !_wasApproved ||
        !_isShown ||
        _catchingUp.isAnimating ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    // Home and the challenge have a card each.
    if (ref.read(celebratedCheckInsProvider).add(id)) _burst.forward(from: 0);
  }

  void _remember() {
    _id = widget.checkIn?.id;
    _wasApproved = widget.checkIn?.status.isApproved ?? false;
  }

  @override
  void dispose() {
    _burst.dispose();
    _catchingUp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Alive as long as a card that may add to it.
    ref.watch(celebratedCheckInsProvider);
    final color = statusColorsOf(context).approved;
    final accent = Theme.of(context).colorScheme.primary;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _burst,
                builder: (context, _) => _burst.isAnimating
                    ? CustomPaint(
                        key: const Key('approval-celebration'),
                        painter: _Confetti(_burst.value, [color, accent]),
                        child: Center(
                          child: Transform.scale(
                            scale: Curves.elasticOut.transform(_burst.value),
                            child: Icon(
                              Icons.local_fire_department_rounded,
                              size: AppSpacing.minTouchTarget,
                              color: color.withValues(
                                alpha: 1 - _burst.value * _burst.value,
                              ),
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Dots flying out of the middle.
class _Confetti extends CustomPainter {
  const new(this.progress, this.colors);

  static const _pieces = 18;

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final distance = Curves.easeOut.transform(progress) * size.width / 2;
    for (var i = 0; i < _pieces; i++) {
      final angle = 2 * pi * i / _pieces;
      final reach = distance * (i.isEven ? 1 : 0.6);
      canvas.drawCircle(
        size.center(Offset.zero) +
            Offset(cos(angle) * reach, sin(angle) * reach * 0.6),
        4,
        Paint()
          ..color = colors[i % colors.length].withValues(alpha: 1 - progress),
      );
    }
  }

  @override
  bool shouldRepaint(_Confetti old) => old.progress != progress;
}
