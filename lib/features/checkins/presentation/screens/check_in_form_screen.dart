import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/core/widgets/tear_off_ticket.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_terms.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/proof_photo.dart';
import 'package:vow/features/checkins/domain/services/check_in_limits.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';
import 'package:vow/features/checkins/domain/services/check_in_window.dart';
import 'package:vow/features/checkins/presentation/providers/check_in_form.dart';
import 'package:vow/features/checkins/presentation/providers/check_ins_providers.dart';
import 'package:vow/features/checkins/presentation/providers/photo_uploader.dart';
import 'package:vow/features/checkins/presentation/screens/check_in_screen.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/photo_form_widgets.dart';
import 'package:vow/features/checkins/presentation/widgets/reason_dialog.dart';

/// S12: today's check-in of a challenge, or a change to one that is there.
class CheckInFormScreen extends ConsumerStatefulWidget {
  const new forToday(String this._challengeId, {super.key}) : _checkInId = null;

  /// Changes it, or adds the proof the moderator asked for.
  const new forCheckIn(String this._checkInId, {super.key})
    : _challengeId = null;

  final String? _challengeId;
  final String? _checkInId;

  @override
  ConsumerState<CheckInFormScreen> createState() => _CheckInFormScreenState();
}

class _CheckInFormScreenState extends ConsumerState<CheckInFormScreen> {
  /// The version the form was opened with.
  CheckIn? _original;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget._checkInId;
    final checkIn = id == null ? null : ref.watch(checkInProvider(id));
    final original = _original ??= checkIn?.value;
    final challengeId = widget._challengeId ?? original?.challengeId;
    final challenge = challengeId == null
        ? null
        : ref.watch(challengeProvider(challengeId));
    final mine = id != null || challengeId == null
        ? null
        : ref.watch(myCheckInsProvider(challengeId));
    final title = id == null
        ? l10n.checkInAdd
        : original?.status == CheckInStatus.needsMoreProof
        ? l10n.checkInAddProof
        : l10n.checkInEdit;

    final Widget body;
    final failure = [
      checkIn,
      challenge,
    ].map((v) => v == null || v.isLoading ? null : v.error).nonNulls;
    final isOpen =
        (challenge?.hasValue ?? false) &&
        (id == null ? mine!.hasValue : original != null);
    final isGone = failure.any(
      (f) => f is PermissionFailure || f is NotFoundFailure,
    );
    if (isGone && (!isOpen || checkIn?.value == null)) {
      body = CheckInGoneView(
        title: id == null ? l10n.challengeNoAccess : l10n.checkInGone,
      );
    } else if (isOpen) {
      return _Form(
        title: title,
        challenge: challenge!.requireValue,
        original: original,
        current: checkIn?.value,
        checkIns: mine?.value ?? const [],
      );
    } else {
      body =
          loadingOrError(
            context,
            [?checkIn, ?challenge, ?mine],
            onRetry: () {
              final me = ref.read(activeUidProvider);
              if (me == null) return;
              if (id != null) ref.invalidate(checkInOfProvider(me, id));
              if (challengeId == null) return;
              ref
                ..invalidate(challengeOfProvider(me, challengeId))
                ..invalidate(ownCheckInsOfProvider(me, challengeId));
            },
          ) ??
          const SizedBox.shrink();
    }
    final colors = TicketColors.of(context);
    return Scaffold(
      key: const Key('check-in-form'),
      backgroundColor: colors.ground,
      appBar: AppBar(
        backgroundColor: colors.ground,
        foregroundColor: colors.onGround,
        title: Text(title),
      ),
      body: PaperSheet(child: body),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const new({
    required this.title,
    required this.challenge,
    required this.original,
    required this.current,
    required this.checkIns,
  });

  final String title;
  final Challenge challenge;
  final CheckIn? original;

  /// [original] as it is now.
  final CheckIn? current;

  /// The own ones, for a new check-in.
  final List<CheckIn> checkIns;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form>
    with SingleTickerProviderStateMixin {
  late final _tear = AnimationController(
    vsync: this,
    duration: TearOffTicket.duration,
  )..addListener(_watchTear);

  /// The stub is out of sight, or nobody waits for it any more.
  final _isGone = Completer<void>();
  late final _note = TextEditingController(text: widget.original?.note);
  late final CheckInFormProvider _provider = checkInFormProvider(
    widget.challenge.id,
    widget.original,
  );

  /// Today when the form was opened.
  late final CalendarDay _openedOn = _today(ref.read(minuteClockProvider));
  bool _wasTried = false;

  /// The server has it: the stub is on its way.
  bool _isTorn = false;

  Challenge get _challenge => widget.challenge;
  bool get _isExtraProof =>
      widget.original?.status == CheckInStatus.needsMoreProof;

  CalendarDay _today(DateTime now) => windowState(_challenge.settings, now).day;

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
    // Not while building, as it changes a provider.
    unawaited(
      Future(() async {
        if (!mounted) return;
        await ref
            .read(_provider.notifier)
            .recover(widget.original?.day ?? _openedOn);
      }),
    );
  }

  @override
  void didUpdateWidget(_Form oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Not while building, as it changes a provider.
    unawaited(Future(_closeIfSaved));
  }

  @override
  void dispose() {
    if (!_isGone.isCompleted) _isGone.complete();
    _tear.dispose();
    _note.dispose();
    super.dispose();
  }

  /// The server has what was sent, only its answer got lost (§11).
  void _closeIfSaved() {
    if (!mounted) return;
    final form = ref.read(_provider.notifier);
    final note = _isExtraProof ? null : _noteText;
    for (final saved in [?widget.current, ...widget.checkIns]) {
      if (form.settle(saved, note)) {
        unawaited(_close(saved.userId, saved.day));
        return;
      }
    }
  }

  void _watchTear() {
    if (_tear.value >= TearOffTicket.seen && !_isGone.isCompleted) {
      _isGone.complete();
    }
  }

  /// After the check-in was sent.
  Future<void> _close(String? me, CalendarDay day) async {
    final text = _sentText(AppLocalizations.of(context));
    final messenger = ScaffoldMessenger.of(context);
    var isOnScreen = _closeQuestions();
    if (isOnScreen && !MediaQuery.disableAnimationsOf(context)) {
      setState(() => _isTorn = true);
      _tear.forward();
      await _isGone.future;
      isOnScreen = mounted && _closeQuestions();
    }
    if (messenger.mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
    if (!isOnScreen || !mounted) return;
    if (context.canPop()) {
      context.pop();
    } else if (me != null) {
      _open(me, day);
    }
  }

  String _sentText(AppLocalizations l10n) => widget.original == null
      ? l10n.checkInSent
      : _isExtraProof
      ? l10n.checkInProofSent
      : l10n.checkInEdited;

  /// Dialogs and sheets over the form ("leave without sending?") have nothing
  /// left to ask. Whether the form is what is on the screen then.
  bool _closeQuestions() {
    Navigator.of(context).popUntil((route) => route is! PopupRoute);
    return ModalRoute.of(context)?.isCurrent ?? false;
  }

  String? get _noteText {
    final text = _note.text.trim();
    return text.isEmpty ? null : text;
  }

  bool _isDirty(CheckInFormState form) =>
      !form.isSent &&
      (form.hasNewContent ||
          (!_isExtraProof && _noteText != widget.original?.note));

  /// Why nothing can be sent now; `null` if it can.
  String? _blocked(AppLocalizations l10n, DateTime now) {
    final settings = _challenge.settings;
    final format = ChallengeFormat.of(context);
    final outside = l10n.checkInWindowIs(format.window(settings.checkInWindow));
    final me = ref.watch(activeUidProvider) ?? '';
    if (_challenge.status != ChallengeStatus.active ||
        !isPlaying(_challenge, me)) {
      return l10n.errorChallengeNotActive;
    }
    final current = widget.current ?? widget.original;
    if (current != null) {
      final actions = checkInActions(current, _challenge, me: me, now: now);
      if (_isExtraProof) {
        return actions.contains(CheckInAction.addProof)
            ? null
            : current.status == CheckInStatus.needsMoreProof
            ? l10n.errorDeadlinePassed
            : l10n.errorCheckInClosed;
      }
      return actions.contains(CheckInAction.edit)
          ? null
          : current.userId == me &&
                current.status == CheckInStatus.pendingReview &&
                current.lastReviewId == null
          ? outside
          : l10n.errorCheckInClosed;
    }
    final card = todayCard(_challenge, widget.checkIns, me: me, now: now);
    return switch (card?.state) {
      null => l10n.errorChallengeNotActive,
      TodayState.open => null,
      TodayState.notOpenYet => l10n.todayOpensAt(
        format.clock(
          card!.until!,
          settings.timezone,
          ref.watch(deviceTimezoneProvider).value,
        ),
      ),
      TodayState.closed => outside,
      TodayState.weekComplete => l10n.todayWeekComplete,
      _ => l10n.errorAlreadySubmitted,
    };
  }

  Future<void> _add(CalendarDay day) async {
    final source = _challenge.settings.cameraOnly
        ? ProofSource.camera
        : await askProofSource(context);
    if (source == null || !mounted) return;
    await ref.read(_provider.notifier).pick(source, day);
  }

  Future<void> _send(CalendarDay day) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _wasTried = true);
    // Not what the server said about the last attempt: this one may do better.
    if (ref.read(_provider).photos.isEmpty || _noteProblem(l10n) != null) {
      return;
    }
    final result = await ref
        .read(_provider.notifier)
        .send(day, _isExtraProof ? null : _noteText, current: widget.current);
    if (!mounted) return;
    final me = ref.read(activeUidProvider);
    switch (result) {
      case Success():
        await _close(me, day);
      case Err(failure: CheckInFailure(code: CheckInErrorCode.alreadySubmitted))
          when me != null:
        if (_closeQuestions()) _open(me, day);
      case Err(failure: CheckInFailure(code: CheckInErrorCode.dayChanged)):
        ref.invalidate(minuteClockProvider);
      case Err():
        // The saved check-in may have arrived before the error.
        _closeIfSaved();
      case null:
        break;
    }
  }

  void _open(String me, CalendarDay day) => context.pushReplacement(
    AppRoutes.checkIn(
      widget.original?.id ?? CheckIn.idOf(_challenge.id, me, day),
    ),
  );

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    // Too late to stop, and soon done.
    if (ref.read(_provider).phase == PhotoFormPhase.sending) return;
    final confirmed = await confirmDestructive(
      context,
      title: l10n.checkInLeaveTitle,
      body: l10n.checkInLeaveBody,
      action: l10n.goBack,
    );
    if (!confirmed || !mounted) return;
    final form = ref.read(_provider);
    // Sent while the question was open.
    if (form.isSent || form.phase == PhotoFormPhase.sending) return;
    unawaited(ref.read(_provider.notifier).cancel());
    closeOrShowChallenges(context);
  }

  String? _photoError(AppLocalizations l10n) {
    final form = ref.read(_provider);
    return switch (form.failure) {
      // The picker could not read it.
      ValidationFailure() => l10n.photoInvalid,
      PhotoAccessFailure() => failureMessage(l10n, form.failure!),
      CheckInFailure(
        code: CheckInErrorCode.photoMissing || CheckInErrorCode.cameraRequired,
      ) =>
        failureMessage(l10n, form.failure!),
      CheckInFailure(code: CheckInErrorCode.invalidContent, field: 'photos') =>
        failureMessage(l10n, form.failure!),
      _ => _wasTried && form.photos.isEmpty ? l10n.checkInPhotoRequired : null,
    };
  }

  /// What can be told without the server.
  String? _noteProblem(AppLocalizations l10n) => _isExtraProof
      ? null
      : textError(l10n, _note.text) ??
            (_wasTried && _challenge.settings.noteRequired && _noteText == null
                ? l10n.errorNoteRequired
                : null);

  String? _noteError(AppLocalizations l10n) {
    if (_isExtraProof) return null;
    final failure = ref.read(_provider).failure;
    return _noteProblem(l10n) ??
        (failure is CheckInFailure &&
                (failure.code == CheckInErrorCode.noteRequired ||
                    failure.field == 'note')
            ? failureMessage(l10n, failure)
            : null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final form = ref.watch(_provider);
    final now = ref.watch(minuteClockProvider);
    final day = widget.original?.day ?? _today(now);
    final isDirty = _isDirty(form);
    // While it is on its way, the server may already show the new state.
    final blocked = form.phase == PhotoFormPhase.sending || form.isSent
        ? null
        : _blocked(l10n, now);
    final photoError = _photoError(l10n);
    final noteError = _noteError(l10n);
    final failure = form.failure;
    final colors = TicketColors.of(context);
    final Widget body;
    if (blocked != null && !isDirty && !form.isBusy) {
      final me = ref.watch(activeUidProvider);
      final exists =
          widget.original != null || widget.checkIns.any((c) => c.day == day);
      body = PaperSheet(
        child: AppEmptyView(
          icon: Icons.schedule_rounded,
          title: blocked,
          actionLabel: exists ? l10n.checkInTitle : l10n.goBack,
          onAction: exists && me != null
              ? () => _open(me, day)
              : () => closeOrShowChallenges(context),
        ),
      );
    } else {
      body = Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
        child: TearOffTicket(
          tear: _tear,
          isTorn: _isTorn,
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_challenge.title, style: theme.textTheme.headlineSmall),
                Text(
                  ChallengeFormat.of(context).shortDay(day),
                  style: TextStyle(color: colors.faded),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (blocked != null)
                  NoticeCard(
                    key: const Key('check-in-blocked'),
                    icon: Icons.schedule_rounded,
                    body: blocked,
                  )
                else
                  _TimeLeft(
                    until: _isExtraProof
                        ? widget.original!.deadline
                        : windowState(_challenge.settings, now).next,
                    now: now,
                  ),
                if (widget.original == null && day != _openedOn)
                  NoticeCard(
                    key: const Key('day-changed'),
                    icon: Icons.event_repeat_rounded,
                    body: l10n.errorDayChanged,
                  ),
                SectionHeader(l10n.checkInPhotos),
                Text(
                  _isExtraProof
                      ? l10n.checkInOldPhotosStay
                      : form.photos.isEmpty
                      ? l10n.checkInFirstPhoto
                      : l10n.checkInPhotosHint,
                ),
                if (_challenge.settings.cameraOnly) Text(l10n.proofCameraOnly),
                const SizedBox(height: AppSpacing.xs),
                PhotoGrid(
                  photos: form.photos,
                  isPreparing: form.phase == PhotoFormPhase.preparing,
                  isLocked: form.isBusy || form.isSent,
                  pathOf: (mediaId) => widget.original!.photoPath(mediaId),
                  onRemove: ref.read(_provider.notifier).remove,
                  onAdd: () => _add(day),
                  isRoomy: true,
                ),
                if (photoError != null)
                  PhotoErrorText(photoError, key: const Key('photo-error')),
                if (!_isExtraProof) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    key: const Key('check-in-note'),
                    controller: _note,
                    enabled: !form.isBusy && !form.isSent,
                    minLines: 2,
                    maxLines: 6,
                    maxLength: CheckInLimits.maxText,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: _challenge.settings.noteRequired
                          ? l10n.checkInNote
                          : l10n.checkInNoteOptional,
                      errorText: noteError,
                      errorMaxLines: 3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          stub: _Stub(
            status: form.phase == PhotoFormPhase.sending
                ? l10n.checkInSending
                : form.isSent
                ? _sentText(l10n)
                : null,
            window: _isExtraProof
                ? null
                : ChallengeFormat.of(context)
                      .window(_challenge.settings.checkInWindow),
            error: failure != null && photoError == null && noteError == null
                ? _message(l10n, failure)
                : null,
            action: form.phase == PhotoFormPhase.uploading
                ? UploadProgress(
                    progress: form.progress,
                    onCancel: ref.read(_provider.notifier).cancel,
                  )
                // As it was pressed, also while it flies away.
                : IgnorePointer(
                    ignoring: form.isSent,
                    child: SubmitButton(
                      key: const Key('check-in-send'),
                      label: l10n.checkInSend,
                      loading: form.phase == PhotoFormPhase.sending,
                      onPressed: form.isSent
                          ? () {}
                          : form.isBusy || blocked != null
                          ? null
                          : () => _send(day),
                    ),
                  ),
          ),
        ),
      );
    }
    return PopScope(
      canPop: !isDirty && !form.isBusy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        key: const Key('check-in-form'),
        backgroundColor: colors.ground,
        // In the body, so that the stub flies over the bar and not behind it.
        body: Column(
          children: [
            SizedBox(
              height: kToolbarHeight + MediaQuery.paddingOf(context).top,
              child: AppBar(
                backgroundColor: colors.ground,
                foregroundColor: colors.onGround,
                title: Text(widget.title),
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Align(alignment: Alignment.topCenter, child: body),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _message(AppLocalizations l10n, Failure failure) => switch (failure) {
    CheckInFailure(code: CheckInErrorCode.windowClosed) => l10n.checkInWindowIs(
      ChallengeFormat.of(context).window(_challenge.settings.checkInWindow),
    ),
    _ => failureMessage(l10n, failure),
  };
}

class _TimeLeft extends StatelessWidget {
  const new({required this.until, required this.now});

  final DateTime? until;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final until = this.until;
    return until == null
        ? const SizedBox.shrink()
        : InfoRow(Icons.timer_outlined, [
            l10n.timeLeft(durationText(l10n, until.difference(now))),
          ]);
  }
}

/// What is torn off: how it stands, and the button that sends it.
class _Stub extends StatelessWidget {
  const new({
    required this.status,
    required this.window,
    required this.error,
    required this.action,
  });

  /// While it is sent and after that.
  final String? status;

  /// When proof can be handed in.
  final String? window;
  final String? error;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: TicketColors.of(context).faded);
    final line = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        if (error case final error?) PhotoErrorText(error),
        if (status case final status?)
          Semantics(liveRegion: true, child: Text(status, style: style))
        else if (window case final window?)
          Text(
            '${AppLocalizations.of(context).termsWindow} · $window',
            style: style,
          ),
        action,
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        20,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: MediaQuery.disableAnimationsOf(context)
          ? line
          : AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: line,
            ),
    );
  }
}
