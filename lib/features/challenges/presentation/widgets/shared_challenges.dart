import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';

/// Current challenges the reader is in together with [uid]. Takes no space
/// while there are none, also while loading: it is an extra on the profile.
class SharedChallenges extends ConsumerWidget {
  const new({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shared = ref.watch(sharedChallengesProvider(uid)).value ?? const [];
    if (shared.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(AppLocalizations.of(context).sectionShared),
        for (final c in shared) ChallengeCard(c),
      ],
    );
  }
}
