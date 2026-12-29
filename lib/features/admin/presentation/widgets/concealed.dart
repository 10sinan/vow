import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';

/// Something that was reported, blurred until the admin wants to see it
/// (modules/admin §8.3).
class Concealed extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<Concealed> createState() => _ConcealedState();
}

class _ConcealedState extends State<Concealed> {
  bool _isShown = false;

  @override
  Widget build(BuildContext context) {
    if (_isShown) return widget.child;
    void reveal() => setState(() => _isShown = true);
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ExcludeSemantics(
            child: IgnorePointer(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: widget.child,
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              color: scheme.surface.withValues(alpha: 0.4),
              child: InkWell(
                key: const Key('reveal'),
                onTap: reveal,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(AppSpacing.xs),
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Text(
                      AppLocalizations.of(context).adminReveal,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
