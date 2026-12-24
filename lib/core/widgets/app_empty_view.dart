import 'package:material_ui/material_ui.dart';
import 'package:vow/app/theme/app_spacing.dart';

/// Empty state (docs/05 M1–M2): icon + context-specific title + description +
/// optional call to action pointing at the next step.
class AppEmptyView extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondLabel,
    this.onSecond,
    super.key,
  }) : assert(
         (actionLabel == null) == (onAction == null) &&
             (secondLabel == null) == (onSecond == null),
         'a label and its action must be given together',
       );

  final IconData icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A less prominent alternative to the action.
  final String? secondLabel;
  final VoidCallback? onSecond;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      // Large text on a small screen may need more room (docs/05 §7).
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                description!,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
            if (secondLabel != null && onSecond != null) ...[
              const SizedBox(height: AppSpacing.xs),
              OutlinedButton(onPressed: onSecond, child: Text(secondLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
