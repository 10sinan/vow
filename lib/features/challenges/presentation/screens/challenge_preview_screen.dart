import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/app_loading_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/challenges/domain/entities/challenge_preview.dart';
import 'package:vow/features/challenges/presentation/providers/challenge_controllers.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_actions.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_terms.dart';
import 'package:vow/features/challenges/presentation/widgets/person_row.dart';

/// S11: what somebody gets into, before they join with a code or answer an
/// invite (US-05).
class ChallengePreviewScreen extends ConsumerWidget {
  const new byCode(String this._code, {this.fromSummary = false, super.key})
    : _challengeId = null;
  const new byInvite(
    String this._challengeId, {
    this.fromSummary = false,
    super.key,
  }) : _code = null;

  final String? _code;
  final String? _challengeId;

  /// Whether the summary of the challenge is the screen below this one.
  final bool fromSummary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final source = (code: _code, challengeId: _challengeId);
    final preview = ref.watch(previewProvider(source));
    void reload() {
      final me = ref.read(activeUidProvider);
      if (me != null) ref.invalidate(previewOfProvider(me, source));
    }

    final invite = _challengeId == null
        ? null
        : ref
              .watch(pendingInvitesProvider)
              .value
              ?.where((i) => i.challengeId == _challengeId)
              .firstOrNull;

    ref.listen(previewProvider(source), (_, next) {
      final value = next.isLoading ? null : next.value;
      if (value != null) _redirect(context, value);
    });

    final Widget body;
    if (preview.isLoading && !preview.hasValue) {
      body = const AppLoadingView();
    } else if (preview.hasError) {
      final failure = preview.error!;
      body = failure is ChallengeFailure || failure is ValidationFailure
          // Asking again would not change the answer.
          ? AppEmptyView(
              icon: Icons.link_off_rounded,
              title: failure is ChallengeFailure
                  ? failureMessage(l10n, failure)
                  : l10n.errorInvalidCode,
              actionLabel: l10n.goBack,
              onAction: () => closeOrShowChallenges(context),
              // An invite to moderate stays open when its challenge is over
              // (modules/challenges §6.2).
              secondLabel: invite == null ? null : l10n.previewDecline,
              onSecond: invite == null
                  ? null
                  : () => _declineInvite(
                      context,
                      invite.challengeId,
                      invite.role,
                      onReload: reload,
                    ),
            )
          : AppErrorView(
              message: failureMessage(l10n, failure),
              onRetry: reload,
            );
    } else {
      body = _Preview(
        preview: preview.requireValue,
        code: _code,
        fromSummary: fromSummary,
        onReload: reload,
        refreshing: preview.isLoading,
      );
    }
    return Scaffold(
      key: const Key('challenge-preview'),
      appBar: AppBar(title: Text(l10n.previewTitle)),
      body: body,
    );
  }

  /// Members see the summary; whoever is asked to moderate answers that first
  /// (BR-13).
  void _redirect(BuildContext context, ChallengePreview preview) {
    if (_code != null && preview.inviteRole == ChallengeRole.moderator) {
      context.pushReplacement(
        AppRoutes.invite(preview.challengeId, fromSummary: fromSummary),
      );
    } else if (preview.isMember && preview.inviteRole == null) {
      _showSummary(context, preview.challengeId, isBelow: fromSummary);
    }
  }
}

void _showSummary(BuildContext context, String id, {required bool isBelow}) {
  if (isBelow && context.canPop()) {
    context.pop();
  } else {
    context.pushReplacement(AppRoutes.challenge(id));
  }
}

class _Preview extends ConsumerWidget {
  const new({
    required this.preview,
    required this.code,
    required this.fromSummary,
    required this.onReload,
    required this.refreshing,
  });

  final ChallengePreview preview;
  final String? code;
  final bool fromSummary;
  final VoidCallback onReload;
  final bool refreshing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = preview.settings;
    final asModerator =
        code == null && preview.inviteRole == ChallengeRole.moderator;
    // Moderating takes no seat, unless the moderator plays too (BR-08).
    final needsSeat =
        !preview.isMember && (!asModerator || s.allowModeratorAsPlayer);
    final full = needsSeat && preview.participantCount >= s.maxParticipants;
    final busy =
        refreshing ||
        ref.watch(challengeControllerProvider(preview.challengeId)).isLoading;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              if (preview.inviteRole != null && code == null)
                Text(
                  asModerator ? l10n.inviteAsModerator : l10n.inviteAsPlayer,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              Row(
                spacing: AppSpacing.md,
                children: [
                  Icon(
                    categoryIcon(preview.category.icon),
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                  Expanded(
                    child: Text(s.title, style: theme.textTheme.titleLarge),
                  ),
                ],
              ),
              if (s.description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(s.description),
              ],
              const SizedBox(height: AppSpacing.xs),
              InfoRow(Icons.group_rounded, [
                l10n.challengePlayersOf(
                  preview.participantCount,
                  s.maxParticipants,
                ),
              ]),
              ChallengeTerms(s),
              if (s.allowModeratorAsPlayer) ...[
                const SizedBox(height: AppSpacing.xs),
                InfoRow(Icons.info_outline_rounded, [
                  l10n.previewModeratorPlays,
                ]),
              ],
              SectionHeader(l10n.roleOwner),
              PersonRow(person: preview.owner),
              SectionHeader(l10n.roleModerator),
              PersonRow(
                person: preview.moderator,
                notes: [if (!preview.moderatorAccepted) l10n.moderatorWaiting],
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                if (full)
                  Text(
                    l10n.errorChallengeFull,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                SubmitButton(
                  key: const Key('preview-accept'),
                  label: code != null
                      ? l10n.previewJoin
                      : asModerator
                      ? l10n.previewAcceptModerator
                      : l10n.previewAccept,
                  loading: busy,
                  onPressed: full ? null : () => _accept(context),
                ),
                if (code == null)
                  TextButton(
                    key: const Key('preview-decline'),
                    onPressed: busy ? null : () => _decline(context),
                    child: Text(l10n.previewDecline),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _accept(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final id = preview.challengeId;
    final terms = preview.termsVersion;
    final code = this.code;
    final result = await ChallengeActionRunner.of(context, id).run<Object?>(
      (controller) => code != null
          ? controller.joinByCode(code, termsVersion: terms)
          : controller.acceptInvite(
              preview.inviteRole ?? ChallengeRole.player,
              termsVersion: terms,
            ),
      done: l10n.previewJoined,
      // Not a problem: an earlier answer got lost, or there is an invite.
      silent: const {
        ChallengeErrorCode.alreadyMember,
        ChallengeErrorCode.useModeratorInvite,
      },
    );
    if (!context.mounted) return;
    switch (result) {
      case Success() ||
          Err(
            failure: ChallengeFailure(code: ChallengeErrorCode.alreadyMember),
          ):
        _showSummary(context, id, isBelow: fromSummary);
      case Err(
        failure: ChallengeFailure(code: ChallengeErrorCode.useModeratorInvite),
      ):
        context.pushReplacement(AppRoutes.invite(id, fromSummary: fromSummary));
      // Whatever the server objects to, the preview is out of date.
      case Err(failure: ChallengeFailure()):
        onReload();
      case _:
        break;
    }
  }

  Future<void> _decline(BuildContext context) => _declineInvite(
    context,
    preview.challengeId,
    preview.inviteRole ?? ChallengeRole.player,
    onReload: onReload,
  );
}

Future<void> _declineInvite(
  BuildContext context,
  String challengeId,
  ChallengeRole role, {
  required VoidCallback onReload,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await ChallengeActionRunner.of(context, challengeId).run(
    (controller) => controller.declineInvite(role),
    confirm: (
      title: l10n.previewDeclineTitle,
      body: l10n.previewDeclineBody,
      action: l10n.previewDecline,
    ),
    done: l10n.previewDeclined,
  );
  if (!context.mounted) return;
  switch (result) {
    case Success():
      closeOrShowChallenges(context);
    case Err(failure: ChallengeFailure()):
      onReload();
    case _:
      break;
  }
}
