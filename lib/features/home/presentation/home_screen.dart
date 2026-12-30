import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/time/time_zones.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/challenges/presentation/widgets/create_actions.dart';
import 'package:vow/features/checkins/domain/services/ticket_order.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/approval_celebration.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_tile.dart';
import 'package:vow/features/checkins/presentation/widgets/today_look.dart';
import 'package:vow/features/home/presentation/hero_ticket.dart';
import 'package:vow/features/home/presentation/home_entrance.dart';
import 'package:vow/features/home/presentation/pile_ticket.dart';
import 'package:vow/features/home/presentation/week_strip.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';
import 'package:vow/features/reviews/presentation/providers/reviews_providers.dart';

/// S07: the challenge that comes first today as a big ticket, the others in a
/// pile below it, and what else waits for the user.
class HomeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  /// How many upcoming challenges fit here; the tab lists all of them.
  static const _upcoming = 3;

  late final _entrance = HomeEntrance(this);

  /// Once as long as the screen lives: neither another tab nor new data, nor
  /// another big ticket plays it again.
  bool _hasEntered = false;

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _enter() {
    if (_hasEntered) return;
    _hasEntered = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.clock.value = 1;
      return;
    }
    // Counts from the end of the first frame, which takes the longest.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _entrance.clock.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final challenges = ref.watch(myChallengesProvider);
    final invites = ref.watch(pendingInvitesProvider);
    final waiting = loadingOrError(context, [
      challenges,
      invites,
    ], onRetry: () => retryMyChallenges(ref));
    final isEmpty =
        waiting == null &&
        challenges.requireValue.isEmpty &&
        invites.requireValue.isEmpty;
    final Widget body;
    if (waiting != null) {
      body = PaperSheet(child: waiting);
    } else if (isEmpty) {
      body = PaperSheet(
        child: NoChallengesView(
          title: l10n.homeEmptyTitle,
          body: l10n.homeEmptyBody,
          icon: Icons.handshake_rounded,
        ),
      );
    } else {
      _enter();
      body = ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: _content(challenges.requireValue, invites.requireValue),
      );
    }
    return Scaffold(
      key: const Key('home'),
      backgroundColor: TicketColors.of(context).ground,
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          spacing: AppSpacing.sm,
          children: [
            Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: TicketColors.of(context).onGround,
                height: 1,
              ),
            ),
            const Expanded(child: _Greeting()),
          ],
        ),
        actions: const [NotificationBell()],
      ),
      body: body,
    );
  }

  List<Widget> _content(
    List<Challenge> challenges,
    List<ChallengeInvite> invites,
  ) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(minuteClockProvider);
    final today = [...ref.watch(todayCardsProvider)]
      ..sort((a, b) => compareTickets(_candidate(a), _candidate(b)));
    final questions = ref.watch(needsMyAnswerProvider);
    final reviews = [
      for (final c in ref.watch(moderatedChallengesProvider))
        (challenge: c, count: ref.watch(pendingReviewCountProvider(c.id))),
    ];
    // Nothing is said while it loads or if nothing waits.
    final waiting = [
      for (final r in reviews)
        if ((r.count.value ?? 0) > 0 ||
            (r.count.hasError && !r.count.isLoading && !r.count.hasValue))
          r,
    ];
    final hero = today.firstOrNull;
    final listed = {for (final t in today) t.challenge.id};
    // Sorted by start already.
    final others = [
      for (final c in challenges)
        if (c.status != ChallengeStatus.pending && !listed.contains(c.id)) c,
      ...challenges
          .where((c) => c.status == ChallengeStatus.pending)
          .take(_upcoming),
    ];

    var row = 0;
    Widget rising(Widget child, {double inset = 20}) => Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: RisingRow(way: _entrance.row(row++), child: child),
    );
    PilePaper paper(int i) => i.isEven ? PilePaper.first : PilePaper.second;

    final pile = <Widget Function(PilePaper paper, {required bool isLast})>[
      for (final entry in today.skip(1))
        (paper, {required isLast}) => _TodayRow(
          key: Key('today-${entry.challenge.id}'),
          entry: entry,
          now: now,
          paper: paper,
          isLast: isLast,
        ),
      for (final c in others)
        (paper, {required isLast}) => PileTicket(
          key: Key('challenge-${c.id}'),
          icon: categoryIcon(c.category.icon),
          title: c.title,
          paper: paper,
          isLast: isLast,
          onTap: () => unawaited(context.push(AppRoutes.challenge(c.id))),
          details: [
            Text(ChallengeFormat.of(context).days(c.settings.schedule)),
          ],
          trailing: ChallengeStatusLabel(c.status),
        ),
    ];
    return [
      if (hero != null)
        _Top(
          key: Key('today-${hero.challenge.id}'),
          entry: hero,
          now: now,
          entrance: _entrance,
        ),
      if (questions.isNotEmpty) rising(_Heading(l10n.sectionNeedsAnswer)),
      for (final (:challenge, :checkIn) in questions)
        rising(
          CheckInTile(
            key: Key('answer-${checkIn.id}'),
            checkIn: checkIn,
            title: challenge.title,
            showsTimeLeft: true,
            onTap: () => unawaited(context.push(AppRoutes.checkIn(checkIn.id))),
          ),
          inset: 14,
        ),
      if (waiting.isNotEmpty) rising(_Heading(l10n.sectionReviews)),
      for (final (i, (:challenge, :count)) in waiting.indexed)
        rising(
          _ReviewRow(
            challenge: challenge,
            count: count,
            paper: paper(i),
            isLast: i == waiting.length - 1,
          ),
        ),
      if (pile.isNotEmpty) const SizedBox(height: AppSpacing.md),
      for (final (i, build) in pile.indexed)
        rising(build(paper(i), isLast: i == pile.length - 1)),
      if (invites.isNotEmpty)
        rising(_Heading(l10n.sectionInvitesCount(invites.length))),
      for (final (i, invite) in invites.indexed)
        rising(_InviteRow(invite, isLast: i == invites.length - 1), inset: 14),
    ];
  }

  static TicketCandidate _candidate(TodayEntry entry) =>
      (challenge: entry.challenge, card: entry.today.value?.card);
}

/// "Good evening, Deniz".
class _Greeting extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(activeUserProvider)?.displayName ?? '';
    if (name.isEmpty || hasLargeText(context)) return const SizedBox.shrink();
    final now = ref.watch(minuteClockProvider);
    final zone = ref.watch(deviceTimezoneProvider).value;
    final hour =
        (zone != null && TimeZones.isKnown(zone)
                ? TimeZones.wallClock(now, zone)
                : now.toLocal())
            .hour;
    final part = switch (hour) {
      >= 5 && < 11 => 'morning',
      >= 11 && < 18 => 'day',
      _ => 'evening',
    };
    return Text(
      AppLocalizations.of(context).greeting(part, name),
      textAlign: TextAlign.end,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: TicketColors.of(context).onGround,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// A heading right on the ground.
class _Heading extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: AppSpacing.xs),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(color: TicketColors.of(context).onGround, height: 1),
      ),
    ),
  );
}

/// The week, the slot and the big ticket that comes out of it.
class _Top extends ConsumerWidget {
  const new({
    required this.entry,
    required this.now,
    required this.entrance,
    super.key,
  });

  final TodayEntry entry;
  final DateTime now;
  final HomeEntrance entrance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = TicketColors.of(context);
    final challenge = entry.challenge;
    final me = ref.watch(activeUidProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 7),
          child: WeekStrip(
            challenge: challenge,
            checkIns: me == null
                ? null
                : ref.watch(recentCheckInsOfProvider(me, challenge.id)).value,
            now: now,
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 10,
              right: 10,
              top: 0,
              height: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.slot,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: _FromSlot(
                entrance: entrance,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: HeroTicket(
                    entry: entry,
                    now: now,
                    runner: entrance.runner,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
      ],
    );
  }
}

/// Moves [child] down out of the slot above it, and hides what is still in
/// there. Afterwards nothing is cut off: a stamp may stand out.
class _FromSlot extends StatelessWidget {
  const new({required this.entrance, required this.child});

  final HomeEntrance entrance;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: entrance.ticket,
    builder: (_, child) => ClipRect(
      clipper: const _BelowSlot(),
      clipBehavior: entrance.clock.isCompleted ? Clip.none : Clip.hardEdge,
      child: FractionalTranslation(
        translation: entrance.ticket.value,
        child: child,
      ),
    ),
    child: RepaintBoundary(child: child),
  );
}

class _BelowSlot extends CustomClipper<Rect> {
  const new();

  /// Room for the shadow.
  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, size.width, size.height + 40);

  @override
  bool shouldReclip(_BelowSlot oldClipper) => false;
}

/// Another challenge of today: its state is told here too.
class _TodayRow extends ConsumerWidget {
  const new({
    required this.entry,
    required this.now,
    required this.paper,
    required this.isLast,
    super.key,
  });

  final TodayEntry entry;
  final DateTime now;
  final PilePaper paper;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (:challenge, :today) = entry;
    final value = today.value;
    final card = value?.card;
    final (:look, :left) = card == null
        ? (look: null, left: null)
        : todayLook(context, ref, challenge, card);
    void open() => unawaited(context.push(AppRoutes.challenge(challenge.id)));
    return ApprovalCelebration(
      checkIn: card?.checkIn,
      child: PileTicket(
        key: Key('challenge-${challenge.id}'),
        icon: categoryIcon(challenge.category.icon),
        title: challenge.title,
        paper: paper,
        isLast: isLast,
        onTap: open,
        details: [
          Text(
            l10n.ticketDay(
              dayNumber(challenge, now),
              challenge.settings.schedule.days,
            ),
          ),
          if (value?.week case final week?)
            Text(l10n.weekProgress(week.done, week.target)),
          if (left != null) Text(left),
          if (today.isLoading && value == null)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.xxs),
              child: Skeleton(height: 16),
            )
          else if (value == null)
            InlineError(
              message: failureMessage(l10n, today.error!),
              onRetry: () {
                final me = ref.read(activeUidProvider);
                if (me != null) {
                  ref.invalidate(recentCheckInsOfProvider(me, challenge.id));
                }
              },
            ),
        ],
        trailing: look == null ? null : StatusRow(look),
        isTrailingBelow: (look?.label.length ?? 0) > 12,
        // Straight to the form, as from the big ticket (docs/05 §1.2).
        action: card != null && waitsForProof(card)
            ? IconButton(
                key: Key(
                  card.checkIn == null
                      ? 'check-in-${challenge.id}'
                      : 'add-proof-${challenge.id}',
                ),
                tooltip: card.checkIn == null
                    ? l10n.checkInAdd
                    : l10n.checkInAddProof,
                constraints: const BoxConstraints.tightFor(
                  width: AppSpacing.minTouchTarget,
                  height: AppSpacing.minTouchTarget,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                onPressed: () => unawaited(
                  context.push(switch (card.checkIn) {
                    final checkIn? => AppRoutes.editCheckIn(checkIn.id),
                    null => AppRoutes.addCheckIn(challenge.id),
                  }),
                ),
                icon: const Icon(Icons.add_a_photo_rounded),
              )
            : null,
      ),
    );
  }
}

/// How many proofs wait for the user as a moderator.
class _ReviewRow extends ConsumerWidget {
  const new({
    required this.challenge,
    required this.count,
    required this.paper,
    required this.isLast,
  });

  final Challenge challenge;
  final AsyncValue<int> count;
  final PilePaper paper;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PileTicket(
      key: Key('reviews-${challenge.id}'),
      icon: Icons.gavel_rounded,
      title: challenge.title,
      paper: paper,
      isLast: isLast,
      onTap: () => unawaited(context.push(AppRoutes.reviewQueue(challenge.id))),
      details: [
        if (count.value case final count?)
          Text(l10n.reviewsWaiting(count))
        else
          InlineError(
            message: failureMessage(l10n, count.error!),
            onRetry: () {
              final me = ref.read(activeUidProvider);
              if (me != null) {
                ref.invalidate(reviewQueueOfProvider(me, challenge.id));
              }
            },
          ),
      ],
    );
  }
}

class _InviteRow extends ConsumerWidget {
  const new(this.invite, {required this.isLast});

  final ChallengeInvite invite;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final inviter = ref.watch(userProfileProvider(invite.inviterId)).value;
    return PileTicket(
      key: Key('invite-${invite.challengeId}'),
      icon: categoryIcon(invite.category.icon),
      title: invite.title,
      paper: PilePaper.invite,
      isLast: isLast,
      onTap: () =>
          unawaited(context.push(AppRoutes.invite(invite.challengeId))),
      details: [
        Text(
          invite.role == ChallengeRole.moderator
              ? l10n.inviteAsModerator
              : l10n.inviteAsPlayer,
        ),
        if (inviter != null) Text(l10n.inviteFrom(inviter.displayName)),
        Text(ChallengeFormat.of(context).days(invite.schedule)),
      ],
      trailing: DashedChip(icon: Icons.mail_rounded, label: l10n.ticketInvite),
    );
  }
}
