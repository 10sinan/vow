// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vow';

  @override
  String get retry => 'Try again';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get offlineBanner => 'You\'re offline';

  @override
  String get emptyDefaultTitle => 'Nothing here yet';

  @override
  String get onboardingTitle1 => 'Start a duel';

  @override
  String get onboardingBody1 =>
      'Start a time-boxed habit duel with friends and pick a referee.';

  @override
  String get onboardingTitle2 => 'Upload proof';

  @override
  String get onboardingBody2 =>
      'Upload photo proof every day and let your referee approve it.';

  @override
  String get onboardingTitle3 => 'Win';

  @override
  String get onboardingBody3 =>
      'Earn points, keep your streak, collect badges. The loser takes the penalty!';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordConfirmLabel => 'Confirm password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Pick up your duels where you left off.';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginNoAccount => 'No account? Sign up';

  @override
  String get registerTitle => 'Sign up';

  @override
  String get registerSubtitle => 'Create your account in seconds.';

  @override
  String get registerHaveAccount => 'Already have an account? Sign in';

  @override
  String get registerKvkkConsent =>
      'I have read the privacy notice (KVKK) and consent to the processing of my personal data.';

  @override
  String get registerKvkkRequired =>
      'You need to give your consent to continue.';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your e-mail and we\'ll send you a reset link.';

  @override
  String get forgotPasswordSubmit => 'Send link';

  @override
  String get forgotPasswordSent =>
      'If an account exists for this e-mail, a reset link is on its way. Check your inbox.';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get verifyEmailTitle => 'Verify your e-mail';

  @override
  String verifyEmailBody(String email) {
    return 'We sent a verification link to $email. Click it, then tap the button below.';
  }

  @override
  String get verifyEmailConfirm => 'I\'ve verified';

  @override
  String get verifyEmailResend => 'Resend';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'Resend (${seconds}s)';
  }

  @override
  String get verifyEmailResent => 'Verification e-mail sent again.';

  @override
  String get verifyEmailNotYet =>
      'Not verified yet. Make sure you clicked the link.';

  @override
  String get signOut => 'Sign out';

  @override
  String get setupProfileTitle => 'Set up your profile';

  @override
  String get setupProfileSubtitle =>
      'Friends will find you by your username. It can\'t be changed later.';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameHelper =>
      '3–20 characters; lowercase letters, digits and _';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get timezoneLabel => 'Time zone';

  @override
  String get timezoneSearchHint => 'Search time zones';

  @override
  String get timezoneNoResults => 'No matching time zones';

  @override
  String get setupProfileSubmit => 'Save and start';

  @override
  String get blockedTitle => 'Your account is unavailable';

  @override
  String get blockedBodySuspended =>
      'Your account has been temporarily suspended. You can\'t use the app during this time.';

  @override
  String get blockedBodyBanned =>
      'Your account has been closed for violating the community rules.';

  @override
  String get splashLoadFailed =>
      'Couldn\'t load your account. Check your connection and try again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountReauthTitle => 'Confirm your password';

  @override
  String get deleteAccountReauthBody =>
      'Enter your password again to delete your account.';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmBody =>
      'Your profile and username will be permanently deleted. This can\'t be undone.';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get cancel => 'Cancel';

  @override
  String get continueLabel => 'Continue';

  @override
  String get delete => 'Delete';

  @override
  String get validationRequired => 'This field is required.';

  @override
  String get validationEmailInvalid => 'Enter a valid e-mail address.';

  @override
  String get validationPasswordTooShort =>
      'Password must be at least 8 characters.';

  @override
  String get validationPasswordLetter =>
      'Password must contain at least one letter.';

  @override
  String get validationPasswordDigit =>
      'Password must contain at least one digit.';

  @override
  String get validationPasswordMismatch => 'Passwords don\'t match.';

  @override
  String get validationUsernameTooShort =>
      'Username must be at least 3 characters.';

  @override
  String get validationUsernameTooLong =>
      'Username can be at most 20 characters.';

  @override
  String get validationUsernameStart => 'Username must start with a letter.';

  @override
  String get validationUsernameChars =>
      'Use only lowercase letters, digits and _.';

  @override
  String get validationDisplayNameLength =>
      'Display name must be 1–40 characters.';

  @override
  String get errorInvalidCredentials => 'Incorrect e-mail or password.';

  @override
  String get errorEmailInUse => 'An account with this e-mail already exists.';

  @override
  String get errorWeakPassword => 'This password is not strong enough.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a bit and try again.';

  @override
  String get errorRequiresRecentLogin =>
      'For your security, please enter your password again.';

  @override
  String get errorUserDisabled => 'This account has been disabled.';

  @override
  String get errorUsernameTaken => 'This username is taken.';

  @override
  String get errorEmailNotVerified => 'You need to verify your e-mail first.';

  @override
  String get errorNetwork =>
      'Couldn\'t connect. Check your internet and try again.';

  @override
  String get errorPermission => 'You don\'t have permission to do this.';

  @override
  String get errorConflict =>
      'Something changed in the meantime. The list is up to date now; try again if needed.';

  @override
  String get errorPhotoAccess =>
      'Camera or photo access is off. You can allow it in the device settings.';

  @override
  String get navHome => 'Home';

  @override
  String get navFriends => 'Friends';

  @override
  String get navProfile => 'Profile';

  @override
  String get friendsRequestsTab => 'Requests';

  @override
  String friendsRequestsTabCount(int count) {
    return 'Requests ($count)';
  }

  @override
  String pendingRequestsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending requests',
      one: '1 pending request',
    );
    return '$_temp0';
  }

  @override
  String get friendsFind => 'Find Friends';

  @override
  String get friendsEmptyTitle => 'Rivals wanted!';

  @override
  String get friendsEmptyBody => 'Find your friends by username and add them.';

  @override
  String get requestsEmptyTitle => 'No pending requests';

  @override
  String get requestsEmptyBody => 'Requests you send or receive show up here.';

  @override
  String get requestsIncoming => 'Received';

  @override
  String get requestsOutgoing => 'Sent';

  @override
  String get searchHint => 'Search by username';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchPromptTitle => 'Who are you looking for?';

  @override
  String get searchPromptBody =>
      'Type at least the first 3 characters of the username.';

  @override
  String get searchEmptyTitle => 'Nobody\'s username starts with that';

  @override
  String get searchEmptyBody =>
      'Check the spelling or ask your friend for their username.';

  @override
  String get friendAdd => 'Add friend';

  @override
  String get friendWithdraw => 'Withdraw request';

  @override
  String get friendAccept => 'Accept';

  @override
  String get friendDecline => 'Decline';

  @override
  String get friendAlready => 'You\'re friends';

  @override
  String get friendRequestUnavailable => 'Can\'t send a request';

  @override
  String get friendRemove => 'Remove friend';

  @override
  String get friendRemoveTitle => 'Remove this friend?';

  @override
  String friendRemoveBody(String name) {
    return '$name will be removed from your friends. You can add them again later.';
  }

  @override
  String get userBlock => 'Block';

  @override
  String get userBlockTitle => 'Block this person?';

  @override
  String userBlockBody(String name) {
    return '$name won\'t be able to find you or send you requests or invites. If you\'re friends, that ends. They won\'t be told.';
  }

  @override
  String get userUnblock => 'Unblock';

  @override
  String get userReport => 'Report';

  @override
  String get userReportTitle => 'Report user';

  @override
  String get userReportBody =>
      'Briefly describe the problem. The person won\'t be notified.';

  @override
  String get userReportReason => 'Reason';

  @override
  String get userReportSend => 'Send';

  @override
  String get userReportSent => 'Thanks, we received your report.';

  @override
  String get userMenu => 'More actions';

  @override
  String get userUnavailable => 'Unavailable user';

  @override
  String get userLoadFailed => 'Couldn\'t load this user';

  @override
  String get userNotFound => 'User not found';

  @override
  String get userNotFoundBody =>
      'This profile may have been deleted or is no longer available.';

  @override
  String get friendSnackSent => 'Request sent.';

  @override
  String get friendSnackWithdrawn => 'Request withdrawn.';

  @override
  String get friendSnackAccepted => 'You\'re friends now!';

  @override
  String get friendSnackDeclined => 'Request declined.';

  @override
  String get friendSnackRemoved => 'Friend removed.';

  @override
  String get friendSnackBlocked => 'User blocked.';

  @override
  String get friendSnackUnblocked => 'User unblocked.';

  @override
  String avatarOf(String name) {
    return 'Profile photo of $name';
  }

  @override
  String get statJoined => 'Duels joined';

  @override
  String get statWon => 'Duels won';

  @override
  String get statApproved => 'Approved proofs';

  @override
  String get statScore => 'Total score';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileBioEmpty => 'Tell others about yourself';

  @override
  String get bioLabel => 'About';

  @override
  String get validationBioLength => 'Use at most 160 characters.';

  @override
  String get save => 'Save';

  @override
  String get profileSaved => 'Your profile has been updated.';

  @override
  String get photoAdd => 'Add photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoRemoveTitle => 'Remove your photo?';

  @override
  String get photoRemoveBody =>
      'The first letter of your name will be shown instead.';

  @override
  String get photoPreparing => 'Preparing photo…';

  @override
  String photoUploading(int percent) {
    return 'Uploading: $percent%';
  }

  @override
  String get photoSaving => 'Saving…';

  @override
  String get photoInvalid =>
      'This file couldn\'t be opened. Choose another photo.';

  @override
  String get setupPhotoFailed =>
      'Your profile is ready, but the photo couldn\'t be added. You can add it from the Profile tab.';

  @override
  String get settingsNotificationsSection => 'Notifications';

  @override
  String get prefReminders => 'Reminders';

  @override
  String get prefRemindersBody => 'Don\'t forget your daily proof';

  @override
  String get prefReviews => 'Moderator decisions';

  @override
  String get prefReviewsBody => 'Approvals, rejections and review requests';

  @override
  String get prefSocial => 'Social';

  @override
  String get prefSocialBody => 'Friend requests, invites and comments';

  @override
  String get prefPenalties => 'Penalties';

  @override
  String get prefPenaltiesBody => 'New penalties and their outcome';

  @override
  String get settingsAppearanceSection => 'Appearance and language';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageDevice => 'Device language';

  @override
  String get settingsPrivacySection => 'Privacy';

  @override
  String get blockedUsers => 'Blocked users';

  @override
  String get blockedUsersEmptyTitle => 'You haven\'t blocked anyone';

  @override
  String get blockedUsersEmptyBody =>
      'If you block someone, you can undo it here.';
}
