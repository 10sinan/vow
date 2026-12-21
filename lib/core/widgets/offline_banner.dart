import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';

/// Persistent "you're offline" strip (docs/05 E4). Cached content stays
/// visible underneath; connectivity detection is wired up in a later prompt.
class OfflineBanner extends StatelessWidget {
  const new({required this.isOffline, super.key});

  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    if (!isOffline) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: scheme.inverseSurface,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 18,
                  color: scheme.onInverseSurface,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  AppLocalizations.of(context).offlineBanner,
                  style: TextStyle(color: scheme.onInverseSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
