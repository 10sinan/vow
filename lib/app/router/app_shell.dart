import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/create_actions.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';

/// Where the (+) button sits in the bottom bar. It is not a tab.
const createItem = 2;

/// The tab behind an [item] of the bottom bar; `null` for (+).
int? branchOfItem(int item) => switch (item) {
  createItem => null,
  < createItem => item,
  _ => item - 1,
};

/// The item to highlight for a tab.
int itemOfBranch(int branch) => branch < createItem ? branch : branch + 1;

/// Bottom navigation (docs/05 §4.1). Each tab keeps its own state.
class AppShell extends ConsumerWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final requests = ref.watch(incomingRequestCountProvider);
    final invites = ref.watch(pendingInviteCountProvider);
    Widget badge(IconData icon, int count, String Function(int) label) =>
        Badge.count(
          count: count,
          isLabelVisible: count > 0,
          child: Icon(icon, semanticLabel: count > 0 ? label(count) : null),
        );
    Widget friendsIcon(IconData icon) =>
        badge(icon, requests, l10n.pendingRequestsLabel);
    Widget challengesIcon(IconData icon) =>
        badge(icon, invites, l10n.pendingInvitesLabel);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: itemOfBranch(shell.currentIndex),
        onDestinationSelected: (item) {
          final branch = branchOfItem(item);
          if (branch == null) {
            unawaited(showCreateSheet(context));
          } else {
            // Tapping the current tab goes back to its start.
            shell.goBranch(
              branch,
              initialLocation: branch == shell.currentIndex,
            );
          }
        },
        destinations: [
          NavigationDestination(
            key: const Key('nav-home'),
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            key: const Key('nav-challenges'),
            icon: challengesIcon(Icons.emoji_events_outlined),
            selectedIcon: challengesIcon(Icons.emoji_events_rounded),
            label: l10n.navChallenges,
          ),
          NavigationDestination(
            key: const Key('nav-create'),
            icon: Icon(
              Icons.add_circle_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: l10n.navCreate,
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
