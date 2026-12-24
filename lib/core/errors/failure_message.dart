import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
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
  ChallengeFailure(:final code) => challengeErrorMessage(l10n, code),
  _ => l10n.genericError,
};

/// modules/challenges §11.
String challengeErrorMessage(AppLocalizations l10n, ChallengeErrorCode code) =>
    switch (code) {
      ChallengeErrorCode.invalidCode => l10n.errorInvalidCode,
      ChallengeErrorCode.challengeFull => l10n.errorChallengeFull,
      ChallengeErrorCode.notOpen => l10n.errorChallengeNotOpen,
      ChallengeErrorCode.alreadyMember => l10n.errorAlreadyMember,
      ChallengeErrorCode.removed => l10n.errorRemoved,
      ChallengeErrorCode.useModeratorInvite => l10n.errorUseModeratorInvite,
      ChallengeErrorCode.inviteNotFound => l10n.errorInviteNotFound,
      ChallengeErrorCode.termsChanged => l10n.errorTermsChanged,
      ChallengeErrorCode.notFriends => l10n.errorNotFriends,
      ChallengeErrorCode.inviteDeclined => l10n.inviteStateDeclined,
      ChallengeErrorCode.inviteLimit => l10n.inviteStateLimit,
      ChallengeErrorCode.invalidDates => l10n.errorInvalidDates,
      ChallengeErrorCode.invalidSettings => l10n.errorInvalidSettings,
      ChallengeErrorCode.categoryInactive => l10n.errorCategoryInactive,
      ChallengeErrorCode.moderatorUnavailable => l10n.errorModeratorUnavailable,
      ChallengeErrorCode.notAllowed => l10n.errorPermission,
    };
