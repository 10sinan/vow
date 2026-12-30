import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/status_colors.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/app_loading_view.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/core/widgets/unfolding.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/services/challenge_rules.dart';
import 'package:vow/features/challenges/presentation/providers/challenge_controllers.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_actions.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_terms.dart';
import 'package:vow/features/challenges/presentation/widgets/invite_code_card.dart';
import 'package:vow/features/challenges/presentation/widgets/new_moderator.dart';
import 'package:vow/features/challenges/presentation/widgets/person_row.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/widgets/challenge_progress.dart';
import 'package:vow/features/checkins/presentation/widgets/feed_tab.dart';
import 'package:vow/features/leaderboard/presentation/widgets/leaderboard_tab.dart';
import 'package:vow/features/leaderboard/presentation/widgets/result_card.dart';
import 'package:vow/features/leaderboard/presentation/widgets/settling_notice.dart';

/// Closes the screen, or opens the list if it was the first one.
void closeOrShowChallenges(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.challenges);

/// S10: one challenge; from its start on also with everybody's check-ins and
/// the leaderboard.
class ChallengeScreen extends ConsumerStatefulWidget {
  const new({required this.id, this.opensLeaderboard = false, super.key});

  static const _leaderboardTab = 2;

  final String id;

  /// S16: the leaderboard is the first tab to show.
  final bool opensLeaderboard;

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  // The tabs do not live as long as the screen.
  final _calendarEntrance = Entrance();
  final _tableEntrance = Entrance();

  String get id => widget.id;

  @override
  Widget build(BuildContext context) {
    final colors = TicketColors.of(context);
    final l10n = AppLocalizations.of(context);
    final challenge = ref.watch(challengeProvider(id));
    // Drafts have no members yet.
    final isDraft = challenge.value?.status == ChallengeStatus.draft;
    final participants = isDraft
        ? const AsyncData(<ChallengeParticipant>[])
        : ref.watch(participantsProvider(id));

    final Widget body;
    var actions = const <Widget>[];
    final failure = challenge.isLoading ? null : challenge.error;
    if (failure is PermissionFailure || failure is NotFoundFailure) {
      // Also when the membership ends while the screen is open (§11). A
      // challenge that does not exist looks the same.
      body = PaperSheet(
        child: AppEmptyView(
          icon: Icons.lock_outline_rounded,
          title: l10n.challengeNoAccess,
          actionLabel: l10n.goBack,
          onAction: () => closeOrShowChallenges(context),
        ),
      );
    } else if (challenge.hasValue && participants.hasValue) {
      final view = _View(
        challenge: challenge.requireValue,
        participants: participants.requireValue,
        invites: _invites(ref, challenge.requireValue),
        me: ref.watch(activeUidProvider) ?? '',
        invite: ref
            .watch(pendingInvitesProvider)
            .value
            ?.where((i) => i.challengeId == id)
            .firstOrNull,
        now: ref.watch(minuteClockProvider),
      );
      actions = [
        _Menu(
          view: view,
          // The menu itself may be gone: leaving also ends the access.
          onGone: () {
            if (context.mounted) closeOrShowChallenges(context);
          },
        ),
      ];
      final status = view.challenge.status;
      if (status == ChallengeStatus.active ||
          status == ChallengeStatus.frozen ||
          status == ChallengeStatus.completed) {
        return DefaultTabController(
          length: 3,
          initialIndex: widget.opensLeaderboard
              ? ChallengeScreen._leaderboardTab
              : 0,
          child: Scaffold(
            key: const Key('challenge'),
            backgroundColor: colors.ground,
            appBar: AppBar(
              title: Text(view.challenge.title),
              actions: actions,
              bottom: TabBar(
                // Labels do not wrap: at a large text size three do not fit.
                isScrollable: true,
                tabAlignment: TabAlignment.center,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: colors.paper,
                  borderRadius: BorderRadius.circular(14),
                ),
                labelColor: colors.ink,
                splashBorderRadius: BorderRadius.circular(14),
                tabs: [
                  Tab(text: l10n.challengeTabSummary),
                  Tab(
                    key: const Key('challenge-feed-tab'),
                    text: l10n.challengeTabFeed,
                  ),
                  Tab(
                    key: const Key('challenge-leaderboard-tab'),
                    text: l10n.challengeTabLeaderboard,
                  ),
                ],
              ),
            ),
            body: PaperCards(
              child: TabBarView(
                children: [
                  _Summary(view: view, entrance: _calendarEntrance),
                  FeedTab(challenge: view.challenge),
                  LeaderboardTab(
                    challenge: view.challenge,
                    participants: view.participants,
                    me: view.me,
                    now: view.now,
                    index: ChallengeScreen._leaderboardTab,
                    entrance: _tableEntrance,
                  ),
                ],
              ),
            ),
          ),
        );
      }
      body = _Summary(view: view, entrance: _calendarEntrance);
    } else if ((!challenge.hasValue && challenge.hasError && failure != null) ||
        (!participants.hasValue &&
            participants.hasError &&
            !participants.isLoading)) {
      body = PaperSheet(
        child: AppErrorView(
          message: failureMessage(l10n, failure ?? participants.error!),
          onRetry: () {
            final me = ref.read(activeUidProvider);
            if (me == null) return;
            ref
              ..invalidate(challengeOfProvider(me, id))
              ..invalidate(participantsOfProvider(me, id));
          },
        ),
      );
    } else {
      body = const PaperSheet(child: AppLoadingView());
    }
    return Scaffold(
      key: const Key('challenge'),
      backgroundColor: colors.ground,
      appBar: AppBar(
        title: Text(challenge.value?.title ?? ''),
        actions: actions,
      ),
      body: PaperCards(child: body),
    );
  }

  /// Only the owner may read them, and only then do they matter.
  List<ChallengeInvite>? _invites(WidgetRef ref, Challenge challenge) =>
      challenge.ownerId == ref.watch(activeUidProvider) &&
          (challenge.status == ChallengeStatus.pending ||
              (challenge.status == ChallengeStatus.active &&
                  !challenge.moderatorAccepted))
      ? ref.watch(sentInvitesProvider(id)).value
      : null;
}

/// What the parts of the screen need to know.
class _View {
  new({
    required this.challenge,
    required this.participants,
    required this.invites,
    required this.me,
    required this.invite,
    required this.now,
  });

  final Challenge challenge;
  final List<ChallengeParticipant> participants;

  /// `null` for everybody but the owner, and while loading.
  final List<ChallengeInvite>? invites;
  final String me;

  /// The open invite of [me].
  final ChallengeInvite? invite;
  final DateTime now;

  ChallengeParticipant? recordOf(String uid) =>
      participants.where((p) => p.userId == uid).firstOrNull;

  late final ChallengeParticipant? mine = recordOf(me);
  late final Set<ChallengeAction> allowed = allowedActions(
    challenge,
    me: me,
    now: now,
    participant: mine,
    invite: invite,
  );

  bool can(ChallengeAction action) => allowed.contains(action);
}

class _Menu extends ConsumerWidget {
  const new({required this.view, required this.onGone});

  final _View view;

  /// The challenge is not for this user any more.
  final VoidCallback onGone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = view.challenge;
    final entries = [
      for (final (action, label) in [
        (ChallengeAction.edit, l10n.challengeEdit),
        (ChallengeAction.cancel, l10n.challengeCancel),
        (ChallengeAction.deleteDraft, l10n.draftDelete),
        (ChallengeAction.leave, l10n.challengeLeave),
      ])
        if (view.can(action)) (action, label),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return PopupMenuButton<ChallengeAction>(
      key: const Key('challenge-menu'),
      tooltip: l10n.userMenu,
      enabled: !ref.watch(challengeControllerProvider(c.id)).isLoading,
      itemBuilder: (_) => [
        for (final (action, label) in entries)
          PopupMenuItem(
            key: Key('challenge-${action.name}'),
            value: action,
            child: Text(label),
          ),
      ],
      onSelected: (action) => _run(context, l10n, action),
    );
  }

  Future<void> _run(
    BuildContext context,
    AppLocalizations l10n,
    ChallengeAction action,
  ) async {
    final c = view.challenge;
    final runner = ChallengeActionRunner.of(context, c.id);
    switch (action) {
      case ChallengeAction.edit:
        await context.push<void>(AppRoutes.editChallenge(c.id));
      case ChallengeAction.cancel:
        await runner.run(
          (controller) => controller.cancel(isDraft: false),
          confirm: (
            title: l10n.challengeCancelTitle,
            body: l10n.challengeCancelBody,
            action: l10n.challengeCancel,
          ),
          done: l10n.challengeCancelled,
        );
      case ChallengeAction.deleteDraft:
        final result = await runner.run(
          (controller) => controller.cancel(isDraft: true),
          confirm: (
            title: l10n.draftDeleteTitle,
            body: l10n.draftDeleteBody,
            action: l10n.delete,
          ),
          done: l10n.draftDeleted,
        );
        if (result?.isSuccess ?? false) onGone();
      case ChallengeAction.leave:
        final result = await runner.run(
          (controller) => controller.leave(c.status),
          confirm: (
            title: l10n.challengeLeaveTitle,
            body: c.status == ChallengeStatus.pending
                ? l10n.challengeLeavePendingBody
                : l10n.challengeLeaveActiveBody,
            action: l10n.challengeLeave,
          ),
          done: l10n.challengeLeft,
        );
        if (result?.isSuccess ?? false) onGone();
      case _:
        break;
    }
  }
}

class _Summary extends ConsumerWidget {
  const new({required this.view, required this.entrance});

  final _View view;

  /// Of the calendar.
  final Entrance entrance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = view.challenge;
    final category = c.category.name(l10n.localeName);
    final code = c.inviteCode;
    final pending = c.status == ChallengeStatus.pending;
    final players = c.participantCount;
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, AppSpacing.sm, 14, AppSpacing.lg),
      children: [
        ..._notices(context, l10n),
        if (c.status == ChallengeStatus.completed)
          ResultCard(challenge: c, participants: view.participants),
        if (c.status == ChallengeStatus.active ||
            c.status == ChallengeStatus.frozen ||
            c.status == ChallengeStatus.completed)
          ChallengeProgress(challenge: c, entrance: entrance),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  Icon(
                    categoryIcon(c.category.icon),
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xxs,
                      children: [
                        Text(c.title, style: theme.textTheme.titleLarge),
                        if (category.isNotEmpty) Text(category),
                        ChallengeStatusLabel(c.status),
                      ],
                    ),
                  ),
                ],
              ),
              if (c.settings.description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(c.settings.description),
              ],
              if (view.can(ChallengeAction.publish)) ...[
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  key: const Key('draft-continue'),
                  onPressed: () => context.push(AppRoutes.editChallenge(c.id)),
                  child: Text(l10n.draftContinue),
                ),
              ],
              if (pending) _StartConditions(view: view),
              if (view.can(ChallengeAction.joinByCode) && code != null) ...[
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  key: const Key('challenge-join'),
                  onPressed: () =>
                      context.push(AppRoutes.joinCode(code, fromSummary: true)),
                  child: Text(l10n.previewJoin),
                ),
              ],
            ],
          ),
        ),
        if (view.can(ChallengeAction.shareCode) && code != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InviteCodeCard(code: code, title: c.title),
          ),
        RulesTicket(settings: c.settings, moderator: _moderator(l10n)),
        PaperCard(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: ChallengeTerms(c.settings, isWhole: false),
        ),
        if (c.status != ChallengeStatus.draft) ...[
          GroundHeading(
            '${l10n.rolePlayers} · '
            '${l10n.challengePlayersOf(players, c.settings.maxParticipants)}',
          ),
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final p in _players()) _Player(view: view, participant: p),
                if (view.can(ChallengeAction.invite)) ...[
                  if (players < minPlayers)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(l10n.onlyPlayerBody),
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  OutlinedButton.icon(
                    key: const Key('challenge-invite'),
                    icon: const Icon(Icons.person_add_rounded),
                    label: Text(l10n.inviteFriends),
                    onPressed: () =>
                        context.push(AppRoutes.inviteFriends(c.id)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Everybody who plays or played: the owner first, those who left last.
  /// Removed people are nobody else's business.
  List<ChallengeParticipant> _players() {
    int rank(ChallengeParticipant p) => !p.isActive
        ? 2
        : p.userId == view.challenge.ownerId
        ? 0
        : 1;
    return [
      for (final p in view.participants)
        if (p.role == ChallengeRole.player &&
            p.status != ParticipantStatus.removed)
          p,
    ]..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0
          ? byRank
          : a.person.displayName.compareTo(b.person.displayName);
    });
  }

  Widget _moderator(AppLocalizations l10n) {
    final c = view.challenge;
    final record = view.recordOf(c.moderatorId);
    final notes = [
      if (c.moderatorId == c.ownerId) l10n.roleOwner,
      if (c.settings.allowModeratorAsPlayer) l10n.roleModeratorPlays,
      // Whoever declined is not waited for; the notice above says so.
      if (c.status == ChallengeStatus.pending &&
          !c.moderatorAccepted &&
          !needsNewModerator(c, view.invites))
        l10n.moderatorWaiting,
      if (record?.status == ParticipantStatus.left) l10n.participantLeft,
    ];
    return record == null
        ? LivePersonRow(uid: c.moderatorId, notes: notes)
        : PersonRow(uid: c.moderatorId, person: record.person, notes: notes);
  }

  List<Widget> _notices(BuildContext context, AppLocalizations l10n) {
    final c = view.challenge;
    final mine = view.mine;
    return [
      if (isSettling(c, view.now)) const SettlingNotice(),
      if (c.status == ChallengeStatus.draft)
        NoticeCard(icon: Icons.visibility_off_rounded, body: l10n.draftBody),
      if (c.status == ChallengeStatus.frozen)
        NoticeCard(icon: Icons.ac_unit_rounded, body: l10n.frozenBody),
      if (c.status == ChallengeStatus.cancelled)
        NoticeCard(
          icon: Icons.cancel_rounded,
          body: switch (c.cancelReason) {
            CancelReason.moderatorMissing => l10n.cancelReasonModerator,
            CancelReason.notEnoughPlayers => l10n.cancelReasonPlayers,
            CancelReason.ownerDeleted => l10n.cancelReasonOwner,
            CancelReason.moderation => l10n.cancelReasonModeration,
            null => l10n.cancelReasonOther,
          },
        ),
      if (canReplaceModerator(c, me: view.me, now: view.now))
        NewModeratorCard(
          challenge: c,
          participants: view.participants,
          invites: view.invites,
        ),
      if (view.can(ChallengeAction.edit) && needsNewModerator(c, view.invites))
        NoticeCard(
          key: const Key('moderator-needed'),
          icon: Icons.gavel_rounded,
          title: l10n.moderatorNeededTitle,
          body: l10n.moderatorNeededBody,
          actionLabel: l10n.moderatorNeededTitle,
          onAction: () =>
              context.push(AppRoutes.editChallenge(c.id, moderator: true)),
        ),
      if (view.can(ChallengeAction.respond))
        NoticeCard(
          key: const Key('invite-open'),
          icon: Icons.mail_rounded,
          title: view.invite!.role == ChallengeRole.moderator
              ? l10n.inviteAsModerator
              : l10n.inviteAsPlayer,
          body: l10n.askedToModerateBody,
          actionLabel: l10n.answerInvite,
          onAction: () =>
              context.push(AppRoutes.invite(c.id, fromSummary: true)),
        ),
      if (c.status == ChallengeStatus.pending &&
          mine != null &&
          mine.isActive &&
          mine.acceptedTermsVersion < c.termsVersion)
        NoticeCard(
          key: const Key('terms-changed'),
          icon: Icons.published_with_changes_rounded,
          title: l10n.termsChangedTitle,
          body: l10n.termsChangedBody,
        ),
    ];
  }
}

/// Whether the challenge will start, and what is missing (US-10).
class _StartConditions extends ConsumerWidget {
  const new({required this.view});

  final _View view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = view.challenge;
    if (c.hasStarted(view.now)) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: InfoRow(Icons.hourglass_top_rounded, [l10n.startingSoon]),
      );
    }
    final missing = startBlockers(c, view.participants);
    final mine = ref.watch(deviceTimezoneProvider).value;
    final start = ChallengeFormat.of(context)
        .start(c.startDate, c.settings.timezone, mine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.startConditions),
        _Condition(
          l10n.conditionModerator,
          met: !missing.contains(StartBlocker.moderatorMissing),
        ),
        _Condition(
          l10n.conditionPlayers,
          met: !missing.contains(StartBlocker.notEnoughPlayers),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(l10n.startsAt(start)),
      ],
    );
  }
}

class _Condition extends StatelessWidget {
  const new(this.text, {required this.met});

  final String text;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors =
        Theme.of(context).extension<StatusColors>() ?? StatusColors.light;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            Icon(
              met
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: met ? colors.approved : colors.missed,
              semanticLabel: met ? l10n.conditionMet : l10n.conditionMissing,
            ),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

class _Player extends ConsumerWidget {
  const new({required this.view, required this.participant});

  final _View view;
  final ChallengeParticipant participant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = view.challenge;
    final uid = participant.userId;
    final removable =
        view.can(ChallengeAction.removePlayer) && canBeRemoved(c, participant);
    final busy = ref.watch(challengeControllerProvider(c.id)).isLoading;
    return PersonRow(
      key: Key('player-$uid'),
      uid: uid,
      person: participant.person,
      notes: [
        if (uid == c.ownerId) l10n.roleOwner,
        if (!participant.isActive) l10n.participantLeft,
      ],
      trailing: removable
          ? IconButton(
              key: Key('remove-$uid'),
              tooltip: l10n.playerRemove,
              icon: const Icon(Icons.person_remove_rounded),
              onPressed: busy
                  ? null
                  : () => ChallengeActionRunner.of(context, c.id).run(
                      (controller) => controller.removePlayer(uid),
                      confirm: (
                        title: l10n.playerRemoveTitle,
                        body: l10n.playerRemoveBody(
                          participant.person.displayName,
                        ),
                        action: l10n.playerRemove,
                      ),
                      done: l10n.playerRemoved,
                    ),
            )
          : null,
    );
  }
}
