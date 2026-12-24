import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/time/clock.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/services/challenge_rules.dart';
import 'package:vow/features/challenges/presentation/providers/challenge_controllers.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_actions.dart';
import 'package:vow/features/challenges/presentation/widgets/invite_code_card.dart';
import 'package:vow/features/challenges/presentation/widgets/person_row.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart'
    show FriendRelation;
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';

/// The owner invites friends to a published challenge and shares the code.
class InviteFriendsScreen extends ConsumerStatefulWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  ConsumerState<InviteFriendsScreen> createState() =>
      _InviteFriendsScreenState();
}

class _InviteFriendsScreenState extends ConsumerState<InviteFriendsScreen> {
  /// Why the server refused to invite somebody (§11: shown in their row).
  final _refused = <String, ChallengeErrorCode>{};

  /// Whose button shows the progress.
  String? _busy;

  String get _id => widget.id;

  Future<void> _run(String uid, {required bool withdraw}) async {
    final l10n = AppLocalizations.of(context);
    final runner = ChallengeActionRunner.of(context, _id);
    setState(() {
      _busy = uid;
      _refused.remove(uid);
    });
    if (withdraw) {
      await runner.run(
        (controller) => controller.withdrawInvite(uid),
        done: l10n.inviteWithdrawn,
      );
    } else {
      final result = await runner.run((controller) => controller.invite(uid));
      if (result case Success(value: final outcome) when mounted) {
        final refused = outcome[uid];
        if (refused != null) {
          setState(() => _refused[uid] = refused);
        } else {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.inviteSent)));
        }
      }
    }
    if (mounted) setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(activeUidProvider);
    final challenge = ref.watch(challengeProvider(_id));
    final participants = ref.watch(participantsProvider(_id));
    final invites = ref.watch(sentInvitesProvider(_id));
    final relations = ref.watch(usersByRelationProvider);
    final waiting = loadingOrError(
      context,
      [challenge, participants, invites, relations],
      loading: const UserListSkeleton(),
      onRetry: () {
        if (me == null) return;
        ref
          ..invalidate(challengeOfProvider(me, _id))
          ..invalidate(participantsOfProvider(me, _id))
          ..invalidate(sentInvitesOfProvider(me, _id))
          ..invalidate(friendshipsOfProvider(me));
      },
    );
    return Scaffold(
      key: const Key('invite-friends'),
      appBar: AppBar(title: Text(l10n.inviteFriends)),
      body: switch (challenge.error) {
        // Somebody else's challenge, or none at all.
        PermissionFailure() ||
        NotFoundFailure() => _closed(l10n.challengeNoAccess),
        _ when waiting != null => waiting,
        _ => _content(
          l10n,
          me ?? '',
          challenge.requireValue,
          participants.requireValue,
          invites.requireValue,
          relations.requireValue[FriendRelation.friends] ?? const [],
        ),
      },
    );
  }

  Widget _closed(String reason) => AppEmptyView(
    icon: Icons.lock_outline_rounded,
    title: reason,
    actionLabel: AppLocalizations.of(context).goBack,
    onAction: () => closeOrShowChallenges(context),
  );

  Widget _content(
    AppLocalizations l10n,
    String me,
    Challenge challenge,
    List<ChallengeParticipant> participants,
    List<ChallengeInvite> invites,
    List<String> friends,
  ) {
    final allowed = allowedActions(
      challenge,
      me: me,
      now: ref.watch(clockProvider)(),
      participant: participants.where((p) => p.userId == me).firstOrNull,
    );
    if (!allowed.contains(ChallengeAction.invite)) {
      return _closed(l10n.errorChallengeNotOpen);
    }
    final members = {
      for (final p in participants)
        if (p.isActive) p.userId,
    };
    final byPerson = {for (final i in invites) i.inviteeId: i};
    // Including open invites to people who are no longer friends: those stay
    // valid (BR-14) and can only be withdrawn here.
    final people = {
      ...friends,
      for (final i in invites)
        if (i.isPending) i.inviteeId,
    }.where((uid) => !members.contains(uid)).toList();
    final code = challenge.inviteCode;
    final header = code == null
        ? const SizedBox.shrink()
        : InviteCodeCard(code: code, title: challenge.title);
    if (people.isEmpty) {
      return Column(
        children: [
          Padding(padding: const EdgeInsets.all(AppSpacing.md), child: header),
          Expanded(
            child: AppEmptyView(
              icon: Icons.group_rounded,
              title: l10n.inviteEmptyTitle,
              description: l10n.inviteEmptyBody,
            ),
          ),
        ],
      );
    }
    final joined = members.where(friends.contains).toList();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        header,
        const SizedBox(height: AppSpacing.sm),
        for (final uid in people) _person(l10n, uid, challenge, byPerson[uid]),
        for (final uid in joined)
          LivePersonRow(
            key: ValueKey(uid),
            uid: uid,
            notes: [l10n.inviteStateJoined],
          ),
      ],
    );
  }

  Widget _person(
    AppLocalizations l10n,
    String uid,
    Challenge challenge,
    ChallengeInvite? invite,
  ) {
    final busy = ref.watch(challengeControllerProvider(_id)).isLoading;
    final pending = invite?.isPending ?? false;
    final moderates = uid == challenge.moderatorId;
    final declined =
        invite?.declinedRoles.contains(ChallengeRole.player) ?? false;
    final usedUp = (invite?.sendCount ?? 0) >= ChallengeInvite.maxSends;
    final refused = _refused[uid];
    final note = refused != null
        ? challengeErrorMessage(l10n, refused)
        : moderates && pending
        ? l10n.inviteStateModerator
        : moderates
        ? l10n.roleModerator
        : pending
        ? l10n.inviteStatePending
        : declined
        ? l10n.inviteStateDeclined
        : usedUp
        ? l10n.inviteStateLimit
        : null;
    // The moderator is replaced, not withdrawn, and cannot be invited to play
    // as well (BR-11).
    final Widget? action;
    if (_busy == uid && busy) {
      action = const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else if (moderates || (!pending && (declined || usedUp))) {
      action = null;
    } else {
      final onPressed = busy ? null : () => _run(uid, withdraw: pending);
      action = pending
          ? TextButton(
              key: Key('withdraw-$uid'),
              onPressed: onPressed,
              child: Text(l10n.inviteWithdraw),
            )
          : FilledButton(
              key: Key('invite-$uid'),
              onPressed: onPressed,
              child: Text(l10n.inviteSend),
            );
    }
    return LivePersonRow(
      key: ValueKey(uid),
      uid: uid,
      notes: [?note],
      trailing: action,
    );
  }
}
