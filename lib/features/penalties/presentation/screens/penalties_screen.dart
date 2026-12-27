import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/checkins/presentation/widgets/reason_dialog.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/penalties/domain/services/penalty_rules.dart';
import 'package:vow/features/penalties/presentation/providers/penalties_providers.dart';
import 'package:vow/features/penalties/presentation/providers/penalty_controller.dart';
import 'package:vow/features/penalties/presentation/widgets/penalty_card.dart';

/// S17: every penalty of one challenge.
class PenaltiesScreen extends ConsumerStatefulWidget {
  const new({required this.challengeId, super.key});

  final String challengeId;

  @override
  ConsumerState<PenaltiesScreen> createState() => _PenaltiesScreenState();
}

class _PenaltiesScreenState extends ConsumerState<PenaltiesScreen> {
  String get _id => widget.challengeId;

  PenaltyController get _controller =>
      ref.read(penaltyControllerProvider(_id).notifier);

  Future<void> _complete(Penalty penalty) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmDestructive(
      context,
      title: l10n.penaltyCompleteTitle,
      body: l10n.penaltyCompleteBody,
      action: l10n.penaltyComplete,
    );
    if (!confirmed || !mounted) return;
    _tell(await _controller.complete(penalty), l10n.penaltyCompleted);
  }

  Future<void> _waive(Penalty penalty, Challenge challenge) async {
    final l10n = AppLocalizations.of(context);
    // Only a running challenge gives the points back (BR-21).
    final givesPoints =
        penalty.points > 0 && challenge.status == ChallengeStatus.active;
    final reason = await askReason(
      context,
      title: l10n.penaltyWaiveTitle,
      body: givesPoints
          ? l10n.penaltyWaivePointsBody
          : l10n.penaltyWaiveTaskBody,
      action: l10n.penaltyWaive,
    );
    if (reason == null || !mounted) return;
    _tell(await _controller.waive(penalty, reason), l10n.penaltyWaived);
  }

  void _tell(Result<void>? result, String done) {
    if (result == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (result) {
            Success() => done,
            Err(:final failure) => failureMessage(l10n, failure),
          }),
        ),
      );
  }

  void _retry() {
    final me = ref.read(activeUidProvider);
    if (me == null) return;
    ref
      ..invalidate(challengeOfProvider(me, _id))
      ..invalidate(participantsOfProvider(me, _id))
      ..invalidate(penaltiesOfProvider(me, _id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final challenge = ref.watch(challengeProvider(_id));
    final participants = ref.watch(participantsProvider(_id));
    final penalties = ref.watch(penaltiesProvider(_id));
    final isDeciding = ref.watch(penaltyControllerProvider(_id)).isLoading;
    final values = [challenge, participants, penalties];
    final isGone = values.any(
      (v) =>
          !v.isLoading &&
          (v.error is PermissionFailure || v.error is NotFoundFailure),
    );
    return Scaffold(
      key: const Key('penalties'),
      appBar: AppBar(title: Text(l10n.penaltiesTitle)),
      body: isGone
          ? AppEmptyView(
              icon: Icons.lock_outline_rounded,
              title: l10n.challengeNoAccess,
              actionLabel: l10n.goBack,
              onAction: () => closeOrShowChallenges(context),
            )
          : loadingOrError(
                  context,
                  values,
                  onRetry: _retry,
                  loading: const _Skeleton(),
                ) ??
                _list(
                  l10n,
                  challenge.requireValue,
                  participants.requireValue,
                  penalties.requireValue,
                  isDeciding: isDeciding,
                ),
    );
  }

  Widget _list(
    AppLocalizations l10n,
    Challenge challenge,
    List<ChallengeParticipant> participants,
    List<Penalty> penalties, {
    required bool isDeciding,
  }) {
    if (penalties.isEmpty) {
      return AppEmptyView(
        icon: Icons.verified_rounded,
        title: l10n.penaltiesEmpty,
      );
    }
    final me = ref.watch(activeUidProvider) ?? '';
    final people = {for (final p in participants) p.userId: p.person};
    String nameOf(String uid) => switch (people[uid]) {
      final person? when !person.isDeleted => person.displayName,
      _ => l10n.deletedUser,
    };
    final sorted = sortedPenalties(penalties, nameOf);
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: sorted.length,
      itemBuilder: (context, i) {
        final penalty = sorted[i];
        final name = nameOf(penalty.userId);
        return PenaltyCard(
          key: Key('penalty-${penalty.id}'),
          penalty: penalty,
          name: penalty.userId == me ? l10n.youLabel(name) : name,
          actions: penaltyActions(penalty, challenge, me: me),
          isDeciding: isDeciding,
          onSendProof: () =>
              unawaited(context.push<void>(AppRoutes.penaltyProof(penalty.id))),
          onComplete: () => unawaited(_complete(penalty)),
          onWaive: () => unawaited(_waive(penalty, challenge)),
        );
      },
    );
  }
}

class _Skeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const DelayedLoading(
    child: SingleChildScrollView(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          Skeleton(height: 120, radius: AppRadius.card),
          Skeleton(height: 120, radius: AppRadius.card),
          Skeleton(height: 120, radius: AppRadius.card),
        ],
      ),
    ),
  );
}
