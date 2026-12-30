import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/widgets/rolling_number.dart';
import 'package:vow/core/widgets/sliding_column.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/core/widgets/unfolding.dart';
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
    required this.entrance,
    super.key,
  });

  final Challenge challenge;
  final List<ChallengeParticipant> participants;
  final String me;
  final DateTime now;

  /// Which tab this is.
  final int index;

  /// Of the rows.
  final Entrance entrance;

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
      padding: const EdgeInsets.fromLTRB(14, AppSpacing.sm, 14, AppSpacing.lg),
      children: [
        if (isSettling(challenge, widget.now)) const SettlingNotice(),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: OutlinedButton.icon(
            key: const Key('penalties-open'),
            style: paperButton(context),
            onPressed: () => context.push(AppRoutes.penalties(challenge.id)),
            icon: const Icon(Icons.gavel_rounded),
            label: Text(l10n.penaltiesTitle),
          ),
        ),
        PaperCard(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
          child: Unfolding(
            entrance: widget.entrance,
            count: rows.length,
            builder: (_, unfold) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isUnsettled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                    child: Text(l10n.leaderboardEmpty),
                  ),
                if (!hasLargeText(context)) const _Columns(),
                // Rows of one sheet, not cards of their own.
                CardTheme(
                  data: const CardThemeData(shape: RoundedRectangleBorder()),
                  child: SlidingColumn(
                    children: [
                      for (final (i, row) in rows.indexed)
                        KeyedSubtree(
                          key: Key('leaderboard-${row.player.userId}'),
                          child: unfold(
                            i,
                            _Row(
                              row: row,
                              isMe: row.player.userId == widget.me,
                              isLast: i == rows.length - 1,
                              isWeekly: challenge.settings.frequency.isWeekly,
                              isWinner:
                                  challenge.status ==
                                      ChallengeStatus.completed &&
                                  challenge.winnerIds.contains(
                                    row.player.userId,
                                  ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// What the columns are. Every row says it itself to screen readers.
class _Columns extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TicketColors.of(context);
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: colors.faded, fontWeight: FontWeight.w700);
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.perforation, width: 2),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Text(l10n.ticketRankTitle, style: style),
            ),
            Expanded(child: Text(l10n.leaderboardPlayer, style: style)),
            Text(l10n.ticketPointsTitle, style: style),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new({
    required this.row,
    required this.isMe,
    required this.isLast,
    required this.isWeekly,
    required this.isWinner,
  });

  final LeaderboardRow row;
  final bool isMe;
  final bool isLast;
  final bool isWeekly;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = TicketColors.of(context);
    final isLarge = hasLargeText(context);
    final (:rank, :player) = row;
    // Points below the name when there is no room next to it.
    final room =
        MediaQuery.sizeOf(context).width /
        MediaQuery.textScalerOf(context).scale(1);
    final isStacked = room < (player.score.abs() > 999 ? 380 : 300);
    final person = player.person;
    final plain = person.isDeleted ? l10n.deletedUser : person.displayName;
    final name = isMe ? l10n.youLabel(plain) : plain;
    final facts = [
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
      l10n.scorePoints(player.score),
      ...facts,
      if (isWinner) l10n.winnerTitle(1),
    ].join(', ');
    final (paper, ink, faded) = isMe
        ? (colors.ink, colors.paper, colors.paper)
        : (colors.paper, colors.ink, colors.faded);
    final small = text.bodyMedium?.copyWith(color: faded, height: 1.25);
    final points = RollingNumber(
      value: player.score,
      format: l10n.scorePoints,
      style: text.displaySmall?.copyWith(color: ink, height: 1),
      unitStyle: small,
    );
    return Semantics(
      container: true,
      label: sentence,
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: paper,
        // Around my own row, which stands out by its paper as well.
        shape: isMe
            ? RoundedRectangleBorder(side: BorderSide(color: ink, width: 2))
            : null,
        child: CustomPaint(
          painter: isMe || isLast ? null : DashedEdge(colors.perforation),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 70),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 14, 10),
              child: Row(
                spacing: 10,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 30),
                    child: Text(
                      rank == null ? '–' : '$rank',
                      textAlign: TextAlign.center,
                      style: text.headlineMedium?.copyWith(
                        color: ink,
                        height: 1,
                      ),
                    ),
                  ),
                  if (!isLarge)
                    UserAvatar(
                      name: person.displayName,
                      photoUrl: person.photoUrl,
                      radius: 18,
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: text.titleMedium?.copyWith(
                            color: ink,
                            height: 1.2,
                          ),
                        ),
                        Wrap(
                          spacing: AppSpacing.xs,
                          children: [
                            for (final fact in facts) Text(fact, style: small),
                          ],
                        ),
                        if (rank == null)
                          Text(l10n.participantLeft, style: small),
                        if (isStacked) points,
                      ],
                    ),
                  ),
                  if (isWinner) Icon(Icons.emoji_events_rounded, color: ink),
                  if (!isStacked)
                    // Room for three digits, so that counting up does not
                    // squeeze the name.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: MediaQuery.textScalerOf(context).scale(92),
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        widthFactor: 1,
                        child: points,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
