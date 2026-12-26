import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/presentation/providers/challenge_controllers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_actions.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_terms.dart';
import 'package:vow/features/challenges/presentation/widgets/wizard_fields.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';

/// Tells the owner that a running challenge has no moderator, and lets them
/// ask a friend (modules/checkins-review BR-17).
class NewModeratorCard extends ConsumerWidget {
  const new({
    required this.challenge,
    required this.participants,
    required this.invites,
    super.key,
  });

  final Challenge challenge;
  final List<ChallengeParticipant> participants;

  /// `null` while they load.
  final List<ChallengeInvite>? invites;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAsked =
        invites?.any(
          (i) =>
              i.inviteeId == challenge.moderatorId &&
              i.role == ChallengeRole.moderator &&
              i.isPending,
        ) ??
        false;
    final busy = ref.watch(challengeControllerProvider(challenge.id)).isLoading;
    return NoticeCard(
      key: const Key('moderator-gone'),
      icon: Icons.gavel_rounded,
      title: l10n.moderatorGoneTitle,
      body: isAsked ? l10n.moderatorAskedBody : l10n.moderatorGoneBody,
      actionLabel: isAsked
          ? l10n.moderatorAskAnother
          : l10n.moderatorNeededTitle,
      onAction: busy ? null : () => unawaited(_choose(context)),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final runner = ChallengeActionRunner.of(context, challenge.id);
    final uid = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _FriendSheet(
        without: {
          challenge.moderatorId,
          for (final p in participants) p.userId,
        },
      ),
    );
    if (uid == null) return;
    await runner.run(
      (controller) => controller.replaceModerator(uid),
      done: l10n.inviteSent,
    );
  }
}

class _FriendSheet extends ConsumerWidget {
  const new({required this.without});

  final Set<String> without;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final relations = ref.watch(usersByRelationProvider);
    final friends = [
      for (final uid
          in relations.value?[FriendRelation.friends] ?? const <String>[])
        if (!without.contains(uid)) uid,
    ];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              l10n.moderatorNeededTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            if (!relations.hasValue && relations.isLoading)
              const Skeleton(height: 56)
            else if (!relations.hasValue)
              AppErrorView(
                message: failureMessage(l10n, relations.error!),
                onRetry: () {
                  final me = ref.read(activeUidProvider);
                  if (me != null) ref.invalidate(friendshipsOfProvider(me));
                },
              )
            else if (friends.isEmpty) ...[
              Text(l10n.moderatorNobodyTitle),
              Text(l10n.moderatorNobodyBody),
            ] else ...[
              Text(l10n.moderatorPickBody),
              for (final uid in friends)
                ListTile(
                  key: Key('ask-$uid'),
                  contentPadding: EdgeInsets.zero,
                  title: PersonLabel(uid),
                  onTap: () => Navigator.of(context).pop(uid),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
