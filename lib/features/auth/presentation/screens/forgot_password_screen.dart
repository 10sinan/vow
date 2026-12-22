import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/features/auth/presentation/providers/auth_controllers.dart';
import 'package:vow/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';

/// S05. Shows the same confirmation for every e-mail (US-03).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _emailFocus = FocusNode();
  var _sent = false;
  final _emailError = ServerFieldError();

  @override
  void dispose() {
    _email.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    _emailError.clear();
    final valid = validateAndFocus(_form, [
      (_emailFocus, () => AuthValidators.email(l10n, _email.text)),
    ]);
    if (!valid) return;
    final ok = await ref
        .read(forgotPasswordControllerProvider.notifier)
        .submit(_email.text);
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(forgotPasswordControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        if (error case AuthFailure(code: AuthErrorCode.invalidEmail)) {
          _emailError.show(_form, l10n.validationEmailInvalid, _emailFocus);
        } else {
          showSnack(context, failureMessage(l10n, error));
        }
      }
    });
    final loading = ref.watch(forgotPasswordControllerProvider).isLoading;
    final back = TextButton(
      onPressed: loading ? null : () => context.go(AppRoutes.login),
      child: Text(l10n.backToLogin),
    );

    if (_sent) {
      return AuthScaffold(
        title: l10n.forgotPasswordTitle,
        children: [
          Icon(
            Icons.mark_email_read_rounded,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.forgotPasswordSent,
            key: const Key('forgot-sent'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          back,
        ],
      );
    }

    return AuthScaffold(
      title: l10n.forgotPasswordTitle,
      subtitle: l10n.forgotPasswordSubtitle,
      children: [
        Form(
          key: _form,
          child: TextFormField(
            key: const Key('forgot-email'),
            controller: _email,
            focusNode: _emailFocus,
            enabled: !loading,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onChanged: (_) => _emailError.onEdited(_form),
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(labelText: l10n.emailLabel),
            validator: _emailError.wrap((v) => AuthValidators.email(l10n, v)),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SubmitButton(
          key: const Key('forgot-submit'),
          label: l10n.forgotPasswordSubmit,
          loading: loading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpacing.md),
        back,
      ],
    );
  }
}
