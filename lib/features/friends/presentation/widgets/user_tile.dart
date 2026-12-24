import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/widgets/friend_actions.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';

/// One user in a list. Buttons sit under the name rather than beside it, so
/// they still fit with large text (docs/05 §7).
class UserTile extends StatelessWidget {
  const new({
    required this.user,
    required this.uid,
    required this.relation,
    this.showFriends = false,
    super.key,
  });

  /// Whether to say that someone is a friend; pointless in the friends list.
  final bool showFriends;

  /// `null` if the account is gone or closed (BR-10).
  final AppUser? user;
  final String uid;
  final FriendRelation relation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final user = this.user;
    final name =
        user?.displayName ?? AppLocalizations.of(context).userUnavailable;
    return InkWell(
      key: Key('user-$uid'),
      onTap: user == null ? null : () => context.push(AppRoutes.user(uid)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            UserAvatar(name: user?.displayName ?? '', photoUrl: user?.photoUrl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: user == null ? muted : theme.textTheme.titleMedium,
                  ),
                  if (user != null) Text('@${user.username}', style: muted),
                  if (showFriends || relation != FriendRelation.friends)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxs),
                      // A tap on a disabled button must not open the profile.
                      child: GestureDetector(
                        onTap: () {},
                        excludeFromSemantics: true,
                        child: FriendActionButtons(
                          uid: uid,
                          name: name,
                          relation: relation,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            FriendMenuButton(uid: uid, name: name, relation: relation),
          ],
        ),
      ),
    );
  }
}

/// A [UserTile] that loads the user once the row is visible (D4).
class LiveUserTile extends ConsumerWidget {
  const new({required this.uid, required this.relation, super.key});

  final String uid;
  final FriendRelation relation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider(uid));
    if (!profile.hasValue) {
      if (profile.isLoading) return const UserTileSkeleton();
      return _FailedTile(
        onRetry: () => ref.invalidate(userProfileProvider(uid)),
      );
    }
    final user = profile.value;
    return UserTile(
      user: user == null || user.status.isBlocked ? null : user,
      uid: uid,
      relation: relation,
    );
  }
}

/// Could not be loaded, which is not the same as [UserTile] without a user.
class _FailedTile extends StatelessWidget {
  const new({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          const UserAvatar(name: ''),
          Expanded(child: Text(l10n.userLoadFailed)),
          IconButton(
            tooltip: l10n.retry,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class UserTileSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        Skeleton.circle(size: 48),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Skeleton(height: 16, width: 140),
              Skeleton(height: 14, width: 90),
            ],
          ),
        ),
      ],
    ),
  );
}
