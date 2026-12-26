import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/checkins/domain/services/check_in_limits.dart';

/// Asks why, before a rejection, an appeal or a request for more proof.
/// Returns the trimmed text, empty if none was given and [isRequired] is
/// `false`, or `null` if the user backed out.
Future<String?> askReason(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool isRequired = true,
}) => showDialog<String>(
  context: context,
  builder: (_) => _ReasonDialog(
    title: title,
    body: body,
    action: action,
    isRequired: isRequired,
  ),
);

/// What is wrong with a [text]; the server counts the same way.
String? textError(AppLocalizations l10n, String text, {int min = 0}) {
  final length = text.trim().length;
  return length < min
      ? l10n.reasonTooShort(min)
      : length > CheckInLimits.maxText
      ? l10n.textTooLong(CheckInLimits.maxText)
      : null;
}

class _ReasonDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.body,
    required this.action,
    required this.isRequired,
  });

  final String title;
  final String body;
  final String action;
  final bool isRequired;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _send() {
    if (_form.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_reason.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.body),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('reason'),
              controller: _reason,
              maxLength: CheckInLimits.maxText,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: widget.isRequired
                    ? l10n.reviewReason
                    : l10n.reviewReasonOptional,
                errorMaxLines: 3,
              ),
              validator: (text) => textError(
                l10n,
                text ?? '',
                min: widget.isRequired ? CheckInLimits.minReason : 0,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('reason-send'),
          onPressed: _send,
          child: Text(widget.action),
        ),
      ],
    );
  }
}
