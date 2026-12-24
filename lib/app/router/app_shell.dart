import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';

/// Bottom navigation (docs/05 §4.1). Each tab keeps its own state. Duels and
/// the (+) button join with Prompt 05.
class AppShell extends ConsumerWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final requests = ref.watch(incomingRequestCountProvider);
    Widget friendsIcon(IconData icon) => Badge.count(
      count: requests,
      isLabelVisible: requests > 0,
      child: Icon(
        icon,
        semanticLabel: requests > 0
            ? l10n.pendingRequestsLabel(requests)
            : null,
      ),
    );
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Tapping the current tab goes back to its start.
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        destinations: [
          NavigationDestination(
            key: const Key('nav-home'),
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            key: const Key('nav-friends'),
            icon: friendsIcon(Icons.group_outlined),
            selectedIcon: friendsIcon(Icons.group_rounded),
            label: l10n.navFriends,
          ),
          NavigationDestination(
            key: const Key('nav-profile'),
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
