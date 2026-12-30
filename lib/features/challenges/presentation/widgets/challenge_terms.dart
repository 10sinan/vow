import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/time/clock.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';

/// What people agree to: dates, times, rules, proof and penalty. The same on
/// the summary and on the preview. The summary has times and penalty on a
/// ticket of their own ([RulesTicket]).
class ChallengeTerms extends ConsumerWidget {
  const new(this.settings, {this.isWhole = true, super.key});

  final ChallengeSettings settings;

  /// With times and penalty.
  final bool isWhole;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final format = ChallengeFormat.of(context);
    final s = settings;
    final mine = ref.watch(deviceTimezoneProvider).value;
    final penalty = s.penaltyRule;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.termsSchedule),
        InfoRow(Icons.event_rounded, [
          format.days(s.schedule),
          l10n.challengeDays(s.schedule.days),
          format.frequency(s.frequency),
        ]),
        if (isWhole)
          InfoRow(Icons.access_time_rounded, [
            '${l10n.termsWindow}: ${format.window(s.checkInWindow)}',
            s.timezone,
            ?format.windowIn(s, mine, now: ref.watch(clockProvider)()),
          ]),
        SectionHeader(l10n.termsRules),
        Text(s.rules),
        SectionHeader(l10n.termsProof),
        InfoRow(Icons.photo_camera_rounded, [
          l10n.proofPhotos,
          if (s.cameraOnly) l10n.proofCameraOnly,
          if (s.noteRequired) l10n.proofNoteRequired,
        ]),
        if (isWhole) ...[
          SectionHeader(l10n.termsPenalty),
          InfoRow(Icons.gavel_rounded, [
            if (penalty.type.hasPoints) l10n.penaltyPoints(penalty.points),
            if (penalty.type.hasSocial) penalty.socialText,
          ]),
        ],
      ],
    );
  }
}

/// The times, the moderator and what a miss costs, as a ticket (Prompt 11 B).
class RulesTicket extends ConsumerWidget {
  const new({required this.settings, required this.moderator, super.key});

  final ChallengeSettings settings;
  final Widget moderator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = TicketColors.of(context);
    final format = ChallengeFormat.of(context);
    final s = settings;
    final mine = ref.watch(deviceTimezoneProvider).value;
    final penalty = s.penaltyRule;
    final big = theme.textTheme.titleLarge?.copyWith(
      fontSize: 27,
      height: 1.1,
      color: colors.ink,
    );
    final small = theme.textTheme.bodyMedium?.copyWith(color: colors.faded);
    Widget part(IconData icon, String name, List<Widget> children) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Semantics(
            header: true,
            child: Row(
              spacing: 5,
              children: [
                Icon(icon, size: 18, color: colors.faded),
                Flexible(
                  child: Text(
                    name,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.faded,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
    final times = part(Icons.access_time_rounded, l10n.termsWindow, [
      Text(format.window(s.checkInWindow), style: big),
      Text(s.timezone, style: small),
      if (format.windowIn(s, mine, now: ref.watch(clockProvider)())
          case final here?)
        Text(here, style: small),
    ]);
    final judge = part(Icons.gavel_rounded, l10n.roleModerator, [moderator]);
    final isNarrow =
        hasLargeText(context) || MediaQuery.sizeOf(context).width < 360;
    final social = penalty.type.hasSocial ? penalty.socialText : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Ticket(
        body: isNarrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  times,
                  Divider(height: 2, thickness: 2, color: colors.perforation),
                  judge,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: times),
                  Expanded(child: judge),
                ],
              ),
        stub: part(Icons.sports_score_rounded, l10n.termsPenalty, [
          if (social != null) Text(social, style: big),
          if (penalty.type.hasPoints)
            Text(
              l10n.penaltyPoints(penalty.points),
              style: social == null
                  ? theme.textTheme.titleMedium?.copyWith(color: colors.ink)
                  : small,
            ),
        ]),
      ),
    );
  }
}

/// An icon with one or more lines of text.
class InfoRow extends StatelessWidget {
  const new(this.icon, this.lines, {super.key});

  final IconData icon;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final line in lines) Text(line)],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Something the reader should know or do, above the content.
class NoticeCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.body,
    this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String? title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;
    return Card(
      color: theme.colorScheme.secondaryContainer,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Icon(icon, color: color),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xxs,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: color,
                      ),
                    ),
                  Text(body, style: TextStyle(color: color)),
                  if (actionLabel != null)
                    FilledButton(
                      onPressed: onAction,
                      child: Text(actionLabel!),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
