import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/features/auth/presentation/providers/auth_controllers.dart';
import 'package:vow/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:vow/features/auth/presentation/widgets/password_field.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';

/// S03. On success the route guard moves the user on.
class LoginScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final valid = validateAndFocus(_form, [
      (_emailFocus, () => AuthValidators.email(l10n, _email.text)),
      (_passwordFocus, () => AuthValidators.required(l10n, _password.text)),
    ]);
    if (!valid) return;
    await ref
        .read(loginControllerProvider.notifier)
        .submit(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(loginControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSnack(context, failureMessage(l10n, error));
      }
    });
    final loading = ref.watch(loginControllerProvider).isLoading;

    return AuthScaffold(
      title: l10n.loginTitle,
      subtitle: l10n.loginSubtitle,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('login-email'),
                  controller: _email,
                  focusNode: _emailFocus,
                  enabled: !loading,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.emailLabel),
                  validator: (v) => AuthValidators.email(l10n, v),
                ),
                const SizedBox(height: AppSpacing.md),
                PasswordField(
                  key: const Key('login-password'),
                  controller: _password,
                  focusNode: _passwordFocus,
                  enabled: !loading,
                  label: l10n.passwordLabel,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => AuthValidators.required(l10n, v),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: loading
                ? null
                : () => context.go(AppRoutes.forgotPassword),
            child: Text(l10n.loginForgotPassword),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SubmitButton(
          key: const Key('login-submit'),
          label: l10n.loginTitle,
          loading: loading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: loading ? null : () => context.go(AppRoutes.register),
          child: Text(l10n.loginNoAccount),
        ),
      ],
    );
  }
}
