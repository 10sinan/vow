import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/presentation/widgets/admin_format.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

/// What to do about something, and why (BR-06). Keeps what was typed when the
/// content around it is loaded again (§9).
class DecisionForm extends StatefulWidget {
  const new({
    required this.type,
    required this.contentOptions,
    required this.accountOptions,
    required this.canClose,
    required this.isBusy,
    required this.onSubmit,
    this.failure,
    this.fixed,
    super.key,
  });

  final ReportTargetType type;

  /// What is possible, besides doing nothing.
  final List<ContentAction> contentOptions;
  final List<AccountAction> accountOptions;

  /// Whether there is a report that can be closed without doing anything.
  final bool canClose;
  final bool isBusy;

  /// Why the last attempt failed.
  final Failure? failure;

  /// Decided already: only the reason is asked for.
  final ContentAction? fixed;

  final void Function(ModerationDecision decision) onSubmit;

  @override
  State<DecisionForm> createState() => _DecisionFormState();
}

class _DecisionFormState extends State<DecisionForm> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  late ContentAction _content = widget.fixed ?? ContentAction.none;
  AccountAction _account = AccountAction.none;
  SuspensionLength _length = SuspensionLength.day;

  @override
  void didUpdateWidget(DecisionForm old) {
    super.didUpdateWidget(old);
    // Somebody else may have done it meanwhile.
    if (!widget.contentOptions.contains(_content)) {
      _content = ContentAction.none;
    }
    if (!widget.accountOptions.contains(_account)) {
      _account = AccountAction.none;
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  ModerationDecision get _decision => ModerationDecision(
    content: _content,
    account: _account,
    length: _length,
    reason: _reason.text.trim(),
  );

  Future<void> _submit() async {
    final decision = _decision;
    if (!decision.doesNothing && !(_form.currentState?.validate() ?? false)) {
      return;
    }
    // What the admin is looking at now, not what arrives while they think.
    final submit = widget.onSubmit;
    if (decision.needsConfirmation) {
      final l10n = AppLocalizations.of(context);
      final confirmed = await confirmDestructive(
        context,
        title: l10n.adminApplyTitle,
        body: consequences(l10n, widget.type, decision),
        action: l10n.adminApply,
      );
      if (!confirmed || !mounted) return;
    }
    submit(decision);
  }

  String? _reasonError(AppLocalizations l10n, String text) =>
      ModerationReason.isValid(text)
      ? null
      : text.trim().length < ModerationReason.minLength
      ? l10n.reasonTooShort(ModerationReason.minLength)
      : l10n.textTooLong(ModerationReason.maxLength);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isEnabled = !widget.isBusy;
    final doesNothing = _decision.doesNothing;
    final failure = widget.failure;
    final isRead =
        _account == AccountAction.warn ||
        _account == AccountAction.suspend ||
        _account == AccountAction.ban;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.fixed == null && widget.contentOptions.isNotEmpty) ...[
            SectionHeader(l10n.adminContentAction),
            RadioGroup<ContentAction>(
              groupValue: _content,
              onChanged: (v) => setState(() => _content = v!),
              child: Column(
                children: [
                  for (final a in [
                    ContentAction.none,
                    ...widget.contentOptions,
                  ])
                    RadioListTile(
                      key: Key('content-${a.name}'),
                      contentPadding: EdgeInsets.zero,
                      value: a,
                      enabled: isEnabled,
                      title: Text(contentLabel(l10n, widget.type, a)),
                    ),
                ],
              ),
            ),
          ],
          if (widget.accountOptions.isNotEmpty) ...[
            SectionHeader(l10n.adminAccountAction),
            RadioGroup<AccountAction>(
              groupValue: _account,
              onChanged: (v) => setState(() => _account = v!),
              child: Column(
                children: [
                  for (final a in [
                    AccountAction.none,
                    ...widget.accountOptions,
                  ])
                    RadioListTile(
                      key: Key('account-${a.name}'),
                      contentPadding: EdgeInsets.zero,
                      value: a,
                      enabled: isEnabled,
                      title: Text(accountLabel(l10n, a)),
                    ),
                ],
              ),
            ),
            if (_account == AccountAction.suspend)
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final length in SuspensionLength.values)
                    ChoiceChip(
                      key: Key('days-${length.days}'),
                      label: Text(l10n.adminDays(length.days)),
                      selected: _length == length,
                      onSelected: isEnabled
                          ? (_) => setState(() => _length = length)
                          : null,
                    ),
                ],
              ),
          ],
          // Stays in place, so that the text survives a change of mind.
          Offstage(
            offstage: doesNothing,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: TextFormField(
                key: const Key('decision-reason'),
                controller: _reason,
                enabled: isEnabled,
                maxLength: ModerationReason.maxLength,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.adminReason,
                  helperText: isRead
                      ? l10n.adminReasonShown
                      : l10n.adminReasonHidden,
                  helperMaxLines: 3,
                  errorMaxLines: 3,
                ),
                validator: (text) => _reasonError(l10n, text ?? ''),
              ),
            ),
          ),
          if (failure != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  failureMessage(l10n, failure),
                  key: const Key('decision-error'),
                  style: TextStyle(color: scheme.error),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          SubmitButton(
            key: const Key('decision-send'),
            label: doesNothing && widget.canClose
                ? l10n.adminDismiss
                : l10n.adminApply,
            loading: widget.isBusy,
            onPressed: doesNothing && !widget.canClose ? null : _submit,
          ),
        ],
      ),
    );
  }
}
