import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/moderation_error_code.dart';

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
  CheckInFailure(:final code) => checkInErrorMessage(l10n, code),
  ModerationFailure(:final code) => moderationErrorMessage(l10n, code),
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

/// modules/checkins-review §11.
String checkInErrorMessage(AppLocalizations l10n, CheckInErrorCode code) =>
    switch (code) {
      CheckInErrorCode.windowClosed => l10n.errorWindowClosed,
      CheckInErrorCode.dayChanged => l10n.errorDayChanged,
      CheckInErrorCode.challengeNotActive => l10n.errorChallengeNotActive,
      CheckInErrorCode.alreadySubmitted => l10n.errorAlreadySubmitted,
      CheckInErrorCode.weekComplete => l10n.errorWeekComplete,
      CheckInErrorCode.photoMissing => l10n.errorPhotoMissing,
      CheckInErrorCode.cameraRequired => l10n.errorCameraRequired,
      CheckInErrorCode.noteRequired => l10n.errorNoteRequired,
      CheckInErrorCode.invalidContent => l10n.errorInvalidContent,
      CheckInErrorCode.notFound => l10n.checkInGone,
      CheckInErrorCode.changed => l10n.errorCheckInChanged,
      CheckInErrorCode.closed => l10n.errorCheckInClosed,
      CheckInErrorCode.deadlinePassed => l10n.errorDeadlinePassed,
      CheckInErrorCode.notAllowed => l10n.errorPermission,
      CheckInErrorCode.penaltyNotFound => l10n.errorPenaltyNotFound,
      CheckInErrorCode.penaltyClosed => l10n.errorPenaltyClosed,
    };

/// modules/admin §11.
String moderationErrorMessage(
  AppLocalizations l10n,
  ModerationErrorCode code,
) => switch (code) {
  ModerationErrorCode.notAllowed => l10n.errorPermission,
  ModerationErrorCode.targetNotFound => l10n.errorTargetNotFound,
  ModerationErrorCode.contentChanged => l10n.errorContentChanged,
  ModerationErrorCode.targetIsAdmin => l10n.errorTargetIsAdmin,
  ModerationErrorCode.stateChanged => l10n.errorStateChanged,
  ModerationErrorCode.invalidContent => l10n.errorInvalidDecision,
};
