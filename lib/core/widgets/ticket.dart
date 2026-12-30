import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/ticket_colors.dart';

/// Whether the text is so large that things no longer fit side by side.
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 21;

/// A ticket in two pieces that meet at a perforated line. Both are widgets of
/// their own, so the stub can be moved without the body.
class Ticket extends StatelessWidget {
  const new({required this.body, required this.stub, super.key});

  final Widget body;
  final Widget stub;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Shadow(TicketColors.of(context).shadow),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TicketPiece.body(child: body),
        TicketPiece.stub(child: stub),
      ],
    ),
  );
}

/// The paper of one piece: rounded outside, notched where it is torn off.
class TicketPiece extends StatelessWidget {
  const new body({required this.child, super.key}) : isStub = false;
  const new stub({required this.child, super.key}) : isStub = true;

  final bool isStub;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = TicketColors.of(context);
    return CustomPaint(
      painter: _Paper(
        isStub: isStub,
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
  const new({required this.isStub, required this.paper, required this.holes});

  static const _notch = Radius.circular(13);
  static const _topCorner = Radius.circular(6);
  static const _bottomCorner = Radius.circular(22);
  static const double _holeSize = 6.4;
  static const double _holeStep = 13;

  final bool isStub;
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
    canvas.drawPath(path..close(), Paint()..color = paper);
    if (!isStub) return;
    final start = _notch.x + _holeStep / 2;
    final room = w - 2 * start;
    final count = (room / _holeStep).floor();
    if (count <= 0) return;
    final hole = Paint()..color = holes;
    for (var i = 0; i <= count; i++) {
      final x = start + room * i / count;
      canvas.drawCircle(Offset(x, 0), _holeSize / 2, hole);
    }
  }

  @override
  bool shouldRepaint(_Paper old) =>
      old.isStub != isStub || old.paper != paper || old.holes != holes;
}

/// A blurred rounded rectangle, which the GPU draws without an extra pass; the
/// outline of the ticket would need one in every frame of an animation.
class _Shadow extends CustomPainter {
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
  bool shouldRepaint(_Shadow old) => old.color != color;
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
