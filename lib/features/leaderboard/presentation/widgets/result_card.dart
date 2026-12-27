import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';

/// Who won a completed challenge.
class ResultCard extends StatelessWidget {
  const new({required this.challenge, required this.participants, super.key});

  final Challenge challenge;
  final List<ChallengeParticipant> participants;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final winners = challenge.winnerIds;
    return MergeSemantics(
      child: Card(
        key: const Key('result-card'),
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Icon(
                Icons.emoji_events_rounded,
                size: 40,
                color: theme.colorScheme.primary,
              ),
              Expanded(
                child: winners.isEmpty
                    ? Text(l10n.noWinner, style: theme.textTheme.titleLarge)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.winnerTitle(winners.length),
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            [
                              for (final uid in winners)
                                memberName(l10n, participants, uid),
                            ].join(', '),
                            style: theme.textTheme.titleLarge,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
