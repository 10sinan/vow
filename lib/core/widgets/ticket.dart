import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';

/// Whether the text is so large that things no longer fit side by side.
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 21;

/// A ticket in two pieces that meet at a perforated line. Both are widgets of
/// their own, so the stub can be moved without the body.
class Ticket extends StatelessWidget {
  const new({
    required this.body,
    required this.stub,
    this.isTorn = false,
    this.moveStub = _stay,
    super.key,
  });

  final Widget body;
  final Widget stub;

  /// Whether the stub is not in its place, see [moveStub].
  final bool isTorn;

  /// Wraps the stub, to move it.
  final Widget Function(Widget stub) moveStub;

  static Widget _stay(Widget stub) => stub;

  @override
  Widget build(BuildContext context) {
    final shadow = TicketShadow(TicketColors.of(context).shadow);
    // Each piece has its own shadow while they are apart.
    Widget piece(Widget child) => RepaintBoundary(
      child: CustomPaint(painter: isTorn ? shadow : null, child: child),
    );
    return CustomPaint(
      painter: isTorn ? null : shadow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          piece(TicketPiece.body(isTorn: isTorn, child: body)),
          moveStub(piece(TicketPiece.stub(isTorn: isTorn, child: stub))),
        ],
      ),
    );
  }
}

/// The paper of one piece: rounded outside, notched where it is torn off.
class TicketPiece extends StatelessWidget {
  const new body({required this.child, this.isTorn = false, super.key})
    : isStub = false;
  const new stub({required this.child, this.isTorn = false, super.key})
    : isStub = true;

  final bool isStub;

  /// Whether the pieces move apart: each has its own half of the holes then.
  final bool isTorn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = TicketColors.of(context);
    return CustomPaint(
      painter: _Paper(
        isStub: isStub,
        isTorn: isTorn,
        paper: colors.paper,
        // The holes show what is behind the ticket.
        holes: colors.ground,
      ),
      // For the ink of buttons and taps.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class _Paper extends CustomPainter {
  const new({
    required this.isStub,
    required this.isTorn,
    required this.paper,
    required this.holes,
  });

  static const _notch = Radius.circular(13);
  static const _topCorner = Radius.circular(6);
  static const _bottomCorner = Radius.circular(22);
  static const double _holeSize = 6.4;
  static const double _holeStep = 13;

  final bool isStub;
  final bool isTorn;
  final Color paper;
  final Color holes;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final path = Path();
    if (isStub) {
      path
        ..moveTo(_notch.x, 0)
        ..lineTo(w - _notch.x, 0)
        ..arcToPoint(Offset(w, _notch.y), radius: _notch, clockwise: false)
        ..lineTo(w, h - _bottomCorner.y)
        ..arcToPoint(Offset(w - _bottomCorner.x, h), radius: _bottomCorner)
        ..lineTo(_bottomCorner.x, h)
        ..arcToPoint(Offset(0, h - _bottomCorner.y), radius: _bottomCorner)
        ..lineTo(0, _notch.y)
        ..arcToPoint(Offset(_notch.x, 0), radius: _notch, clockwise: false);
    } else {
      path
        ..moveTo(_topCorner.x, 0)
        ..lineTo(w - _topCorner.x, 0)
        ..arcToPoint(Offset(w, _topCorner.y), radius: _topCorner)
        ..lineTo(w, h - _notch.y)
        ..arcToPoint(Offset(w - _notch.x, h), radius: _notch, clockwise: false)
        ..lineTo(_notch.x, h)
        ..arcToPoint(Offset(0, h - _notch.y), radius: _notch, clockwise: false)
        ..lineTo(0, _topCorner.y)
        ..arcToPoint(Offset(_topCorner.x, 0), radius: _topCorner);
    }
    path.close();
    final paint = Paint()..color = paper;
    final holes = Path();
    final start = _notch.x + _holeStep / 2;
    final room = w - 2 * start;
    final count = (room / _holeStep).floor();
    for (var i = 0; count > 0 && i <= count; i++) {
      holes.addOval(
        Rect.fromCircle(
          center: Offset(start + room * i / count, isStub ? 0 : h),
          radius: _holeSize / 2,
        ),
      );
    }
    if (isTorn) {
      // Real holes, as there is more than the ground behind them now.
      canvas.drawPath(
        Path.combine(PathOperation.difference, path, holes),
        paint,
      );
      return;
    }
    canvas.drawPath(path, paint);
    if (isStub) canvas.drawPath(holes, Paint()..color = this.holes);
  }

  @override
  bool shouldRepaint(_Paper old) =>
      old.isStub != isStub ||
      old.isTorn != isTorn ||
      old.paper != paper ||
      old.holes != holes;
}

/// A blurred rounded rectangle, which the GPU draws without an extra pass; the
/// outline of the ticket would need one in every frame of an animation.
class TicketShadow extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(10, 16, size.width - 10, size.height + 8),
      const Radius.circular(22),
    ),
    Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
  );

  @override
  bool shouldRepaint(TicketShadow old) => old.color != color;
}

/// A sheet of paper on the coloured ground, for what is not a ticket: loading,
/// errors and empty screens.
class PaperSheet extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
    child: Material(
      color: TicketColors.of(context).paper,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

/// A heading directly on the coloured ground.
class GroundHeading extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: AppSpacing.xs),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(color: TicketColors.of(context).onGround, height: 1),
      ),
    ),
  );
}

/// A rounded piece of paper in a list on the coloured ground.
class PaperCard extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: TicketColors.of(context).paper,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// A dashed line along the bottom of what it paints on, where paper can be
/// torn.
class DashedEdge extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => paintDashes(
    canvas,
    Offset(0, size.height - 1),
    Offset(size.width, size.height - 1),
    color,
  );

  @override
  bool shouldRepaint(DashedEdge old) => old.color != color;
}

/// A dashed line from [from] to [to], in one call.
void paintDashes(Canvas canvas, Offset from, Offset to, Color color) {
  const step = 9.0;
  final way = to - from;
  final count = (way.distance / step).floor();
  if (count <= 0) return;
  final path = Path();
  for (var i = 0; i < count; i++) {
    final start = from + way * ((i + 0.2) / count);
    final end = from + way * ((i + 0.8) / count);
    path
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
  }
  canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );
}

/// An outlined button directly on the coloured ground: made of paper.
ButtonStyle paperButton(BuildContext context) {
  final colors = TicketColors.of(context);
  return OutlinedButton.styleFrom(
    backgroundColor: colors.paper,
    foregroundColor: colors.ink,
    side: BorderSide.none,
  );
}

/// Cards of the app made of the same paper as the tickets, for screens with
/// the coloured ground.
class PaperCards extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => CardTheme(
    data: CardTheme.of(context).copyWith(
      color: TicketColors.of(context).paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    child: child,
  );
}
