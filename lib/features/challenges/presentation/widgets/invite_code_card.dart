import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/share/share_text.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';

/// The code to join with, to copy or to share as text (D11).
class InviteCodeCard extends ConsumerWidget {
  const new({required this.code, required this.title, super.key});

  final String code;

  /// Title of the challenge.
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.inviteCodeTitle, style: theme.textTheme.titleSmall),
            Row(
              children: [
                Expanded(
                  child: Text(
                    code,
                    key: const Key('invite-code'),
                    // Letter by letter for screen readers.
                    semanticsLabel: code.split('').join(' '),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      letterSpacing: 4,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('invite-code-copy'),
                  tooltip: l10n.inviteCodeCopy,
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (context.mounted) {
                      showSnack(context, l10n.inviteCodeCopied);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              key: const Key('invite-code-share'),
              icon: const Icon(Icons.share_rounded),
              label: Text(l10n.inviteCodeShare),
              onPressed: () => ref.read(shareTextProvider)(
                l10n.inviteCodeMessage(title, code),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
