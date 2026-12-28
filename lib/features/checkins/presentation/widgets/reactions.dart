import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/reaction.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/providers/reaction_controller.dart';

String reactionName(AppLocalizations l10n, Reaction reaction) =>
    switch (reaction) {
      Reaction.fire => l10n.reactionFire,
      Reaction.clap => l10n.reactionClap,
      Reaction.strong => l10n.reactionStrong,
      Reaction.laugh => l10n.reactionLaugh,
      Reaction.wow => l10n.reactionWow,
    };

/// The five reactions with their counts. Only to look at for whoever cannot
/// react.
class ReactionBar extends ConsumerWidget {
  const new({required this.checkIn, required this.challenge, super.key});

  final CheckIn checkIn;
  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(activeUidProvider) ?? '';
    final provider = reactionControllerProvider(checkIn.id);
    final chosen = ref.watch(provider);
    final byUser = chosen == null
        ? checkIn.reactions
        : withReaction(checkIn.reactions, me, chosen.reaction);
    final counts = countReactions(byUser);
    final mine = byUser[me];
    final isOpen = canReact(checkIn, challenge, me: me);

    Future<void> choose(Reaction reaction) async {
      final result = await ref
          .read(provider.notifier)
          .choose(reaction == mine ? null : reaction);
      if (result case Err(:final failure) when context.mounted) {
        showSnack(context, failureMessage(l10n, failure));
      }
    }

    return Wrap(
      spacing: AppSpacing.xxs,
      children: [
        for (final reaction in Reaction.values)
          _button(
            l10n,
            reaction,
            count: counts[reaction] ?? 0,
            isMine: reaction == mine,
            onTap: isOpen ? () => unawaited(choose(reaction)) : null,
            primary: Theme.of(context).colorScheme.primary,
          ),
      ],
    );
  }

  Widget _button(
    AppLocalizations l10n,
    Reaction reaction, {
    required int count,
    required bool isMine,
    required VoidCallback? onTap,
    required Color primary,
  }) {
    final name = reactionName(l10n, reaction);
    return Semantics(
      key: Key('reaction-${reaction.wire}'),
      button: true,
      enabled: onTap != null,
      selected: isMine,
      label: count == 0 ? name : l10n.reactionLabel(name, count),
      onTap: onTap,
      excludeSemantics: true,
      child: FilterChip(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        // All five fit on one line, and choosing one does not move the others.
        // The border says which one it is, not only the colour.
        showCheckmark: false,
        side: isMine ? BorderSide(color: primary, width: 2) : null,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxs,
          vertical: AppSpacing.xs,
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        label: Text(count == 0 ? reaction.emoji : '${reaction.emoji} $count'),
        selected: isMine,
        onSelected: onTap == null ? null : (_) => onTap(),
      ),
    );
  }
}

/// How many reactions and comments a check-in in the feed has; nothing for
/// none.
class FeedbackCounts extends StatelessWidget {
  const new(this.checkIn, {super.key});

  final CheckIn checkIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reactions = checkIn.reactions.length;
    final comments = checkIn.commentCount;
    if (reactions == 0 && comments == 0) return const SizedBox.shrink();
    final emojis = countReactions(checkIn.reactions).keys
        .map((r) => r.emoji)
        .join();
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (reactions > 0)
          Text(
            '$emojis $reactions',
            semanticsLabel: l10n.reactionCount(reactions),
          ),
        if (comments > 0)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xxs,
            children: [
              const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              Text('$comments', semanticsLabel: l10n.commentCount(comments)),
            ],
          ),
      ],
    );
  }
}
