import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/admin/presentation/widgets/admin_user_tile.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';
import 'package:vow/features/friends/presentation/widgets/user_search_scaffold.dart';

/// S25: finds every account, also those that are blocked, have blocked the
/// admin, or belong to the admin.
class AdminUsersScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const UserSearchScaffold(
    key: Key('admin-user-search'),
    results: _Results.new,
  );
}

class _Results extends ConsumerWidget {
  const new(this.prefix);

  final String prefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersWithPrefixProvider(prefix));
    // Loading first: while retrying, the old error is still there.
    if (users.isLoading && !users.hasValue) return const UserListSkeleton();
    if (!users.hasValue) {
      return AppErrorView(
        message: failureMessage(AppLocalizations.of(context), users.error!),
        onRetry: () => ref.invalidate(usersWithPrefixProvider(prefix)),
      );
    }
    final found = users.requireValue;
    if (found.isEmpty) return const NoUsersFound();
    return ListView.builder(
      itemCount: found.length,
      itemBuilder: (context, i) => AdminUserTile(
        found[i],
        key: Key('user-${found[i].uid}'),
        onTap: () => unawaited(_open(context, ref, found[i].uid)),
      ),
    );
  }

  /// The account may have changed on its page, and the list is read only once.
  Future<void> _open(BuildContext context, WidgetRef ref, String uid) async {
    await context.push(AppRoutes.adminUser(uid));
    if (context.mounted) ref.invalidate(usersWithPrefixProvider(prefix));
  }
}
