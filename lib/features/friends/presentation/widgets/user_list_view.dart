import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/friends/presentation/widgets/user_tile.dart';

class UserListSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => DelayedLoading(
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      children: List.filled(5, const UserTileSkeleton()),
    ),
  );
}

/// The users in the given relations, with the four states of docs/05 §5.
class RelationListView extends ConsumerWidget {
  const new({required this.sections, required this.empty, super.key});

  /// Relation and optional header, in display order.
  final List<(FriendRelation, String?)> sections;
  final Widget empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final users = ref.watch(usersByRelationProvider);
    // Loading first: while retrying, the old error is still there.
    if (users.isLoading && !users.hasValue) return const UserListSkeleton();
    if (users.hasError && !users.hasValue) {
      return AppErrorView(
        message: failureMessage(l10n, users.error!),
        onRetry: () {
          final me = ref.read(activeUidProvider);
          if (me != null) ref.invalidate(friendshipsOfProvider(me));
        },
      );
    }
    final rows = <Widget Function()>[];
    for (final (relation, header) in sections) {
      final ids = users.requireValue[relation] ?? const [];
      if (ids.isEmpty) continue;
      if (header != null) rows.add(() => _Header(header));
      for (final uid in ids) {
        rows.add(
          () => LiveUserTile(key: ValueKey(uid), uid: uid, relation: relation),
        );
      }
    }
    if (rows.isEmpty) return empty;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      itemCount: rows.length,
      itemBuilder: (_, index) => rows[index](),
    );
  }
}

class _Header extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
