import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/value_objects/display_name.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';
import 'package:vow/features/auth/presentation/providers/auth_controllers.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/auth/presentation/widgets/timezone_picker.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/profile/presentation/providers/avatar_controller.dart';
import 'package:vow/features/profile/presentation/widgets/avatar_editor.dart';

/// S06: username, display name and time zone (BR-03, BR-04). On success the
/// `users/{uid}` stream changes and the route guard opens /home.
class SetupProfileScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SetupProfileScreen> createState() => _SetupProfileScreenState();
}

class _SetupProfileScreenState extends ConsumerState<SetupProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _displayName = TextEditingController();
  final _usernameFocus = FocusNode();
  final _displayNameFocus = FocusNode();
  String? _timezone;
  final _usernameError = ServerFieldError();

  @override
  void dispose() {
    _username.dispose();
    _displayName.dispose();
    _usernameFocus.dispose();
    _displayNameFocus.dispose();
    super.dispose();
  }

  String _effectiveTimezone() =>
      _timezone ?? ref.read(deviceTimezoneProvider).value ?? defaultTimezone;

  Future<void> _pickTimezone() async {
    final picked = await showTimezonePicker(
      context,
      selected: _effectiveTimezone(),
    );
    if (picked != null && mounted) setState(() => _timezone = picked);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    _usernameError.clear();
    final valid = validateAndFocus(_form, [
      (_usernameFocus, () => AuthValidators.username(l10n, _username.text)),
      (
        _displayNameFocus,
        () => AuthValidators.displayName(l10n, _displayName.text),
      ),
    ]);
    if (!valid) return;
    final username = switch (Username.create(_username.text)) {
      Success(:final value) => value,
      Err() => null,
    };
    if (username == null) return;
    // Outlives this screen, which closes as soon as the profile is complete.
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(setupProfileControllerProvider.notifier)
        .submit(
          username: username,
          displayName: _displayName.text,
          timezone: _effectiveTimezone(),
          photoUrl: ref.read(avatarControllerProvider(attach: false)).url,
          onPhotoFailed: () => messenger.showSnackBar(
            SnackBar(content: Text(l10n.setupPhotoFailed)),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(setupProfileControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        if (error case AuthFailure(code: AuthErrorCode.usernameTaken)) {
          _usernameError.show(_form, l10n.errorUsernameTaken, _usernameFocus);
        } else {
          showSnack(context, failureMessage(l10n, error));
        }
      }
    });
    final loading = ref.watch(setupProfileControllerProvider).isLoading;
    final photoBusy = ref.watch(
      avatarControllerProvider(attach: false).select((s) => s.isBusy),
    );
    final deviceZone = ref.watch(deviceTimezoneProvider).value;
    final zone = _timezone ?? deviceZone ?? defaultTimezone;

    return AuthScaffold(
      title: l10n.setupProfileTitle,
      subtitle: l10n.setupProfileSubtitle,
      children: [
        // The initial follows the name as it is typed.
        ListenableBuilder(
          listenable: _displayName,
          builder: (_, _) => AvatarEditor(
            name: _displayName.text,
            attach: false,
            enabled: !loading,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('setup-username'),
                controller: _username,
                focusNode: _usernameFocus,
                enabled: !loading,
                autocorrect: false,
                enableSuggestions: false,
                maxLength: Username.maxLength,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _usernameError.onEdited(_form),
                decoration: InputDecoration(
                  labelText: l10n.usernameLabel,
                  helperText: l10n.usernameHelper,
                  prefixText: '@',
                ),
                validator: _usernameError.wrap(
                  (v) => AuthValidators.username(l10n, v),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('setup-display-name'),
                controller: _displayName,
                focusNode: _displayNameFocus,
                enabled: !loading,
                maxLength: DisplayName.maxLength,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(labelText: l10n.displayNameLabel),
                validator: (v) => AuthValidators.displayName(l10n, v),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ListTile(
          key: const Key('setup-timezone'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.public_rounded),
          title: Text(l10n.timezoneLabel),
          subtitle: Text(zone),
          trailing: const Icon(Icons.chevron_right_rounded),
          enabled: !loading,
          onTap: _pickTimezone,
        ),
        const SizedBox(height: AppSpacing.lg),
        SubmitButton(
          key: const Key('setup-submit'),
          label: l10n.setupProfileSubmit,
          loading: loading,
          // Wait for a photo on its way; it can be cancelled.
          onPressed: photoBusy ? null : _submit,
        ),
      ],
    );
  }
}
