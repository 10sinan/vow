import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';
import 'package:vow/features/friends/presentation/widgets/user_search_scaffold.dart';
import 'package:vow/features/friends/presentation/widgets/user_tile.dart';

/// Finds users by the start of their username (BR-04).
class UserSearchScreen extends StatelessWidget {
  const new({super.key});

  static const Duration debounce = UserSearchScaffold.debounce;

  @override
  Widget build(BuildContext context) => UserSearchScaffold(
    key: const Key('user-search'),
    results: (prefix) => _Results(prefix: prefix),
  );
}

class _Results extends ConsumerWidget {
  const new({required this.prefix});

  final String prefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(userSearchProvider(prefix));
    final relations = ref.watch(usersByRelationProvider).value ?? const {};
    if (users.hasError) {
      return AppErrorView(
        message: failureMessage(AppLocalizations.of(context), users.error!),
        onRetry: () {
          final me = ref.read(activeUidProvider);
          if (me != null) ref.invalidate(friendshipsOfProvider(me));
          ref.invalidate(usersWithPrefixProvider(prefix));
        },
      );
    }
    if (!users.hasValue) return const UserListSkeleton();
    final found = users.requireValue;
    if (found.isEmpty) return const NoUsersFound();
    FriendRelation relationOf(String uid) => relations.entries
        .firstWhere(
          (e) => e.value.contains(uid),
          orElse: () => const MapEntry(FriendRelation.none, []),
        )
        .key;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      itemCount: found.length,
      itemBuilder: (_, i) => UserTile(
        showFriends: true,
        user: found[i],
        uid: found[i].uid,
        relation: relationOf(found[i].uid),
      ),
    );
  }
}
