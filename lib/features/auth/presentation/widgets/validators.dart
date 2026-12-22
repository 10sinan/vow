import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/auth/domain/value_objects/display_name.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';

/// Localized form validators backed by the domain value objects.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(AppLocalizations l10n, String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.validationRequired;
    return _email.hasMatch(v) ? null : l10n.validationEmailInvalid;
  }

  /// Sign-in only checks presence; the policy applies to new passwords.
  static String? required(AppLocalizations l10n, String? value) =>
      (value ?? '').isEmpty ? l10n.validationRequired : null;

  static String? newPassword(AppLocalizations l10n, String? value) =>
      switch (Password.validate(value ?? '')) {
        null => null,
        PasswordError.empty => l10n.validationRequired,
        PasswordError.tooShort => l10n.validationPasswordTooShort,
        PasswordError.missingLetter => l10n.validationPasswordLetter,
        PasswordError.missingDigit => l10n.validationPasswordDigit,
      };

  static String? username(AppLocalizations l10n, String? value) =>
      switch (Username.validate(value ?? '')) {
        null => null,
        UsernameError.empty => l10n.validationRequired,
        UsernameError.tooShort => l10n.validationUsernameTooShort,
        UsernameError.tooLong => l10n.validationUsernameTooLong,
        UsernameError.mustStartWithLetter => l10n.validationUsernameStart,
        UsernameError.invalidChars => l10n.validationUsernameChars,
      };

  static String? displayName(AppLocalizations l10n, String? value) =>
      switch (DisplayName.validate(value ?? '')) {
        null => null,
        DisplayNameError.empty => l10n.validationRequired,
        DisplayNameError.tooLong => l10n.validationDisplayNameLength,
      };
}

/// Validates [fields] in order and focuses the first invalid one
/// (docs/05 E3). Returns whether everything is valid.
bool validateAndFocus(
  GlobalKey<FormState> form,
  List<(FocusNode, String? Function())> fields,
) {
  final valid = form.currentState?.validate() ?? false;
  if (!valid) {
    for (final (node, check) in fields) {
      if (check() != null) {
        node.requestFocus();
        break;
      }
    }
  }
  return valid;
}

/// A server-side error shown under one form field (docs/05 E3).
///
/// Used through the field's validator instead of `forceErrorText`, which
/// would keep `FormState.validate()` failing until the widget rebuilds.
class ServerFieldError {
  String? _message;

  /// Wraps a local validator so the server error takes precedence.
  FormFieldValidator<String> wrap(FormFieldValidator<String> local) =>
      (v) => _message ?? local(v);

  void clear() => _message = null;

  /// Sets the error and re-validates [form] so it shows immediately.
  void show(GlobalKey<FormState> form, String message, FocusNode focus) {
    _message = message;
    form.currentState?.validate();
    focus.requestFocus();
  }

  /// For `onChanged`: drops a stale server error once the user edits the
  /// field, and re-validates so it disappears.
  void onEdited(GlobalKey<FormState> form) {
    if (_message == null) return;
    _message = null;
    form.currentState?.validate();
  }
}

/// Shows a floating snackbar (docs/05 E2).
void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
