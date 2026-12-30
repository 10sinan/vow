import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';

/// The big ticket. When a proof was sent, the stub that says so drops into the
/// place of the one that was torn off (docs/05 §6).
class LandingTicket extends StatefulWidget {
  const new({
    required this.id,
    required this.state,
    required this.body,
    required this.stub,
    super.key,
  });

  /// Of the challenge.
  final String id;

  /// `null` while it is not known.
  final TodayState? state;
  final Widget body;
  final Widget stub;

  @override
  State<LandingTicket> createState() => _LandingTicketState();
}

class _LandingTicketState extends State<LandingTicket>
    with SingleTickerProviderStateMixin {
  /// The place stays empty while the form fades out.
  static const _wait = 160;
  static const _fall = 520;

  late final _clock =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: _wait + _fall),
        value: 1,
      )..addStatusListener((status) {
        if (status.isCompleted) setState(() {});
      });

  @override
  void didUpdateWidget(LandingTicket oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.state;
    final wasSent =
        widget.id == oldWidget.id &&
        widget.state == TodayState.inReview &&
        (before == TodayState.open || before == TodayState.needsMoreProof);
    if (wasSent) {
      if (!MediaQuery.disableAnimationsOf(context)) _clock.forward(from: 0);
    } else if (widget.id != oldWidget.id || widget.state != before) {
      // Something else is there now.
      _clock.value = 1;
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Ticket(
    isTorn: _clock.value < 1,
    body: widget.body,
    stub: widget.stub,
    moveStub: (stub) => AnimatedBuilder(
      animation: _clock,
      builder: (context, child) {
        final t = max(
          0,
          (_clock.value * (_wait + _fall) - _wait) / _fall,
        ).toDouble();
        return Transform(
          transform: _wayOf(t),
          alignment: Alignment.center,
          child: Opacity(
            opacity: min(t * 4, 1),
            alwaysIncludeSemantics: true,
            child: child,
          ),
        );
      },
      child: stub,
    ),
  );

  /// From the upper right, a little too far, then back into place.
  static Matrix4 _wayOf(double t) {
    const landed = 0.75;
    final fall = const Cubic(0.35, 0, 0.25, 1).transform(min(t / landed, 1));
    final settle = Curves.easeInOut.transform(
      max(0, (t - landed) / (1 - landed)),
    );
    final beyond = fall * (1 - settle);
    final degrees = 24 * (1 - fall) - 2 * beyond;
    return Matrix4.translationValues(
      60 * (1 - fall),
      -130 * (1 - fall) + 7 * beyond,
      0,
    )..rotateZ(degrees * pi / 180);
  }
}
