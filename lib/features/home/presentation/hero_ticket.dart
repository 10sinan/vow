import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/app_theme.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/core/widgets/rolling_number.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/stamp.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/approval_celebration.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/today_look.dart';
import 'package:vow/features/home/presentation/landing_ticket.dart';
import 'package:vow/features/home/presentation/route_line.dart';
import 'package:vow/features/leaderboard/domain/services/leaderboard.dart';

/// Which day of [challenge] it is, from 1 on.
int dayNumber(Challenge challenge, DateTime now) {
  final settings = challenge.settings;
  return settings.firstDay.daysUntil(CalendarDay.at(now, settings.timezone)) +
      1;
}

/// The challenge that comes first today (§9.1) as a boarding card: from the
/// first day to the last, with what there is to do on the stub.
class HeroTicket extends ConsumerWidget {
  const new({
    required this.entry,
    required this.now,
    required this.runner,
    super.key,
  });

  final TodayEntry entry;
  final DateTime now;

  /// See [RouteLine.entrance].
  final Animation<double> runner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:challenge, :today) = entry;
    final participants = ref.watch(participantsProvider(challenge.id)).value;
    final checkIn = today.value?.card.checkIn;
    final status = checkIn?.status;
    return ApprovalCelebration(
      checkIn: checkIn,
      keepsStamp: true,
      child: LandingTicket(
        id: challenge.id,
        state: today.value?.card.state,
        body: _Body(
          challenge: challenge,
          now: now,
          runner: runner,
          isDone: status != null && status.isApproved,
          isStamped:
              status != null &&
              (status.isApproved || status == CheckInStatus.rejected),
          participants: participants,
        ),
        stub: _Stub(entry: entry, participants: participants),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const new({
    required this.challenge,
    required this.now,
    required this.runner,
    required this.isDone,
    required this.isStamped,
    required this.participants,
  });

  final Challenge challenge;
  final DateTime now;
  final Animation<double> runner;
  final bool isDone;

  /// Leaves the corner to the stamp.
  final bool isStamped;
  final List<ChallengeParticipant>? participants;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = TicketColors.of(context);
    final format = ChallengeFormat.of(context);
    final schedule = challenge.settings.schedule;
    final isLarge = hasLargeText(context);
    final day = dayNumber(challenge, now);
    // Today counts as a whole once its proof is approved.
    final progress = (day - (isDone ? 0 : 0.6)) / schedule.days;
    final title = Text(
      challenge.title,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style:
          (challenge.title.length > 18 || MediaQuery.sizeOf(context).width < 360
                  ? text.titleLarge?.copyWith(fontSize: 27)
                  : text.headlineMedium)
              ?.copyWith(color: colors.ink, height: 1.05),
    );
    final stampRoom = SizedBox(
      width: Stamp.size.width + 2,
      height: Stamp.size.height + 6,
    );
    final players = Text(
      l10n.challengePlayers(challenge.participantCount),
      style: text.labelLarge?.copyWith(
        color: colors.faded,
        fontWeight: FontWeight.w600,
      ),
    );
    final route = RouteLine(progress: progress, entrance: runner);
    final dayText = Text(
      l10n.ticketProgress(day, schedule.days),
      textAlign: TextAlign.center,
      style: text.titleLarge?.copyWith(
        fontSize: 27,
        color: colors.ink,
        height: 1,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: Key('challenge-${challenge.id}'),
          onTap: () =>
              unawaited(context.push(AppRoutes.challenge(challenge.id))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: isLarge
                  ? [
                      if (isStamped) stampRoom,
                      title,
                      players,
                      Text(
                        format.days(schedule),
                        style: text.bodyMedium?.copyWith(color: colors.ink),
                      ),
                      Center(child: SizedBox(width: 200, child: route)),
                      dayText,
                    ]
                  : [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.xs,
                        children: [
                          Expanded(child: title),
                          // Kept free from the start: a stamp that comes down
                          // moves nothing on the ticket.
                          SizedBox(
                            width: stampRoom.width,
                            height: stampRoom.height,
                            child: isStamped
                                ? null
                                : Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Align(
                                      alignment: Alignment.topRight,
                                      child: players,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _End(schedule.firstDay),
                          Expanded(
                            child: Column(
                              children: [
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 220,
                                  ),
                                  child: route,
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: dayText,
                                ),
                              ],
                            ),
                          ),
                          _End(schedule.lastDay, isRight: true),
                        ],
                      ),
                    ],
            ),
          ),
        ),
        Divider(height: 2, thickness: 2, color: colors.perforation),
        _Standing(
          challenge: challenge,
          participants: participants,
          me: ref.watch(activeUidProvider),
        ),
      ],
    );
  }
}

/// The first or the last day, in big digits.
class _End extends StatelessWidget {
  const new(this.day, {this.isRight = false});

  final CalendarDay day;
  final bool isRight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = TicketColors.of(context);
    final date = day.toLocalDate();
    final locale = AppLocalizations.of(context).localeName;
    return Semantics(
      container: true,
      label: ChallengeFormat.of(context).day(day),
      excludeSemantics: true,
      child: SizedBox(
        width: 70,
        child: Column(
          crossAxisAlignment: isRight
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 76,
              child: FittedBox(
                child: Text(
                  '${date.day}',
                  textScaler: TextScaler.noScaling,
                  style: text.displayLarge?.copyWith(
                    color: colors.ink,
                    height: 0.86,
                  ),
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${DateFormat.MMM(locale).format(date)}, '
                '${DateFormat.E(locale).format(date)}',
                style: text.labelLarge?.copyWith(color: colors.faded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rank, points and streak; opens the leaderboard.
class _Standing extends StatelessWidget {
  const new({
    required this.challenge,
    required this.participants,
    required this.me,
  });

  final Challenge challenge;
  final List<ChallengeParticipant>? participants;
  final String? me;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = TicketColors.of(context);
    final row = leaderboard(participants ?? const [])
        .where((r) => r.player.userId == me)
        .firstOrNull;
    final player = row?.player;
    final isWeekly = challenge.settings.frequency.isWeekly;
    final style = theme.textTheme.headlineMedium?.copyWith(
      color: colors.ink,
      height: 1,
    );
    Widget field(
      String name,
      int? value,
      String Function(int) format, {
      bool counts = true,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: theme.textTheme.labelMedium?.copyWith(color: colors.faded),
        ),
        // Keeps the place until the numbers arrive (D6).
        if (value == null)
          Text('–', style: style)
        else
          RollingNumber(
            value: value,
            format: format,
            style: style,
            counts: counts,
          ),
      ],
    );
    String streak(int count) =>
        isWeekly ? l10n.ticketWeeks(count) : l10n.challengeDays(count);
    final open = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        Flexible(
          child: Text(
            l10n.challengeTabLeaderboard,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Icon(
          Icons.arrow_forward_rounded,
          size: 20,
          color: theme.colorScheme.primary,
        ),
      ],
    );
    return Semantics(
      container: true,
      button: true,
      label: [
        l10n.challengeTabLeaderboard,
        if (row?.rank case final rank?) l10n.rankLabel(rank),
        if (player != null) ...[
          l10n.scorePoints(player.score),
          if (isWeekly)
            l10n.streakWeeks(player.currentStreak)
          else
            l10n.streakDays(player.currentStreak),
        ],
      ].join(', '),
      excludeSemantics: true,
      onTap: () => _open(context),
      child: InkWell(
        key: Key('standing-${challenge.id}'),
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xxs,
            children: [
              Wrap(
                spacing: 18,
                runSpacing: AppSpacing.xxs,
                children: [
                  field(
                    l10n.ticketRankTitle,
                    row?.rank,
                    (v) => l10n.ticketRank('$v'),
                    counts: false,
                  ),
                  // Room for three digits: counting from 94 to 111 does not
                  // push the streak aside.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.textScalerOf(context).scale(52),
                    ),
                    child: field(l10n.ticketPointsTitle, player?.score, signed),
                  ),
                  field(
                    l10n.ticketStreakTitle,
                    player?.currentStreak,
                    streak,
                    counts: false,
                  ),
                ],
              ),
              Padding(padding: const EdgeInsets.only(bottom: 4), child: open),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) =>
      unawaited(context.push(AppRoutes.leaderboard(challenge.id)));
}

/// With a real minus sign, and a plus where asked for.
String signed(int value, {bool plus = false}) => value < 0
    ? '−${-value}'
    : plus
    ? '+$value'
    : '$value';

/// What there is to do today, in every state of §9.1.
class _Stub extends ConsumerWidget {
  const new({required this.entry, required this.participants});

  /// Of a rejection that can be appealed. The other states take as much, so a
  /// decision does not move what is below the ticket.
  static const double _minHeight = 105;

  final TodayEntry entry;
  final List<ChallengeParticipant>? participants;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (:challenge, :today) = entry;
    final value = today.value;
    final checkIn = value?.card.checkIn;
    final Widget child;
    final Object state;
    if (value != null) {
      state = value.card.state;
      child = _StubContent(
        challenge: challenge,
        card: value.card,
        week: value.week,
        participants: participants,
      );
    } else if (today.isLoading) {
      state = 'loading';
      child = const DelayedLoading(child: Skeleton(height: 84, radius: 14));
    } else {
      state = 'error';
      child = InlineError(
        message: failureMessage(l10n, today.error!),
        onRetry: () {
          final me = ref.read(activeUidProvider);
          if (me != null) {
            ref.invalidate(recentCheckInsOfProvider(me, challenge.id));
          }
        },
      );
    }
    final padded = Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 13),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 320),
          // One after the other: two texts on top of each other blur.
          switchInCurve: const Interval(0.45, 1),
          switchOutCurve: const Interval(0.55, 1),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Does not hold up the height of what comes.
              for (final old in previous)
                Positioned(
                  left: 0,
                  right: 0,
                  child: IgnorePointer(child: ExcludeSemantics(child: old)),
                ),
              ?current,
            ],
          ),
          child: SizedBox(
            key: ValueKey(state),
            width: double.infinity,
            child: child,
          ),
        ),
      ),
    );
    // Always the same widgets, so the switcher sees the next state. Without a
    // check-in there is only the button.
    return InkWell(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
      onTap: checkIn == null
          ? null
          : () => unawaited(context.push(AppRoutes.checkIn(checkIn.id))),
      child: padded,
    );
  }
}

class _StubContent extends ConsumerWidget {
  const new({
    required this.challenge,
    required this.card,
    required this.week,
    required this.participants,
  });

  final Challenge challenge;
  final TodayCard card;
  final WeekProgress? week;
  final List<ChallengeParticipant>? participants;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = TicketColors.of(context);
    final (:state, :checkIn, until: _) = card;
    final (:look, :left) = todayLook(context, ref, challenge, card);
    final week = this.week;
    final faded = theme.textTheme.bodyMedium?.copyWith(
      color: colors.faded,
      fontWeight: FontWeight.w600,
    );
    final moderator = participants
        ?.where((p) => p.userId == challenge.moderatorId)
        .firstOrNull;
    final points = checkIn?.pointsAwarded;
    final isReviewed =
        state == TodayState.inReview || state == TodayState.appealed;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            StatusRow(look),
            Semantics(
              header: true,
              child: Text(l10n.sectionToday, style: faded),
            ),
          ],
        ),
        if (left != null) Text(left, style: faded),
        if (week != null)
          Text(l10n.weekProgress(week.done, week.target), style: faded),
        if (isReviewed && moderator != null && challenge.moderatorAccepted)
          Row(
            spacing: AppSpacing.xs,
            children: [
              ExcludeSemantics(
                child: UserAvatar(
                  name: moderator.person.displayName,
                  photoUrl: moderator.person.photoUrl,
                  radius: 18,
                ),
              ),
              Expanded(
                child: Text(
                  l10n.ticketModerator(
                    memberName(l10n, participants, moderator.userId),
                  ),
                ),
              ),
            ],
          ),
        // Only what the server wrote down.
        if (state == TodayState.approved && points != null)
          Text(
            l10n.ticketGain(signed(points, plus: true)),
            style: theme.textTheme.displaySmall?.copyWith(
              color: look.color,
              height: 1,
            ),
          ),
        if (state == TodayState.open)
          FilledButton.icon(
            key: Key('check-in-${challenge.id}'),
            style: _button,
            onPressed: () =>
                unawaited(context.push(AppRoutes.addCheckIn(challenge.id))),
            icon: const Icon(Icons.add_a_photo_rounded),
            label: Text(l10n.checkInAdd),
          ),
        // Not once the time is up.
        if (state == TodayState.needsMoreProof && left != null)
          FilledButton.icon(
            key: Key('add-proof-${challenge.id}'),
            style: _button,
            onPressed: () =>
                unawaited(context.push(AppRoutes.editCheckIn(checkIn!.id))),
            icon: const Icon(Icons.add_a_photo_rounded),
            label: Text(l10n.checkInAddProof),
          ),
        if (state == TodayState.rejected && left != null)
          FilledButton.icon(
            key: Key('appeal-${challenge.id}'),
            style: _button.copyWith(
              minimumSize: const WidgetStatePropertyAll(
                Size.fromHeight(AppSpacing.minTouchTarget),
              ),
              backgroundColor: WidgetStatePropertyAll(colors.ink),
              foregroundColor: WidgetStatePropertyAll(colors.paper),
            ),
            // The reason is asked for there.
            onPressed: () =>
                unawaited(context.push(AppRoutes.checkIn(checkIn!.id))),
            icon: const Icon(Icons.balance_rounded),
            label: Text(l10n.checkInAppeal),
          ),
      ],
    );
  }

  static final ButtonStyle _button = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
    textStyle: const TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 17,
      fontWeight: FontWeight.w800,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
  );
}
