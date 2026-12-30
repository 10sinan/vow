import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/widgets/ticket.dart';

/// A ticket whose stub is torn off along the holes and flies away (docs/05
/// §6). The body scrolls above the stub, which stays in sight; with large text
/// there is no room for that, and the ticket scrolls as a whole.
///
/// Only the painting changes while it plays: the stub is one layer that is
/// moved, nothing is laid out again.
class TearOffTicket extends StatelessWidget {
  const new({
    required this.body,
    required this.stub,
    required this.tear,
    required this.isTorn,
    super.key,
  });

  static const duration = Duration(milliseconds: 1060);

  /// How much of [tear] the stub can be seen for; the screen need not wait for
  /// the rest.
  static const seen = 0.87;

  final Widget body;
  final Widget stub;

  /// 0 whole, 1 gone.
  final Animation<double> tear;

  /// Whether [tear] has started.
  final bool isTorn;

  @override
  Widget build(BuildContext context) {
    final shadow = TicketShadow(TicketColors.of(context).shadow);
    final height = MediaQuery.sizeOf(context).height;
    final isWhole = hasLargeText(context);
    final paper = RepaintBoundary(
      child: CustomPaint(
        painter: shadow,
        child: TicketPiece.body(
          isTorn: isTorn,
          child: isWhole ? body : SingleChildScrollView(child: body),
        ),
      ),
    );
    final ticket = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isWhole) paper else Flexible(child: paper),
        AnimatedBuilder(
          animation: tear,
          builder: (context, child) => Transform(
            transform: _wayOf(tear.value, height),
            alignment: Alignment.center,
            child: child,
          ),
          child: RepaintBoundary(
            child: CustomPaint(
              painter: shadow,
              child: TicketPiece.stub(isTorn: isTorn, child: stub),
            ),
          ),
        ),
      ],
    );
    return isWhole ? SingleChildScrollView(child: ticket) : ticket;
  }

  /// Comes loose with a wiggle, rests for a moment, then spins off over the
  /// top of the screen. Both parts begin and end without a jolt.
  static Matrix4 _wayOf(double t, double height) {
    const loose = 0.4;
    final pull = Curves.easeInOut.transform(min(t / loose, 1));
    final flight = t <= loose
        ? 0.0
        : const Cubic(0.4, 0, 0.8, 0.6).transform((t - loose) / (1 - loose));
    final wiggle = -5 * sin(pi * pull) * (1 - pull);
    final degrees = 9 * pull * pull + wiggle + 400 * flight;
    final scale = 1 - 0.6 * flight;
    return Matrix4.translationValues(
        8 * pull + 140 * flight,
        // Far enough to be gone from wherever it started.
        26 * pull - (height + 150) * flight,
        0,
      )
      ..rotateZ(degrees * pi / 180)
      ..scaleByDouble(scale, scale, 1, 1);
  }
}
