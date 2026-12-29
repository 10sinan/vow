import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/create_actions.dart';
import 'package:vow/features/home/presentation/today_sections.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_bell.dart';

/// S07: open invites, what there is to do today, active challenges and the
/// next ones to start.
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  /// How many upcoming challenges fit here; the tab lists all of them.
  static const _upcoming = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final challenges = ref.watch(myChallengesProvider);
    final invites = ref.watch(pendingInvitesProvider);
    final waiting = loadingOrError(context, [
      challenges,
      invites,
    ], onRetry: () => retryMyChallenges(ref));
    return Scaffold(
      key: const Key('home'),
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: const [NotificationBell()],
      ),
      body:
          waiting ??
          _content(l10n, challenges.requireValue, [
            if (invites.requireValue.isNotEmpty)
              SectionHeader(
                l10n.sectionInvitesCount(invites.requireValue.length),
              ),
            for (final i in invites.requireValue) InviteCard(i),
          ]),
    );
  }

  Widget _content(
    AppLocalizations l10n,
    List<Challenge> challenges,
    List<Widget> invites,
  ) {
    // Sorted by start already.
    final pending = [
      for (final c in challenges)
        if (c.status == ChallengeStatus.pending) c,
    ];
    final active = [
      for (final c in challenges)
        if (c.status != ChallengeStatus.pending) c,
    ];
    if (invites.isEmpty && challenges.isEmpty) {
      return NoChallengesView(
        title: l10n.homeEmptyTitle,
        body: l10n.homeEmptyBody,
        icon: Icons.handshake_rounded,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      children: [
        ...invites,
        const TodaySections(),
        if (active.isNotEmpty) SectionHeader(l10n.sectionActive),
        for (final c in active) ChallengeCard(c),
        if (pending.isNotEmpty) SectionHeader(l10n.sectionUpcoming),
        for (final c in pending.take(_upcoming)) ChallengeCard(c),
      ],
    );
  }
}
