import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_terms.dart';
import 'package:vow/features/checkins/presentation/providers/photo_uploader.dart';
import 'package:vow/features/checkins/presentation/widgets/photo_form_widgets.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';
import 'package:vow/features/penalties/domain/services/penalty_rules.dart';
import 'package:vow/features/penalties/presentation/providers/penalties_providers.dart';
import 'package:vow/features/penalties/presentation/providers/penalty_proof_form.dart';

/// S17: the proof that the task of one penalty was done.
class PenaltyProofScreen extends ConsumerWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final penalty = ref.watch(penaltyProvider(id));
    final challengeId = penalty.value?.challengeId;
    final challenge = challengeId == null
        ? null
        : ref.watch(challengeProvider(challengeId));
    final uid = ref.watch(activeUidProvider);
    final isGone = [penalty, ?challenge].any(
      (v) =>
          !v.isLoading &&
          (v.error is PermissionFailure || v.error is NotFoundFailure),
    );
    if (!isGone &&
        uid != null &&
        penalty.hasValue &&
        (challenge?.hasValue ?? false)) {
      return _Form(
        uid: uid,
        penalty: penalty.requireValue,
        challenge: challenge!.requireValue,
      );
    }
    return Scaffold(
      key: const Key('penalty-proof'),
      appBar: AppBar(title: Text(l10n.penaltyProofTitle)),
      body: isGone
          ? AppEmptyView(
              icon: Icons.search_off_rounded,
              title: l10n.errorPenaltyNotFound,
              actionLabel: l10n.goBack,
              onAction: () => closeOrShowChallenges(context),
            )
          : loadingOrError(
              context,
              [penalty, ?challenge],
              onRetry: () {
                if (uid == null) return;
                ref.invalidate(penaltyOfProvider(uid, id));
                if (challengeId != null) {
                  ref.invalidate(challengeOfProvider(uid, challengeId));
                }
              },
            ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const new({
    required this.uid,
    required this.penalty,
    required this.challenge,
  });

  final String uid;

  /// As it is now.
  final Penalty penalty;
  final Challenge challenge;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final PenaltyProofFormProvider _provider = penaltyProofFormProvider(
    widget.uid,
    widget.penalty.id,
  );
  bool _wasTried = false;

  bool get _mayProve => penaltyActions(
    widget.penalty,
    widget.challenge,
    me: widget.uid,
  ).contains(PenaltyAction.submitProof);

  @override
  void initState() {
    super.initState();
    // Not while building, as it changes a provider.
    unawaited(
      Future(() async {
        // Without a form the photo stays where it is.
        if (!mounted || !_mayProve) return;
        await ref.read(_provider.notifier).recover();
      }),
    );
  }

  @override
  void didUpdateWidget(_Form oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Not while building, as it changes a provider.
    unawaited(Future(_closeIfSaved));
  }

  /// The server has what was sent, only its answer got lost (§11).
  void _closeIfSaved() {
    if (mounted && ref.read(_provider.notifier).settle(widget.penalty)) {
      _close();
    }
  }

  /// After the proof was sent.
  void _close() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.penaltyProofSent)));
    // A question over the form ("leave without sending?") has nothing left to
    // ask.
    Navigator.of(context).popUntil((route) => route is! PopupRoute);
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    context.canPop()
        ? context.pop()
        : context.pushReplacement(
            AppRoutes.penalties(widget.penalty.challengeId),
          );
  }

  Future<void> _add() async {
    final source = await askProofSource(context);
    if (source == null || !mounted) return;
    await ref.read(_provider.notifier).pick(source);
  }

  Future<void> _send() async {
    setState(() => _wasTried = true);
    final result = await ref.read(_provider.notifier).send(widget.penalty);
    if (mounted && result is Success) _close();
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    // Too late to stop, and soon done.
    if (ref.read(_provider).phase == PhotoFormPhase.sending) return;
    final confirmed = await confirmDestructive(
      context,
      title: l10n.checkInLeaveTitle,
      body: l10n.penaltyProofLeaveBody,
      action: l10n.goBack,
    );
    if (!confirmed || !mounted) return;
    final form = ref.read(_provider);
    // Sent while the question was open.
    if (form.isSent || form.phase == PhotoFormPhase.sending) return;
    unawaited(ref.read(_provider.notifier).cancel());
    closeOrShowChallenges(context);
  }

  /// Why nothing can be sent; `null` if it can.
  String? _blocked(AppLocalizations l10n) {
    if (_mayProve) return null;
    if (widget.penalty.userId != widget.uid) return l10n.penaltyNotYours;
    return widget.challenge.status == ChallengeStatus.frozen &&
            widget.penalty.status == PenaltyStatus.pending
        ? l10n.penaltyFrozen
        : l10n.errorPenaltyClosed;
  }

  String? _photoError(
    AppLocalizations l10n,
    PenaltyProofState form,
  ) => switch (form.failure) {
    // The picker could not read it.
    ValidationFailure() => l10n.photoInvalid,
    PhotoAccessFailure() => failureMessage(l10n, form.failure!),
    CheckInFailure(code: CheckInErrorCode.photoMissing) => failureMessage(
      l10n,
      form.failure!,
    ),
    CheckInFailure(code: CheckInErrorCode.invalidContent, field: 'photos') =>
      failureMessage(l10n, form.failure!),
    _ => _wasTried && form.photos.isEmpty ? l10n.checkInPhotoRequired : null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final form = ref.watch(_provider);
    // What was saved may have arrived while the form was busy.
    ref.listen(_provider.select((f) => f.isBusy), (_, isBusy) {
      if (!isBusy) unawaited(Future(_closeIfSaved));
    });
    // While it is on its way, the server may already show the new state.
    final blocked = form.phase == PhotoFormPhase.sending || form.isSent
        ? null
        : _blocked(l10n);
    final photoError = _photoError(l10n, form);
    final failure = switch (form.failure) {
      final failure? when photoError == null => failureMessage(l10n, failure),
      _ => null,
    };
    final Widget body;
    if (blocked != null && !form.hasUnsent && !form.isBusy) {
      body = AppEmptyView(
        icon: Icons.block_rounded,
        title: blocked,
        actionLabel: l10n.goBack,
        onAction: () => closeOrShowChallenges(context),
      );
    } else {
      body = Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(widget.challenge.title, style: theme.textTheme.titleLarge),
                if (widget.penalty.socialText case final task?)
                  Text(l10n.penaltyTask(task)),
                const SizedBox(height: AppSpacing.xs),
                if (blocked != null)
                  NoticeCard(
                    key: const Key('penalty-blocked'),
                    icon: Icons.block_rounded,
                    body: blocked,
                  ),
                SectionHeader(l10n.checkInPhotos),
                Text(
                  form.photos.isEmpty
                      ? l10n.checkInFirstPhoto
                      : l10n.checkInPhotosHint,
                ),
                const SizedBox(height: AppSpacing.xs),
                PhotoGrid(
                  photos: form.photos,
                  isPreparing: form.phase == PhotoFormPhase.preparing,
                  isLocked: form.isBusy || form.isSent,
                  pathOf: widget.penalty.photoPath,
                  onRemove: ref.read(_provider.notifier).remove,
                  onAdd: _add,
                ),
                if (photoError != null)
                  PhotoErrorText(photoError, key: const Key('photo-error')),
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
                  // Not the same words twice.
                  if (failure != null && failure != blocked)
                    PhotoErrorText(failure),
                  if (form.phase == PhotoFormPhase.uploading)
                    UploadProgress(
                      progress: form.progress,
                      onCancel: ref.read(_provider.notifier).cancel,
                    )
                  else ...[
                    if (form.phase == PhotoFormPhase.sending)
                      Semantics(
                        liveRegion: true,
                        child: Text(l10n.checkInSending),
                      ),
                    SubmitButton(
                      key: const Key('penalty-send'),
                      label: l10n.checkInSend,
                      loading: form.phase == PhotoFormPhase.sending,
                      onPressed: form.isBusy || form.isSent || blocked != null
                          ? null
                          : _send,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }
    return PopScope(
      canPop: !form.hasUnsent && !form.isBusy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        key: const Key('penalty-proof'),
        appBar: AppBar(title: Text(l10n.penaltyProofTitle)),
        body: body,
      ),
    );
  }
}
