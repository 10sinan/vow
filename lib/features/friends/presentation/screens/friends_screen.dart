import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_bell.dart';

/// S18: friends and requests.
class FriendsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final requests = ref.watch(incomingRequestCountProvider);
    void search() => context.push(AppRoutes.userSearch);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        key: const Key('friends'),
        appBar: AppBar(
          title: Text(l10n.navFriends),
          actions: [
            IconButton(
              key: const Key('friends-search'),
              tooltip: l10n.friendsFind,
              icon: const Icon(Icons.person_add_rounded),
              onPressed: search,
            ),
            const NotificationBell(),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.navFriends),
              Tab(
                key: const Key('friends-requests-tab'),
                text: requests == 0
                    ? l10n.friendsRequestsTab
                    : l10n.friendsRequestsTabCount(requests),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            RelationListView(
              sections: const [(FriendRelation.friends, null)],
              empty: AppEmptyView(
                icon: Icons.group_add_rounded,
                title: l10n.friendsEmptyTitle,
                description: l10n.friendsEmptyBody,
                actionLabel: l10n.friendsFind,
                onAction: search,
              ),
            ),
            RelationListView(
              sections: [
                (FriendRelation.incoming, l10n.requestsIncoming),
                (FriendRelation.outgoing, l10n.requestsOutgoing),
              ],
              empty: AppEmptyView(
                icon: Icons.mark_email_read_rounded,
                title: l10n.requestsEmptyTitle,
                description: l10n.requestsEmptyBody,
                actionLabel: l10n.friendsFind,
                onAction: search,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
