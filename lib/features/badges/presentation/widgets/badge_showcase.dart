import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/badges/domain/services/showcase.dart';
import 'package:vow/features/badges/presentation/providers/badges_providers.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// Icons by the name an admin chooses; others look like any badge
/// (modules/badges-comments D14).
const badgeIcons = <String, IconData>{
  'flag': Icons.flag_rounded,
  'local_fire_department': Icons.local_fire_department_rounded,
  'whatshot': Icons.whatshot_rounded,
  'verified': Icons.verified_rounded,
  'emoji_events': Icons.emoji_events_rounded,
  'gavel': Icons.gavel_rounded,
  'star': Icons.star_rounded,
  'bolt': Icons.bolt_rounded,
  'favorite': Icons.favorite_rounded,
  'military_tech': Icons.military_tech_rounded,
};

IconData badgeIcon(String name) =>
    badgeIcons[name] ?? Icons.military_tech_rounded;

String tierLabel(AppLocalizations l10n, BadgeTier tier) => switch (tier) {
  BadgeTier.bronze => l10n.badgeTierBronze,
  BadgeTier.silver => l10n.badgeTierSilver,
  BadgeTier.gold => l10n.badgeTierGold,
};

/// The badges of a profile (S19, S20). Loads and fails by itself, and is not
/// there at all if there is nothing to show.
class BadgeShowcase extends ConsumerWidget {
  const new({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final badges = ref.watch(badgeShowcaseProvider(uid));
    final all = badges.value;
    if (all != null && all.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('badges'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.badgesTitle),
        if (all != null)
          for (final badge in all) _BadgeTile(badge)
        else if (badges.isLoading)
          const DelayedLoading(
            child: Skeleton(height: 72, radius: AppRadius.card),
          )
        else
          InlineError(
            message: failureMessage(l10n, badges.error!),
            onRetry: () => ref
              ..invalidate(activeBadgesProvider)
              ..invalidate(earnedBadgesProvider(uid)),
          ),
      ],
    );
  }
}

class _BadgeTile extends ConsumerWidget {
  const new(this.badge);

  final ShowcaseBadge badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = badge.name.of(l10n.localeName);
    final tier = tierLabel(l10n, badge.tier);
    final condition = badge.description?.of(l10n.localeName);
    final state = badge.isEarned
        ? l10n.badgeEarnedTimes(badge.count)
        : l10n.badgeNotEarned;
    void open() {
      unawaited(
        ref.read(analyticsProvider).log('badge_viewed', {'badge': badge.id}),
      );
      showDialog<void>(context: context, builder: (_) => _BadgeDialog(badge));
    }

    return Semantics(
      button: true,
      label: [name, tier, state, if (!badge.isEarned) ?condition].join(', '),
      onTap: open,
      excludeSemantics: true,
      child: ListTile(
        key: Key('badge-${badge.id}'),
        contentPadding: EdgeInsets.zero,
        leading: _BadgeIcon(badge),
        title: Text(
          badge.count > 1 ? '$name ${l10n.badgeTimes(badge.count)}' : name,
        ),
        subtitle: Text(
          badge.isEarned ? tier : [?condition, '$tier · $state'].join('\n'),
        ),
        onTap: open,
      ),
    );
  }
}

/// Coloured by tier, pale until it is earned. The text next to it says both,
/// too (docs/05 §1.3).
class _BadgeIcon extends StatelessWidget {
  const new(this.badge);

  final ShowcaseBadge badge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = !badge.isEarned
        ? (scheme.surfaceContainerHighest, scheme.outline)
        : switch (badge.tier) {
            BadgeTier.bronze => (const Color(0xFF8D5A2B), Colors.white),
            BadgeTier.silver => (const Color(0xFFCFD8DC), Colors.black87),
            BadgeTier.gold => (const Color(0xFFFFC107), Colors.black87),
          };
    return CircleAvatar(
      backgroundColor: background,
      foregroundColor: foreground,
      child: Icon(badgeIcon(badge.icon)),
    );
  }
}

class _BadgeDialog extends ConsumerWidget {
  const new(this.badge);

  final ShowcaseBadge badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final at = badge.lastAwardedAt;
    final zone = ref.watch(deviceTimezoneProvider).value ?? 'UTC';
    return AlertDialog(
      key: const Key('badge-details'),
      scrollable: true,
      icon: _BadgeIcon(badge),
      title: Text(badge.name.of(l10n.localeName)),
      content: Column(
        spacing: AppSpacing.xs,
        children: [
          if (badge.description case final description?)
            Text(description.of(l10n.localeName), textAlign: TextAlign.center),
          Text(tierLabel(l10n, badge.tier)),
          Text(
            badge.isEarned
                ? l10n.badgeEarnedTimes(badge.count)
                : l10n.badgeNotEarned,
          ),
          if (at != null)
            Text(
              l10n.badgeLastEarned(
                ChallengeFormat.of(context).day(CalendarDay.at(at, zone)),
              ),
              textAlign: TextAlign.center,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}
