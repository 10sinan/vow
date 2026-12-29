import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';
import 'package:vow/features/auth/presentation/providers/auth_controllers.dart';
import 'package:vow/features/auth/presentation/widgets/password_field.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/settings/presentation/widgets/settings_sections.dart';

/// S22: notifications, appearance, privacy and the account (modules/auth §2.1,
/// modules/profile-friends §8.3).
class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    // BR-09: re-authenticate first, then confirm, then delete.
    final reauthed = await showDialog<bool>(
      context: context,
      builder: (_) => const _ReauthDialog(),
    );
    if (reauthed != true || !context.mounted) return;
    // On success the dialog reports it itself: the route guard replaces this
    // screen as soon as the account is gone.
    await showDialog<bool>(
      context: context,
      builder: (_) => const _ConfirmDeleteDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final loading = ref.watch(accountControllerProvider).isLoading;
    ref.listen(accountControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        // Dialogs show their own errors; this covers sign-out.
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          showSnack(context, failureMessage(l10n, error));
        }
      }
    });

    return Scaffold(
      key: const Key('settings'),
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          SettingsHeader(l10n.settingsNotificationsSection),
          const NotificationSettings(),
          SettingsHeader(l10n.settingsAppearanceSection),
          const AppearanceSettings(),
          SettingsHeader(l10n.settingsPrivacySection),
          ListTile(
            key: const Key('settings-blocked'),
            leading: const Icon(Icons.block_rounded),
            title: Text(l10n.blockedUsers),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(AppRoutes.blockedUsers),
          ),
          if (ref.watch(isAdminProvider)) ...[
            SettingsHeader(l10n.adminTitle),
            ListTile(
              key: const Key('settings-admin'),
              leading: const Icon(Icons.admin_panel_settings_rounded),
              title: Text(l10n.adminTitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.admin),
            ),
          ],
          SettingsHeader(l10n.settingsAccountSection),
          ListTile(
            key: const Key('settings-sign-out'),
            leading: const Icon(Icons.logout_rounded),
            title: Text(l10n.signOut),
            enabled: !loading,
            onTap: () => ref.read(accountControllerProvider.notifier).signOut(),
          ),
          ListTile(
            key: const Key('settings-delete-account'),
            leading: Icon(
              Icons.delete_forever_rounded,
              color: theme.colorScheme.error,
            ),
            title: Text(
              l10n.deleteAccount,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            enabled: !loading,
            onTap: () => _deleteAccount(context, ref),
          ),
        ],
      ),
    );
  }
}

class _ReauthDialog extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_ReauthDialog> createState() => _ReauthDialogState();
}

class _ReauthDialogState extends ConsumerState<_ReauthDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _focus = FocusNode();
  final _error = ServerFieldError();

  @override
  void dispose() {
    _password.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _error.clear();
    if (!(_form.currentState?.validate() ?? false)) return;
    final notifier = ref.read(accountControllerProvider.notifier);
    final ok = await notifier.reauthenticate(_password.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else if (ref.read(accountControllerProvider) case AsyncError(
      :final error,
    )) {
      _error.show(
        _form,
        failureMessage(AppLocalizations.of(context), error),
        _focus,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loading = ref.watch(accountControllerProvider).isLoading;
    return AlertDialog(
      title: Text(l10n.deleteAccountReauthTitle),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.deleteAccountReauthBody),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              key: const Key('reauth-password'),
              controller: _password,
              label: l10n.passwordLabel,
              enabled: !loading,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              focusNode: _focus,
              onChanged: (_) => _error.onEdited(_form),
              validator: _error.wrap((v) => AuthValidators.required(l10n, v)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        _DialogActionButton(
          key: const Key('reauth-continue'),
          label: l10n.continueLabel,
          loading: loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _ConfirmDeleteDialog extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_ConfirmDeleteDialog> createState() =>
      _ConfirmDeleteDialogState();
}

class _ConfirmDeleteDialogState extends ConsumerState<_ConfirmDeleteDialog> {
  String? _error;

  Future<void> _delete() async {
    setState(() => _error = null);
    // Deleting signs the user out, so the route guard may replace Settings
    // and close this dialog before the call returns. Capture the root
    // messenger now; it outlives both.
    final messenger = ScaffoldMessenger.of(context);
    final doneText = AppLocalizations.of(context).deleteAccountDone;
    final ok = await ref
        .read(accountControllerProvider.notifier)
        .deleteAccount();
    if (ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(doneText)));
      if (mounted) Navigator.of(context).pop(true);
      return;
    }
    if (!mounted) return;
    if (ref.read(accountControllerProvider) case AsyncError(:final error)) {
      setState(
        () => _error = failureMessage(AppLocalizations.of(context), error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final loading = ref.watch(accountControllerProvider).isLoading;
    return AlertDialog(
      title: Text(l10n.deleteAccountConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.deleteAccountConfirmBody),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        _DialogActionButton(
          key: const Key('delete-confirm'),
          label: l10n.delete,
          loading: loading,
          destructive: true,
          onPressed: _delete,
        ),
      ],
    );
  }
}

class _DialogActionButton extends StatelessWidget {
  const new({
    required this.label,
    required this.loading,
    required this.onPressed,
    this.destructive = false,
    super.key,
  });

  final String label;
  final bool loading;
  final bool destructive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      style: destructive
          ? FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            )
          : null,
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}
