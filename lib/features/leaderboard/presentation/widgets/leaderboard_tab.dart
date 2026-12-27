import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/leaderboard/domain/services/leaderboard.dart';
import 'package:vow/features/leaderboard/presentation/widgets/settling_notice.dart';

/// S16: who is ahead. Ranked from the participant records the challenge screen
/// reads anyway.
class LeaderboardTab extends ConsumerStatefulWidget {
  const new({
    required this.challenge,
    required this.participants,
    required this.me,
    required this.now,
    required this.index,
    super.key,
  });

  final Challenge challenge;
  final List<ChallengeParticipant> participants;
  final String me;
  final DateTime now;

  /// Which tab this is.
  final int index;

  @override
  ConsumerState<LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends ConsumerState<LeaderboardTab> {
  TabController? _tabs;
  bool _wasSeen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tabs = DefaultTabController.of(context);
    if (tabs == _tabs) return;
    _tabs?.removeListener(_see);
    _tabs = tabs..addListener(_see);
    _see();
  }

  @override
  void dispose() {
    _tabs?.removeListener(_see);
    super.dispose();
  }

  /// Once, and only when the tab is really opened: it is also built while
  /// swiping halfway towards it.
  void _see() {
    final tabs = _tabs!;
    if (_wasSeen || tabs.index != widget.index || tabs.indexIsChanging) return;
    _wasSeen = true;
    unawaited(
      ref.read(analyticsProvider).log('leaderboard_viewed', {
        'status': widget.challenge.status.name,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final challenge = widget.challenge;
    final rows = leaderboard(widget.participants);
    final isUnsettled = rows.every(
      (r) =>
          r.player.approvedCount == 0 &&
          r.player.missedCount == 0 &&
          r.player.rejectedCount == 0,
    );
    return ListView(
      key: const PageStorageKey('challenge-leaderboard'),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (isSettling(challenge, widget.now)) const SettlingNotice(),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: OutlinedButton.icon(
            key: const Key('penalties-open'),
            onPressed: () => context.push(AppRoutes.penalties(challenge.id)),
            icon: const Icon(Icons.gavel_rounded),
            label: Text(l10n.penaltiesTitle),
          ),
        ),
        if (isUnsettled)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(l10n.leaderboardEmpty),
          ),
        for (final row in rows)
          _Row(
            key: Key('leaderboard-${row.player.userId}'),
            row: row,
            isMe: row.player.userId == widget.me,
            isWeekly: challenge.settings.frequency.isWeekly,
            isWinner:
                challenge.status == ChallengeStatus.completed &&
                challenge.winnerIds.contains(row.player.userId),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const new({
    required this.row,
    required this.isMe,
    required this.isWeekly,
    required this.isWinner,
    super.key,
  });

  final LeaderboardRow row;
  final bool isMe;
  final bool isWeekly;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (:rank, :player) = row;
    final person = player.person;
    final plain = person.isDeleted ? l10n.deletedUser : person.displayName;
    final name = isMe ? l10n.youLabel(plain) : plain;
    final facts = [
      l10n.scorePoints(player.score),
      if (isWeekly)
        l10n.streakWeeks(player.currentStreak)
      else
        l10n.streakDays(player.currentStreak),
      l10n.penaltyTotal(player.penaltyCount),
    ];
    // Read as one sentence, and never told by colour alone (§8.3).
    final sentence = [
      if (rank == null) l10n.participantLeft else l10n.rankLabel(rank),
      name,
      ...facts,
      if (isWinner) l10n.winnerTitle(1),
    ].join(', ');
    return Semantics(
      container: true,
      label: sentence,
      excludeSemantics: true,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        // An outline: as a fill, the colour of the picture would swallow it.
        shape: isMe
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                side: BorderSide(color: theme.colorScheme.primary, width: 2),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AppSpacing.lg),
                child: Text(
                  rank == null ? '–' : '$rank',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              UserAvatar(name: person.displayName, photoUrl: person.photoUrl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [for (final fact in facts) Text(fact)],
                    ),
                    if (rank == null) Text(l10n.participantLeft),
                  ],
                ),
              ),
              if (isWinner) const Icon(Icons.emoji_events_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
