import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/app_empty_view.dart';

/// The sheet behind the (+) button (docs/05 §4.1).
Future<void> showCreateSheet(BuildContext context) async {
  final route = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                key: const Key('create-challenge'),
                leading: const Icon(Icons.add_circle_outline_rounded),
                title: Text(l10n.challengeCreate),
                onTap: () => Navigator.of(context).pop(AppRoutes.newChallenge),
              ),
              ListTile(
                key: const Key('join-with-code'),
                leading: const Icon(Icons.pin_rounded),
                title: Text(l10n.challengeJoinWithCode),
                onTap: () => Navigator.of(context).pop(AppRoutes.join),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (route != null && context.mounted) await context.push<void>(route);
}

/// "Nothing here yet" with the two ways to a first challenge.
class NoChallengesView extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    this.icon = Icons.emoji_events_rounded,
    super.key,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyView(
      icon: icon,
      title: title,
      description: body,
      actionLabel: l10n.challengeCreate,
      onAction: () => context.push(AppRoutes.newChallenge),
      secondLabel: l10n.challengeJoinWithCode,
      onSecond: () => context.push(AppRoutes.join),
    );
  }
}
