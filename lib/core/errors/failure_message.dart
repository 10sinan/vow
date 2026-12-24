import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/failure.dart';

/// Localized, user-facing text for a [Failure]. Raw Firebase codes and
/// messages are never shown (docs/05 E6, modules/auth BR-10).
String failureMessage(AppLocalizations l10n, Object error) => switch (error) {
  AuthFailure(:final code) => switch (code) {
    AuthErrorCode.invalidCredentials => l10n.errorInvalidCredentials,
    AuthErrorCode.invalidEmail => l10n.validationEmailInvalid,
    AuthErrorCode.emailInUse => l10n.errorEmailInUse,
    AuthErrorCode.weakPassword => l10n.errorWeakPassword,
    AuthErrorCode.tooManyRequests => l10n.errorTooManyRequests,
    AuthErrorCode.requiresRecentLogin => l10n.errorRequiresRecentLogin,
    AuthErrorCode.userDisabled => l10n.errorUserDisabled,
    AuthErrorCode.usernameTaken => l10n.errorUsernameTaken,
    AuthErrorCode.emailNotVerified => l10n.errorEmailNotVerified,
    AuthErrorCode.profileAlreadyCompleted => l10n.genericError,
  },
  NetworkFailure() => l10n.errorNetwork,
  PermissionFailure() => l10n.errorPermission,
  ConflictFailure() => l10n.errorConflict,
  PhotoAccessFailure() => l10n.errorPhotoAccess,
  _ => l10n.genericError,
};
