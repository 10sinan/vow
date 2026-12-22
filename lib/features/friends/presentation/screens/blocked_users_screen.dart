import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';

/// Settings > Blocked users.
class BlockedUsersScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const Key('blocked-users'),
      appBar: AppBar(title: Text(l10n.blockedUsers)),
      body: RelationListView(
        sections: const [(FriendRelation.blockedByMe, null)],
        empty: AppEmptyView(
          icon: Icons.block_rounded,
          title: l10n.blockedUsersEmptyTitle,
          description: l10n.blockedUsersEmptyBody,
        ),
      ),
    );
  }
}
