import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/badges/presentation/widgets/badge_showcase.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:vow/features/profile/presentation/widgets/profile_header.dart';
import 'package:vow/features/profile/presentation/widgets/streak_card.dart';

/// S20: the signed-in user's own profile.
class ProfileScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(activeUserProvider);
    final failed = ref.watch(currentAppUserProvider).hasError;
    void edit() => context.push(AppRoutes.editProfile);
    return Scaffold(
      key: const Key('profile'),
      appBar: AppBar(
        title: Text(l10n.navProfile),
        actions: [
          IconButton(
            key: const Key('profile-settings'),
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => context.push(AppRoutes.settings),
          ),
          const NotificationBell(),
        ],
      ),
      body: user == null
          ? failed
                ? AppErrorView(
                    onRetry: () => ref.invalidate(currentAppUserProvider),
                  )
                : const ProfileSkeleton()
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                ProfileHeader(
                  user: user,
                  emptyBio: TextButton(
                    key: const Key('profile-add-bio'),
                    onPressed: edit,
                    child: Text(l10n.profileBioEmpty),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  key: const Key('profile-edit'),
                  onPressed: edit,
                  icon: const Icon(Icons.edit_rounded),
                  label: Text(l10n.profileEdit),
                ),
                const SizedBox(height: AppSpacing.lg),
                StreakCard(
                  key: const Key('global-streak'),
                  uid: user.uid,
                  timezone: user.timezone,
                ),
                const SizedBox(height: AppSpacing.xs),
                StatsGrid(stats: user.stats),
                BadgeShowcase(uid: user.uid),
              ],
            ),
    );
  }
}
