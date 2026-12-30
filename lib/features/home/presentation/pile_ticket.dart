import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/widgets/ticket.dart';

/// Which paper a ticket of the pile is made of.
enum PilePaper { first, second, invite }

/// A ticket of which only the upper edge shows, as the next one lies on it.
class PileTicket extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.onTap,
    this.paper = PilePaper.first,
    this.isLast = false,
    this.details = const [],
    this.trailing,
    this.isTrailingBelow = false,
    this.action,
    super.key,
  });

  /// How far the paper goes on below the next ticket.
  static const double _overlap = 14;

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final PilePaper paper;

  /// Nothing lies on it.
  final bool isLast;
  final List<Widget> details;

  /// The state, on the right if there is room.
  final Widget? trailing;

  /// Always so when the text is large or there is a button.
  final bool isTrailingBelow;

  /// A button of its own.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TicketColors.of(context);
    final (color, ink, faded) = switch (paper) {
      PilePaper.first => (colors.paper, colors.ink, colors.faded),
      PilePaper.second => (colors.secondPaper, colors.ink, colors.faded),
      PilePaper.invite => (colors.invite, colors.onInvite, colors.onInvite),
    };
    final isStacked =
        isTrailingBelow || action != null || hasLargeText(context);
    final trailing = this.trailing == null
        ? null
        : DefaultTextStyle.merge(
            style: TextStyle(color: ink),
            child: this.trailing!,
          );
    return CustomPaint(
      painter: _PilePainter(color, colors.shadow, isLast: isLast),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 8),
              child: Row(
                spacing: 11,
                children: [
                  Icon(icon, size: 28, color: ink),
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: faded,
                        fontSize: 14,
                        height: 1.25,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: ink,
                              height: 1.2,
                            ),
                          ),
                          ...details,
                          if (isStacked) ?trailing,
                        ],
                      ),
                    ),
                  ),
                  if (!isStacked && trailing != null)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 118),
                      child: trailing,
                    ),
                  ?action,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PilePainter extends CustomPainter {
  const new(this.color, this.shadow, {required this.isLast});

  final Color color;
  final Color shadow;
  final bool isLast;

  @override
  void paint(Canvas canvas, Size size) {
    final paper = RRect.fromLTRBAndCorners(
      0,
      0,
      size.width,
      size.height + (isLast ? 0 : PileTicket._overlap),
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isLast ? 18 : 6),
      bottomRight: Radius.circular(isLast ? 18 : 6),
    );
    canvas
      // Up, onto the ticket behind it.
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(5, -3, size.width - 5, size.height),
          const Radius.circular(18),
        ),
        Paint()
          ..color = shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawRRect(paper, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PilePainter old) =>
      old.color != color || old.shadow != shadow || old.isLast != isLast;
}

/// "Invite", in a dashed frame.
class DashedChip extends StatelessWidget {
  const new({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = TicketColors.of(context).onInvite;
    return CustomPaint(
      painter: _Dashes(color),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xxs,
          children: [
            Icon(icon, size: 18, color: color),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dashes extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(9),
        ).deflate(1),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in outline.computeMetrics()) {
      final step = metric.length / (metric.length / 8).round();
      for (var at = 0.0; at < metric.length; at += step) {
        canvas.drawPath(metric.extractPath(at, at + step * 0.6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color;
}
