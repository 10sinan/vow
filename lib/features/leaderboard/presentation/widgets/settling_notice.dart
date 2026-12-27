import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_terms.dart';

/// Whether the last day is over but the result is not there yet (D14).
bool isSettling(Challenge challenge, DateTime now) =>
    challenge.status == ChallengeStatus.active &&
    !now.isBefore(challenge.endDate);

class SettlingNotice extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => NoticeCard(
    icon: Icons.hourglass_top_rounded,
    body: AppLocalizations.of(context).resultsSettling,
  );
}
