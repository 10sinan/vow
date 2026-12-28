import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/proof_photos.dart';
import 'package:vow/features/checkins/presentation/widgets/reactions.dart';

/// One check-in in a list, with its first photo.
class CheckInTile extends ConsumerWidget {
  const new({
    required this.checkIn,
    required this.onTap,
    this.title,
    this.showsTimeLeft = false,
    this.isActive = true,
    this.showsFeedback = false,
    super.key,
  });

  final CheckIn checkIn;
  final VoidCallback onTap;

  /// Instead of the name of the player.
  final String? title;
  final bool showsTimeLeft;

  /// Whether the challenge is: nothing is settled while it is frozen (§11).
  final bool isActive;

  /// Whether reactions and comments are counted; not where the moderator
  /// decides (modules/badges-comments §8.3).
  final bool showsFeedback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = checkIn;
    final title =
        this.title ??
        memberName(
          l10n,
          ref.watch(participantsProvider(c.challengeId)).value,
          c.userId,
        );
    final now = ref.watch(minuteClockProvider);
    final isOverdue = c.isOverdue(now);
    final deadline = c.deadline;
    final note = c.note;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              if (c.mediaIds.firstOrNull case final first?)
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  child: SizedBox.square(
                    dimension: 72,
                    child: ProofImage(c.photoPath(first), isSmall: true),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    Text(
                      [
                        ChallengeFormat.of(context).shortDay(c.day),
                        // A missed day never had any.
                        if (c.status != CheckInStatus.missed)
                          l10n.photoCount(c.mediaIds.length),
                      ].join(' · '),
                    ),
                    StatusRow(
                      statusLook(
                        context,
                        c.status,
                        isOverdue: isOverdue && isActive,
                      ),
                    ),
                    if (showsTimeLeft && deadline != null && !isOverdue)
                      Text(
                        l10n.timeLeft(
                          durationText(l10n, deadline.difference(now)),
                        ),
                      ),
                    if (note != null)
                      Text(note, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (showsFeedback) FeedbackCounts(c),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
