import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/reports/domain/entities/report.dart';
import 'package:vow/features/reports/presentation/providers/report_controller.dart';

/// Asks for a reason and reports a person or a check-in (FR-SOC-04).
///
/// [messenger] shows the thank-you, as [context] may belong to the navigator.
Future<void> showReportDialog(
  BuildContext context,
  ScaffoldMessengerState messenger,
  ReportTargetType type,
  String targetId,
) async {
  final thanks = AppLocalizations.of(context).userReportSent;
  final sent = await showDialog<bool>(
    context: context,
    builder: (_) => _ReportDialog(type: type, targetId: targetId),
  );
  if ((sent ?? false) && messenger.mounted) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(thanks)));
  }
}

class _ReportDialog extends ConsumerStatefulWidget {
  const new({required this.type, required this.targetId});

  final ReportTargetType type;
  final String targetId;

  @override
  ConsumerState<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<_ReportDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final sent = await ref
        .read(reportControllerProvider.notifier)
        .report(widget.type, widget.targetId, _reason.text);
    if (sent && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(reportControllerProvider);
    final error = state.error;
    final isCheckIn = widget.type == ReportTargetType.checkin;
    return AlertDialog(
      scrollable: true,
      title: Text(isCheckIn ? l10n.checkInReport : l10n.userReportTitle),
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isCheckIn ? l10n.checkInReportBody : l10n.userReportBody),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('report-reason'),
              controller: _reason,
              enabled: !state.isLoading,
              maxLength: ReportReason.maxLength,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.userReportReason),
              validator: (v) => ReportReason.isValid(v ?? '')
                  ? null
                  : l10n.validationRequired,
            ),
            if (error != null && !state.isLoading)
              Text(
                failureMessage(l10n, error),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: AppSpacing.md),
            SubmitButton(
              key: const Key('report-send'),
              label: l10n.userReportSend,
              loading: state.isLoading,
              onPressed: _send,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: state.isLoading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
