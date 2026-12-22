import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_stats.dart';

/// Photo, names and bio at the top of S19 and S20.
class ProfileHeader extends StatelessWidget {
  const new({required this.user, this.emptyBio, super.key});

  final AppUser user;

  /// Shown instead of a missing bio.
  final Widget? emptyBio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bio = user.bio;
    return Column(
      children: [
        UserAvatar(name: user.displayName, photoUrl: user.photoUrl, radius: 48),
        const SizedBox(height: AppSpacing.sm),
        Text(
          user.displayName,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        Text(
          '@${user.username}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (bio != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(bio, textAlign: TextAlign.center),
        ] else
          ?emptyBio,
      ],
    );
  }
}

/// Numbers kept by the server (docs/04 §3.1), two per row.
class StatsGrid extends StatelessWidget {
  const new({required this.stats, super.key});

  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget row(List<(String, int)> cells) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          for (final (label, value) in cells)
            Expanded(
              child: _Stat(label: label, value: value),
            ),
        ],
      ),
    );
    return Column(
      spacing: AppSpacing.xs,
      children: [
        row([
          (l10n.statJoined, stats.challengesJoined),
          (l10n.statWon, stats.challengesWon),
        ]),
        row([
          (l10n.statApproved, stats.totalApproved),
          (l10n.statScore, stats.totalScore),
        ]),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Text('$value', style: Theme.of(context).textTheme.titleLarge),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}

class ProfileSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const DelayedLoading(
    child: Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          Skeleton.circle(size: 96),
          Skeleton(height: 24, width: 160),
          Skeleton(height: 16, width: 100),
          Skeleton(height: 72, radius: AppRadius.card),
          Skeleton(height: 72, radius: AppRadius.card),
        ],
      ),
    ),
  );
}
