import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/badges/presentation/widgets/badge_showcase.dart';
import 'package:vow/features/challenges/presentation/widgets/shared_challenges.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/friends/presentation/widgets/friend_actions.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';
import 'package:vow/features/profile/presentation/widgets/profile_header.dart';
import 'package:vow/features/profile/presentation/widgets/streak_card.dart';

/// S19: someone else's profile.
class UserProfileScreen extends ConsumerWidget {
  const new({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(userProfileProvider(uid));
    final relation = ref.watch(relationWithProvider(uid));
    final user = profile.value;

    final Widget body;
    Widget? menu;
    // Cached data stays on screen when a refresh fails (docs/05 L5).
    final error = profile.hasValue ? null : profile.error;
    final relationError = relation.hasValue ? null : relation.error;
    // Both are needed: whether the profile may be shown depends on the
    // relation (D3). While retrying, the old error is still there.
    if ((profile.isLoading && !profile.hasValue) ||
        (relation.isLoading && !relation.hasValue)) {
      body = const ProfileSkeleton();
    } else if (error != null || relationError != null) {
      body = AppErrorView(
        message: failureMessage(l10n, (error ?? relationError)!),
        onRetry: () {
          final me = ref.read(activeUidProvider);
          if (me != null) ref.invalidate(friendshipsOfProvider(me));
          ref.invalidate(userProfileProvider(uid));
        },
      );
    } else if (user == null ||
        !user.isProfileComplete ||
        user.status.isBlocked ||
        relation.requireValue == FriendRelation.blockedByThem) {
      body = AppEmptyView(
        icon: Icons.person_off_rounded,
        title: l10n.userNotFound,
        description: l10n.userNotFoundBody,
      );
    } else {
      menu = FriendMenuButton(
        uid: uid,
        name: user.displayName,
        relation: relation.requireValue,
      );
      body = ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          ProfileHeader(user: user),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: FriendActionButtons(
              uid: uid,
              name: user.displayName,
              relation: relation.requireValue,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          StreakCard(
            key: const Key('global-streak'),
            uid: uid,
            timezone: user.timezone,
          ),
          const SizedBox(height: AppSpacing.xs),
          StatsGrid(stats: user.stats),
          BadgeShowcase(uid: uid),
          SharedChallenges(uid: uid),
        ],
      );
    }
    return Scaffold(
      key: const Key('user-profile'),
      appBar: AppBar(title: Text(l10n.navProfile), actions: [?menu]),
      body: body,
    );
  }
}
