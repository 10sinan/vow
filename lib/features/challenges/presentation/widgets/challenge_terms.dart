import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/time/clock.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';

/// What people agree to: dates, times, rules, proof and penalty. The same on
/// the summary and on the preview.
class ChallengeTerms extends ConsumerWidget {
  const new(this.settings, {super.key});

  final ChallengeSettings settings;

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
        SectionHeader(l10n.termsPenalty),
        InfoRow(Icons.gavel_rounded, [
          if (penalty.type.hasPoints) l10n.penaltyPoints(penalty.points),
          if (penalty.type.hasSocial) penalty.socialText,
        ]),
      ],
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
