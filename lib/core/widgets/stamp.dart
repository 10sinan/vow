import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_theme.dart';
import 'package:vow/app/theme/ticket_colors.dart';

/// A rubber stamp. A picture: it always has [size], whatever the text size, and
/// is not read out. What it says has to be written next to it as well.
class Stamp extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.color,
    super.key,
  });

  static const size = Size(128, 44);

  final IconData icon;

  /// In capitals already: Dart does not know that of a Turkish "i".
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.fromSize(
      size: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: TicketColors.of(context).paper,
          borderRadius: const BorderRadius.all(Radius.circular(13)),
          border: Border.all(color: color, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4.5),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              border: Border.all(color: color, width: 3.5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                child: Row(
                  children: [
                    Icon(icon, size: 24, color: color),
                    Text(
                      label,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 26,
                        height: 1.1,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
