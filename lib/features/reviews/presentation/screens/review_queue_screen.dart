import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_tile.dart';
import 'package:vow/features/reviews/presentation/providers/reviews_providers.dart';

/// S14: what waits for the moderator, the most urgent first.
class ReviewQueueScreen extends ConsumerWidget {
  const new({required this.challengeId, super.key});

  final String challengeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final challenge = ref.watch(challengeProvider(challengeId));
    final queue = ref.watch(reviewQueueProvider(challengeId));
    final me = ref.watch(activeUidProvider);
    final c = challenge.value;
    final failure = challenge.isLoading ? null : challenge.error;
    final Widget body;
    if (failure is PermissionFailure || failure is NotFoundFailure) {
      body = _closed(context, l10n.challengeNoAccess);
    } else if (c != null && me != null && !isModerating(c, me)) {
      body = _closed(context, l10n.queueNotModerator);
    } else if (c != null && c.status != ChallengeStatus.active) {
      body = _closed(context, l10n.errorChallengeNotActive);
    } else {
      body =
          loadingOrError(
            context,
            [challenge, queue],
            onRetry: () {
              if (me == null) return;
              ref
                ..invalidate(challengeOfProvider(me, challengeId))
                ..invalidate(reviewQueueOfProvider(me, challengeId));
            },
          ) ??
          (queue.requireValue.isEmpty
              ? QueueEmptyView(challengeId: challengeId)
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    for (final checkIn in queue.requireValue)
                      CheckInTile(
                        key: Key('review-${checkIn.id}'),
                        checkIn: checkIn,
                        showsTimeLeft: true,
                        onTap: () => context.push(AppRoutes.review(checkIn.id)),
                      ),
                  ],
                ));
    }
    return Scaffold(
      key: const Key('review-queue'),
      appBar: AppBar(title: Text(l10n.queueTitle)),
      body: body,
    );
  }

  Widget _closed(BuildContext context, String reason) => AppEmptyView(
    icon: Icons.lock_outline_rounded,
    title: reason,
    actionLabel: AppLocalizations.of(context).goBack,
    onAction: () => closeOrShowChallenges(context),
  );
}

/// Nothing left to decide; also after the last decision.
class QueueEmptyView extends StatelessWidget {
  const new({required this.challengeId, super.key});

  final String challengeId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyView(
      key: const Key('queue-empty'),
      icon: Icons.task_alt_rounded,
      title: l10n.queueEmpty,
      actionLabel: l10n.queueBack,
      onAction: () => _backToChallenge(context),
    );
  }

  /// Goes back to the challenge if it is one of the screens below, whichever
  /// way led here, and opens it otherwise.
  void _backToChallenge(BuildContext context) {
    final target = AppRoutes.challenge(challengeId);
    final isBelow = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .matches
        .any((m) => m.matchedLocation == target);
    if (!isBelow) {
      context.pushReplacement(target);
      return;
    }
    Navigator.of(context).popUntil(
      (route) =>
          route.isFirst || route.settings.name == AppRoutes.challengePattern,
    );
  }
}
