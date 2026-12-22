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
  String get homeSettingsTooltip => 'Settings';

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
}
