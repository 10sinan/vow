import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/status_colors.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';

/// Icon and label: colour alone never carries the meaning (docs/05 §1.3).
class ChallengeStatusLabel extends StatelessWidget {
  const new(this.status, {super.key});

  final ChallengeStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>() ?? StatusColors.light;
    final (icon, color) = switch (status) {
      ChallengeStatus.draft => (Icons.edit_note_rounded, colors.missed),
      ChallengeStatus.pending => (Icons.schedule_rounded, colors.pending),
      ChallengeStatus.active => (Icons.play_circle_rounded, colors.approved),
      ChallengeStatus.frozen => (Icons.ac_unit_rounded, colors.missed),
      ChallengeStatus.completed => (Icons.flag_rounded, colors.approved),
      ChallengeStatus.cancelled => (Icons.cancel_rounded, colors.rejected),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xxs,
      children: [
        Icon(icon, size: 18, color: color),
        Flexible(
          child: Text(
            statusLabel(AppLocalizations.of(context), status),
            style: theme.textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}

/// One challenge in a list; opens its summary.
class ChallengeCard extends StatelessWidget {
  const new(this.challenge, {super.key});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = ChallengeFormat.of(context);
    final isDraft = challenge.status == ChallengeStatus.draft;
    return _Tile(
      key: Key('challenge-${challenge.id}'),
      icon: categoryIcon(challenge.category.icon),
      title: challenge.title,
      onTap: () => context.push(AppRoutes.challenge(challenge.id)),
      children: [
        Text(format.days(challenge.settings.schedule)),
        if (!isDraft) Text(l10n.challengePlayers(challenge.participantCount)),
        ChallengeStatusLabel(challenge.status),
      ],
    );
  }
}

/// An open invite; opens the preview.
class InviteCard extends ConsumerWidget {
  const new(this.invite, {super.key});

  final ChallengeInvite invite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final inviter = ref.watch(userProfileProvider(invite.inviterId)).value;
    return _Tile(
      key: Key('invite-${invite.challengeId}'),
      icon: categoryIcon(invite.category.icon),
      title: invite.title,
      onTap: () => context.push(AppRoutes.invite(invite.challengeId)),
      children: [
        Text(
          invite.role == ChallengeRole.moderator
              ? l10n.inviteAsModerator
              : l10n.inviteAsPlayer,
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
        if (inviter != null) Text(l10n.inviteFrom(inviter.displayName)),
        Text(ChallengeFormat.of(context).days(invite.schedule)),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.children,
    super.key,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Icon(icon, size: 32, color: theme.colorScheme.primary),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    ...children,
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

/// Header above a group of cards.
class SectionHeader extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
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
