import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';
import 'package:vow/features/auth/presentation/providers/auth_controllers.dart';
import 'package:vow/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:vow/features/auth/presentation/widgets/password_field.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';

/// S04: e-mail, password, confirmation and KVKK consent.
class RegisterScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _consentFocus = FocusNode();
  var _consent = false;
  var _submitted = false;

  /// Server-side errors shown under the matching field (E3).
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    for (final c in [_email, _password, _confirm]) {
      c.dispose();
    }
    for (final f in [
      _emailFocus,
      _passwordFocus,
      _confirmFocus,
      _consentFocus,
    ]) {
      f.dispose();
    }
    super.dispose();
  }

  String? _confirmError(AppLocalizations l10n, String? v) {
    if ((v ?? '').isEmpty) return l10n.validationRequired;
    return v == _password.text ? null : l10n.validationPasswordMismatch;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _emailError = null;
      _passwordError = null;
    });
    final valid = validateAndFocus(_form, [
      (_emailFocus, () => AuthValidators.email(l10n, _email.text)),
      (_passwordFocus, () => AuthValidators.newPassword(l10n, _password.text)),
      (_confirmFocus, () => _confirmError(l10n, _confirm.text)),
    ]);
    if (!valid) return;
    if (!_consent) {
      _consentFocus.requestFocus();
      return;
    }
    final password = switch (Password.create(_password.text)) {
      Success(:final value) => value,
      Err() => null,
    };
    if (password == null) return;
    await ref
        .read(registerControllerProvider.notifier)
        .submit(email: _email.text, password: password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(registerControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        switch (error) {
          case AuthFailure(
            code: AuthErrorCode.emailInUse || AuthErrorCode.invalidEmail,
          ):
            setState(() => _emailError = failureMessage(l10n, error));
            _emailFocus.requestFocus();
          case AuthFailure(code: AuthErrorCode.weakPassword):
            setState(() => _passwordError = failureMessage(l10n, error));
            _passwordFocus.requestFocus();
          default:
            showSnack(context, failureMessage(l10n, error));
        }
      }
    });
    final loading = ref.watch(registerControllerProvider).isLoading;
    final theme = Theme.of(context);

    return AuthScaffold(
      title: l10n.registerTitle,
      subtitle: l10n.registerSubtitle,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('register-email'),
                  controller: _email,
                  focusNode: _emailFocus,
                  enabled: !loading,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  forceErrorText: _emailError,
                  onChanged: (_) {
                    if (_emailError != null) setState(() => _emailError = null);
                  },
                  decoration: InputDecoration(labelText: l10n.emailLabel),
                  validator: (v) => AuthValidators.email(l10n, v),
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  key: const Key('register-password'),
                  controller: _password,
                  focusNode: _passwordFocus,
                  enabled: !loading,
                  label: l10n.passwordLabel,
                  autofillHints: const [AutofillHints.newPassword],
                  forceErrorText: _passwordError,
                  validator: (v) => AuthValidators.newPassword(l10n, v),
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  key: const Key('register-confirm'),
                  controller: _confirm,
                  focusNode: _confirmFocus,
                  enabled: !loading,
                  label: l10n.passwordConfirmLabel,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  validator: (v) => _confirmError(l10n, v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        CheckboxListTile(
          key: const Key('register-consent'),
          focusNode: _consentFocus,
          value: _consent,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: loading
              ? null
              : (v) => setState(() => _consent = v ?? false),
          title: Text(l10n.registerKvkkConsent),
          subtitle: _submitted && !_consent
              ? Text(
                  l10n.registerKvkkRequired,
                  style: TextStyle(color: theme.colorScheme.error),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        SubmitButton(
          key: const Key('register-submit'),
          label: l10n.registerTitle,
          loading: loading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: loading ? null : () => context.go(AppRoutes.login),
          child: Text(l10n.registerHaveAccount),
        ),
      ],
    );
  }
}
