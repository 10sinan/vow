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

  @override
  String get navChallenges => 'Challenges';

  @override
  String get navCreate => 'New';

  @override
  String get challengeCreate => 'Create Challenge';

  @override
  String get challengeJoinWithCode => 'Join with Code';

  @override
  String pendingInvitesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending invites',
      one: '1 pending invite',
    );
    return '$_temp0';
  }

  @override
  String get challengesTabActive => 'Active';

  @override
  String get challengesTabPending => 'Pending';

  @override
  String get challengesTabFinished => 'Finished';

  @override
  String get challengesActiveEmptyTitle => 'No challenges yet';

  @override
  String get challengesActiveEmptyBody =>
      'Create one, or join with a friend\'s code.';

  @override
  String get challengesPendingEmptyTitle => 'Nothing pending';

  @override
  String get challengesPendingEmptyBody =>
      'Your invites, drafts and challenges that have not started show up here.';

  @override
  String get challengesFinishedEmptyTitle => 'No finished challenges yet';

  @override
  String get challengesFinishedEmptyBody =>
      'Completed and cancelled challenges show up here.';

  @override
  String get challengesEnd => 'That is all';

  @override
  String get sectionInvites => 'Invites';

  @override
  String sectionInvitesCount(int count) {
    return 'Invites ($count)';
  }

  @override
  String get sectionDrafts => 'Drafts';

  @override
  String get sectionUpcoming => 'Upcoming';

  @override
  String get sectionActive => 'Active challenges';

  @override
  String get sectionShared => 'Challenges together';

  @override
  String get homeEmptyTitle => 'Start your first challenge';

  @override
  String get homeEmptyBody => 'Invite friends, pick a moderator and get going.';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusPending => 'Not started';

  @override
  String get statusActive => 'Active';

  @override
  String get statusFrozen => 'Frozen';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get cancelReasonModerator =>
      'Cancelled because no moderator had accepted by the start.';

  @override
  String get cancelReasonPlayers =>
      'Cancelled because there were fewer than two players at the start.';

  @override
  String get cancelReasonOwner =>
      'Cancelled because the owner deleted their account.';

  @override
  String get cancelReasonOther => 'This challenge was cancelled.';

  @override
  String get frozenBody => 'This challenge is frozen for review.';

  @override
  String challengeDates(String first, String last) {
    return '$first – $last';
  }

  @override
  String challengeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String challengePlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count players',
      one: '1 player',
    );
    return '$_temp0';
  }

  @override
  String challengePlayersOf(int count, int max) {
    return '$count / $max players';
  }

  @override
  String get inviteAsPlayer => 'Invited to play';

  @override
  String get inviteAsModerator => 'Invited to moderate';

  @override
  String inviteFrom(String name) {
    return 'Invited by $name';
  }

  @override
  String get deletedUser => 'Deleted user';

  @override
  String get challengeNoAccess => 'You do not have access to this challenge';

  @override
  String get goBack => 'Go back';

  @override
  String get startConditions => 'Needed to start';

  @override
  String startsAt(String date) {
    return 'Starts automatically on $date. It is cancelled if something is missing.';
  }

  @override
  String get startingSoon =>
      'The start time has come. The challenge will begin shortly.';

  @override
  String get conditionModerator => 'The moderator has accepted';

  @override
  String get conditionPlayers => 'There are at least two players';

  @override
  String get conditionMet => 'Done';

  @override
  String get conditionMissing => 'Missing';

  @override
  String get moderatorNeededTitle => 'Choose a new moderator';

  @override
  String get moderatorNeededBody =>
      'The moderator you chose did not accept. The challenge cannot start without one.';

  @override
  String get termsChangedTitle => 'The terms have changed';

  @override
  String get termsChangedBody =>
      'The owner changed the settings after you joined. Have a look below; you are free to leave.';

  @override
  String get answerInvite => 'Answer the invite';

  @override
  String get askedToModerateBody => 'You are asked to moderate this challenge.';

  @override
  String get onlyPlayerBody =>
      'You are the only player so far. Invite your friends.';

  @override
  String get inviteCodeTitle => 'Invite code';

  @override
  String get inviteCodeShare => 'Share the code';

  @override
  String get inviteCodeCopy => 'Copy the code';

  @override
  String get inviteCodeCopied => 'Code copied.';

  @override
  String inviteCodeMessage(String title, String code) {
    return 'Join the challenge \"$title\" on Vow! Enter this code under Challenges > Join with Code: $code';
  }

  @override
  String get termsSchedule => 'Schedule';

  @override
  String get termsWindow => 'Check-in window';

  @override
  String get termsRules => 'Rules';

  @override
  String get termsPenalty => 'Penalty';

  @override
  String get termsProof => 'Proof';

  @override
  String yourTime(String time) {
    return '$time your time';
  }

  @override
  String nextDay(String time) {
    return '$time (next day)';
  }

  @override
  String timeRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String get frequencyDaily => 'Every day';

  @override
  String frequencyWeekly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days a week',
      one: '1 day a week',
    );
    return '$_temp0';
  }

  @override
  String get frequencyWeeklyOption => 'Some days a week';

  @override
  String get proofPhotos => '1–3 photos';

  @override
  String get proofCameraOnly => 'Camera only';

  @override
  String get proofCameraOnlyBody => 'Photos cannot be picked from the gallery.';

  @override
  String get proofNoteRequired => 'Note required';

  @override
  String get proofNoteRequiredBody => 'Each proof comes with a short note.';

  @override
  String penaltyPoints(int points) {
    return '$points points off for every missed check-in';
  }

  @override
  String get penaltyTypePoints => 'Points';

  @override
  String get penaltyTypeSocial => 'Social penalty';

  @override
  String get penaltyTypeBoth => 'Both';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleModerator => 'Moderator';

  @override
  String get rolePlayers => 'Players';

  @override
  String get roleModeratorPlays => 'The moderator plays too';

  @override
  String get moderatorWaiting => 'Waiting for an answer';

  @override
  String get participantLeft => 'Left';

  @override
  String youLabel(String name) {
    return '$name (you)';
  }

  @override
  String get challengeEdit => 'Edit';

  @override
  String get draftContinue => 'Edit and publish';

  @override
  String get draftBody => 'Only you can see this draft.';

  @override
  String get challengeCancel => 'Cancel the challenge';

  @override
  String get challengeCancelTitle => 'Cancel this challenge?';

  @override
  String get challengeCancelBody =>
      'It is cancelled for everybody. This cannot be undone.';

  @override
  String get challengeCancelled => 'Challenge cancelled.';

  @override
  String get draftDelete => 'Delete the draft';

  @override
  String get draftDeleteTitle => 'Delete this draft?';

  @override
  String get draftDeleteBody => 'This cannot be undone.';

  @override
  String get draftDeleted => 'Draft deleted.';

  @override
  String get challengeLeave => 'Leave the challenge';

  @override
  String get challengeLeaveTitle => 'Leave this challenge?';

  @override
  String get challengeLeavePendingBody =>
      'You can join again with the code before it starts.';

  @override
  String get challengeLeaveActiveBody =>
      'You are shown as \"left\" and cannot come back.';

  @override
  String get challengeLeft => 'You left the challenge.';

  @override
  String get playerRemove => 'Remove the player';

  @override
  String get playerRemoveTitle => 'Remove this player?';

  @override
  String playerRemoveBody(String name) {
    return '$name cannot come back with the code. You can invite them again.';
  }

  @override
  String get playerRemoved => 'Player removed.';

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String get inviteSend => 'Invite';

  @override
  String get inviteWithdraw => 'Withdraw';

  @override
  String get inviteSent => 'Invite sent.';

  @override
  String get inviteWithdrawn => 'Invite withdrawn.';

  @override
  String get inviteStateJoined => 'Joined';

  @override
  String get inviteStatePending => 'Invited';

  @override
  String get inviteStateModerator => 'Asked to moderate';

  @override
  String get inviteStateDeclined => 'Declined the invite';

  @override
  String get inviteStateLimit => 'No more invites possible';

  @override
  String get inviteEmptyTitle => 'No friends left to invite';

  @override
  String get inviteEmptyBody => 'Share the code to bring in others.';

  @override
  String get joinTitle => 'Join with a code';

  @override
  String get joinBody => 'Enter the 6-character code from your friend.';

  @override
  String get joinCodeLabel => 'Invite code';

  @override
  String get joinCodeInvalid => 'A code has 6 letters or digits.';

  @override
  String get joinShow => 'Show the challenge';

  @override
  String get previewTitle => 'Challenge preview';

  @override
  String get previewJoin => 'Join';

  @override
  String get previewAccept => 'Accept';

  @override
  String get previewAcceptModerator => 'Accept as moderator';

  @override
  String get previewDecline => 'Decline';

  @override
  String get previewDeclineTitle => 'Decline this invite?';

  @override
  String get previewDeclineBody =>
      'You cannot be invited for the same role again.';

  @override
  String get previewJoined => 'You are in!';

  @override
  String get previewDeclined => 'Invite declined.';

  @override
  String get previewModeratorPlays =>
      'The moderator plays too. They cannot review their own proofs, which are approved automatically after 48 hours.';

  @override
  String get wizardNew => 'New challenge';

  @override
  String get wizardEdit => 'Edit the challenge';

  @override
  String wizardStepOf(int step, int count, String title) {
    return 'Step $step of $count: $title';
  }

  @override
  String get wizardStepBasics => 'Basics';

  @override
  String get wizardStepSchedule => 'Schedule';

  @override
  String get wizardStepRules => 'Rules and penalty';

  @override
  String get wizardStepPeople => 'Moderator and invites';

  @override
  String get wizardStepModerator => 'Moderator';

  @override
  String get wizardBack => 'Back';

  @override
  String get wizardNext => 'Next';

  @override
  String get wizardClose => 'Close';

  @override
  String get wizardPublish => 'Publish';

  @override
  String get wizardSaveDraft => 'Save as draft';

  @override
  String get wizardDraftSaved => 'Draft saved.';

  @override
  String get wizardPublished => 'Challenge published!';

  @override
  String get wizardAlreadyPublished =>
      'The challenge had already been published and your last changes were not saved. You can edit it from the summary.';

  @override
  String get wizardUpdated => 'Changes saved.';

  @override
  String get wizardLeaveTitle => 'Discard your changes?';

  @override
  String get wizardLeaveBody => 'What you entered will not be saved.';

  @override
  String get wizardLeave => 'Leave';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldDescription => 'Description (optional)';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldMaxParticipants => 'Maximum players';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get fieldFrequency => 'Frequency';

  @override
  String get fieldTimesPerWeek => 'How many days a week?';

  @override
  String get fieldWeeksHint =>
      'Weeks count from the first day, and the challenge lasts whole weeks.';

  @override
  String get fieldFirstDay => 'First day';

  @override
  String get fieldLastDay => 'Last day';

  @override
  String get fieldWindowStart => 'Check-in from';

  @override
  String get fieldWindowEnd => 'Check-in until';

  @override
  String get fieldRules => 'Rules';

  @override
  String get fieldRulesHint => 'What counts, and what should the photo show?';

  @override
  String get fieldPenalty => 'Kind of penalty';

  @override
  String get fieldPoints => 'Points off per missed check-in';

  @override
  String get fieldSocialText => 'Social penalty';

  @override
  String get fieldSocialTextHint => 'E.g. buys everybody coffee';

  @override
  String get fieldModerator => 'Moderator';

  @override
  String get fieldModeratorHint =>
      'The moderator reviews the proofs. The challenge cannot start until they accept.';

  @override
  String get moderatorMe => 'I will moderate';

  @override
  String get moderatorPlays => 'The moderator plays too';

  @override
  String get moderatorPlaysWarning =>
      'The moderator cannot review their own proofs. They are approved automatically after 48 hours.';

  @override
  String get moderatorMeNotPlaying =>
      'With this choice you only moderate and do not play.';

  @override
  String get fieldInvitees => 'Invite friends';

  @override
  String get fieldInviteesDraft =>
      'Invitees are not kept in drafts. Choose them when you publish.';

  @override
  String inviteesLimit(int count) {
    return 'You can invite up to $count people at once.';
  }

  @override
  String get noFriendsTitle => 'No friends yet';

  @override
  String get noFriendsBody =>
      'You can moderate yourself and share the code later.';

  @override
  String settingTooShort(int count) {
    return 'Enter at least $count characters.';
  }

  @override
  String settingTooLong(int count) {
    return 'You can enter up to $count characters.';
  }

  @override
  String settingRange(int min, int max) {
    return 'Must be between $min and $max.';
  }

  @override
  String get settingUnknownZone =>
      'This time zone is not supported. Choose another one.';

  @override
  String get settingTooEarly =>
      'A challenge can start tomorrow at the earliest.';

  @override
  String settingTooLate(int count) {
    return 'A challenge can start in $count days at the latest.';
  }

  @override
  String settingDays(int min, int max) {
    return 'It must last $min–$max days.';
  }

  @override
  String get settingFullWeeks => 'A weekly challenge must last whole weeks.';

  @override
  String get settingWindowOrder => 'The end must be after the start.';

  @override
  String get settingChooseCategory => 'Choose a category.';

  @override
  String get settingChooseModerator => 'Choose a moderator.';

  @override
  String get errorInvalidCode => 'This code is not valid.';

  @override
  String get errorChallengeFull => 'The challenge is full.';

  @override
  String get errorChallengeNotOpen =>
      'This challenge is no longer open to joining or changes.';

  @override
  String get errorAlreadyMember => 'You are already in this challenge.';

  @override
  String get errorRemoved => 'You cannot join this challenge again.';

  @override
  String get errorUseModeratorInvite => 'Answer the invite to moderate first.';

  @override
  String get errorInviteNotFound => 'This invite is no longer valid.';

  @override
  String get errorTermsChanged =>
      'The terms have changed. Please have another look.';

  @override
  String get errorNotFriends => 'This person can no longer be invited.';

  @override
  String get errorInvalidDates => 'These dates no longer work. Choose again.';

  @override
  String get errorInvalidSettings =>
      'This setting was not accepted. Please check it.';

  @override
  String get errorCategoryInactive =>
      'This category is no longer available. Choose another one.';

  @override
  String get errorModeratorUnavailable =>
      'This person cannot moderate. Choose somebody else.';

  @override
  String get checkInStatusInReview => 'Waiting for the moderator';

  @override
  String get checkInStatusMoreProof => 'More proof requested';

  @override
  String get checkInStatusApproved => 'Approved';

  @override
  String get checkInStatusAutoApproved => 'Approved automatically';

  @override
  String get checkInStatusRejected => 'Rejected';

  @override
  String get checkInStatusAppealed => 'Appeal under review';

  @override
  String get checkInStatusNone => 'No check-in';

  @override
  String get checkInSettling => 'Being settled';

  @override
  String timeLeft(String time) {
    return '$time left';
  }

  @override
  String durationDays(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get sectionToday => 'Today';

  @override
  String get sectionNeedsAnswer => 'Waiting for your answer';

  @override
  String get sectionReviews => 'Waiting for your review';

  @override
  String reviewsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins waiting',
      one: '$count check-in waiting',
    );
    return '$_temp0';
  }

  @override
  String todayOpensAt(String time) {
    return 'Opens at $time';
  }

  @override
  String get todayWeekComplete => 'This week\'s target is reached';

  @override
  String get todayClosed => 'Today\'s time is up';

  @override
  String get todayAppealed => 'Your appeal is under review';

  @override
  String weekProgress(int done, int target) {
    return 'This week $done / $target';
  }

  @override
  String appealTimeLeft(String time) {
    return '$time left to appeal';
  }

  @override
  String get calendarTitle => 'Your days';

  @override
  String get calendarShowAll => 'All days';

  @override
  String get calendarShowLess => 'Show fewer';

  @override
  String get dayUpcoming => 'Upcoming';

  @override
  String get dayToday => 'Today';

  @override
  String get dayInReview => 'In review';

  @override
  String get dayApproved => 'Approved';

  @override
  String dayLabel(String day, String state) {
    return '$day: $state';
  }

  @override
  String get challengeTabSummary => 'Summary';

  @override
  String get challengeTabFeed => 'Feed';

  @override
  String get feedEmptyTitle => 'No check-ins yet';

  @override
  String get feedEmptyBody => 'Check-ins appear here once they are sent.';

  @override
  String get checkInAdd => 'Check in';

  @override
  String get checkInEdit => 'Edit check-in';

  @override
  String get checkInAddProof => 'Add more proof';

  @override
  String get checkInPhotos => 'Photos';

  @override
  String get checkInPhotosHint => 'Add 1–3 photos.';

  @override
  String get checkInFirstPhoto => 'Add your first photo';

  @override
  String get checkInOldPhotosStay =>
      'Your earlier photos stay; these are added.';

  @override
  String get checkInNote => 'Note';

  @override
  String get checkInNoteOptional => 'Note (optional)';

  @override
  String get checkInSend => 'Send';

  @override
  String get checkInSending => 'Sending…';

  @override
  String get checkInSent => 'Your check-in was sent.';

  @override
  String get checkInEdited => 'Your check-in was updated.';

  @override
  String get checkInProofSent => 'Your extra proof was sent.';

  @override
  String get checkInLeaveTitle => 'Leave without sending?';

  @override
  String get checkInLeaveBody => 'The photos and the note are not kept.';

  @override
  String checkInWindowIs(String window) {
    return 'Check-in time is $window';
  }

  @override
  String get checkInTitle => 'Check-in';

  @override
  String checkInOf(String name, String day) {
    return '$name · $day';
  }

  @override
  String get checkInGone => 'This check-in is gone';

  @override
  String get checkInHistory => 'Decisions';

  @override
  String get checkInFinal => 'This result is final.';

  @override
  String get photoFromGallery => 'From the gallery';

  @override
  String photoLabel(String name, String day, int index, int count) {
    return '$name, check-in of $day, photo $index of $count';
  }

  @override
  String get photoFailed => 'The photo could not be opened.';

  @override
  String get photoEnlarge => 'Enlarge';

  @override
  String get checkInDelete => 'Delete check-in';

  @override
  String get checkInDeleteTitle => 'Delete this check-in?';

  @override
  String get checkInDeleteBody =>
      'You can send a new one until the check-in time ends.';

  @override
  String get checkInDeleted => 'The check-in was deleted.';

  @override
  String get checkInAppeal => 'Appeal';

  @override
  String get checkInAppealTitle => 'Appeal the decision';

  @override
  String get checkInAppealBody =>
      'You can appeal only once. Say why it should count.';

  @override
  String get checkInAppealed => 'Your appeal was sent.';

  @override
  String get checkInAppealReason => 'Reason for the appeal';

  @override
  String get checkInReport => 'Report check-in';

  @override
  String get checkInReportBody =>
      'Briefly describe the problem. The player is not told.';

  @override
  String get checkInReview => 'Review';

  @override
  String get decisionApprove => 'The moderator approved';

  @override
  String get decisionReject => 'The moderator rejected';

  @override
  String get decisionMoreProof => 'The moderator asked for more proof';

  @override
  String get decisionAppeal => 'The player appealed';

  @override
  String get decisionAppealApprove => 'The appeal was accepted';

  @override
  String get decisionAppealReject => 'The appeal was rejected';

  @override
  String get decisionAutoApprove =>
      'Approved automatically when the time was up';

  @override
  String get decisionAutoReject =>
      'Rejected because no more proof came in time';

  @override
  String get queueTitle => 'Reviews';

  @override
  String get queueEmpty => 'Nothing to review 🎉';

  @override
  String get queueBack => 'Back to the challenge';

  @override
  String get queueNotModerator => 'You do not moderate this challenge';

  @override
  String get reviewApprove => 'Approve';

  @override
  String get reviewReject => 'Reject';

  @override
  String get reviewMoreProof => 'Ask for more proof';

  @override
  String get reviewAppealApprove => 'Accept appeal';

  @override
  String get reviewAppealReject => 'Reject appeal';

  @override
  String get reviewRejectTitle => 'Reject this check-in?';

  @override
  String get reviewRejectBody =>
      'The player sees your reason. This cannot be undone.';

  @override
  String get reviewMoreProofTitle => 'Ask for more proof?';

  @override
  String get reviewMoreProofBody =>
      'The player gets 12 hours. You can ask once per check-in.';

  @override
  String get reviewAppealRejectTitle => 'Reject this appeal?';

  @override
  String get reviewAppealRejectBody =>
      'The result becomes final and the player sees your reason.';

  @override
  String get reviewReason => 'Reason';

  @override
  String get reviewReasonOptional => 'Explanation (optional)';

  @override
  String get reviewDone => 'Your decision was saved.';

  @override
  String get moderatorGoneTitle => 'This challenge has no moderator';

  @override
  String get moderatorGoneBody =>
      'The moderator is no longer in this challenge. Until there is a new one, check-ins are approved automatically after 48 hours.';

  @override
  String get moderatorAskedBody =>
      'Waiting for an answer to the invite. Until then check-ins are approved automatically after 48 hours.';

  @override
  String get moderatorAskAnother => 'Ask somebody else';

  @override
  String get moderatorPickBody =>
      'The new moderator cannot play in this challenge.';

  @override
  String get moderatorNobodyTitle => 'No friend can be asked';

  @override
  String get moderatorNobodyBody =>
      'Nobody who has been in the challenge can moderate it.';

  @override
  String get categoriesEmpty => 'No categories yet';

  @override
  String get errorWindowClosed => 'It is not check-in time now.';

  @override
  String get errorDayChanged => 'A new day has begun. Check and send again.';

  @override
  String get errorChallengeNotActive =>
      'This challenge takes no check-ins now.';

  @override
  String get errorAlreadySubmitted => 'You have already checked in today.';

  @override
  String get errorWeekComplete => 'You have reached this week\'s target.';

  @override
  String get errorPhotoMissing => 'The photo was not uploaded, try again.';

  @override
  String get errorCameraRequired =>
      'Only photos taken with the camera count here.';

  @override
  String get errorNoteRequired => 'This challenge requires a note.';

  @override
  String get errorInvalidContent => 'Check the photos and the note.';

  @override
  String get errorCheckInChanged => 'The check-in has changed, look again.';

  @override
  String get errorCheckInClosed =>
      'This check-in is settled or cannot be changed any more.';

  @override
  String get errorDeadlinePassed => 'The time is up.';

  @override
  String photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String reasonTooShort(int min) {
    return 'Write at least $min characters.';
  }

  @override
  String textTooLong(int max) {
    return 'You can write up to $max characters.';
  }

  @override
  String get checkInPhotoRequired => 'Add at least one photo.';

  @override
  String photoIndex(int index, int count) {
    return '$index / $count';
  }

  @override
  String get reviewNext => 'Next check-in';

  @override
  String get checkInStatusMissed => 'Missed';

  @override
  String get errorPenaltyNotFound => 'This penalty no longer exists';

  @override
  String get errorPenaltyClosed =>
      'This penalty is settled or can no longer be changed';

  @override
  String get challengeTabLeaderboard => 'Leaderboard';

  @override
  String get resultsSettling => 'Results are being settled';

  @override
  String winnerTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Winners',
      one: 'Winner',
    );
    return '$_temp0';
  }

  @override
  String get noWinner => 'No winner';

  @override
  String get leaderboardEmpty => 'No proof has been settled yet';

  @override
  String get leaderboardPlayer => 'Player';

  @override
  String rankLabel(int rank) {
    return 'Rank $rank';
  }

  @override
  String scorePoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    return '$count-day streak';
  }

  @override
  String streakWeeks(int count) {
    return '$count-week streak';
  }

  @override
  String penaltyTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count penalties',
      one: '1 penalty',
      zero: 'no penalties',
    );
    return '$_temp0';
  }

  @override
  String checkInPoints(String points) {
    return 'Points: $points';
  }

  @override
  String get penaltiesTitle => 'Penalties';

  @override
  String get penaltiesEmpty => 'Clean record! No penalties in this duel.';

  @override
  String get penaltyReasonMissed => 'Missed day';

  @override
  String get penaltyReasonRejected => 'Rejected proof';

  @override
  String get penaltyStatusApplied => 'Points deducted';

  @override
  String get penaltyStatusPending => 'Waiting for proof';

  @override
  String get penaltyStatusProofSubmitted => 'With the moderator';

  @override
  String get penaltyStatusCompleted => 'Completed';

  @override
  String get penaltyStatusWaived => 'Waived';

  @override
  String penaltyTask(String task) {
    return 'Task: $task';
  }

  @override
  String penaltyWaiveReason(String reason) {
    return 'Why it was waived: $reason';
  }

  @override
  String get penaltySendProof => 'Send proof';

  @override
  String get penaltyComplete => 'Completed';

  @override
  String get penaltyWaive => 'Waive';

  @override
  String get penaltyCompleteTitle => 'Is the penalty done?';

  @override
  String get penaltyCompleteBody =>
      'The task counts as done and the penalty is closed. This cannot be undone.';

  @override
  String get penaltyWaiveTitle => 'Waive the penalty?';

  @override
  String get penaltyWaivePointsBody =>
      'The penalty points are given back; the 5 points lost for the miss or rejection stay.';

  @override
  String get penaltyWaiveTaskBody =>
      'The task is closed. Score and ranking do not change.';

  @override
  String get penaltyCompleted => 'Penalty marked as completed';

  @override
  String get penaltyWaived => 'Penalty waived';

  @override
  String get penaltyProofTitle => 'Penalty proof';

  @override
  String get penaltyProofSent => 'Your penalty proof was sent';

  @override
  String get penaltyProofLeaveBody => 'The photos you added are not kept.';

  @override
  String get penaltyNotYours => 'This penalty is not yours';

  @override
  String get penaltyFrozen => 'The duel is frozen; proof cannot be sent now';

  @override
  String penaltyPhotoLabel(String name, String day, int index, int count) {
    return '$name, penalty proof for $day, photo $index / $count';
  }

  @override
  String get globalStreak => 'Overall streak (days)';

  @override
  String get commentsTitle => 'Comments';

  @override
  String get commentHint => 'Write a comment';

  @override
  String get commentSend => 'Send';

  @override
  String get commentsEmpty => 'Be the first to comment';

  @override
  String get commentsNone => 'No comments';

  @override
  String get commentsClosed => 'Comments are closed in this challenge';

  @override
  String get commentsOlder => 'Older comments';

  @override
  String commentMenu(String name) {
    return 'Comment actions: $name';
  }

  @override
  String get commentDelete => 'Delete comment';

  @override
  String get commentDeleteBody =>
      'The comment disappears for everyone. This cannot be undone.';

  @override
  String get commentHide => 'Hide comment';

  @override
  String get commentHideBody =>
      'The comment disappears for all members. This cannot be undone.';

  @override
  String get commentHideAction => 'Hide';

  @override
  String get commentReport => 'Report comment';

  @override
  String get commentReportBody =>
      'Briefly describe the problem. The author is not told.';

  @override
  String commentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String reactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reactions',
      one: '1 reaction',
    );
    return '$_temp0';
  }

  @override
  String reactionLabel(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$name, $_temp0';
  }

  @override
  String get reactionFire => 'Fire';

  @override
  String get reactionClap => 'Applause';

  @override
  String get reactionStrong => 'Strong';

  @override
  String get reactionLaugh => 'Laughter';

  @override
  String get reactionWow => 'Surprised';

  @override
  String get badgesTitle => 'Badges';

  @override
  String get badgeNotEarned => 'Not earned yet';

  @override
  String get badgeTierBronze => 'Bronze';

  @override
  String get badgeTierSilver => 'Silver';

  @override
  String get badgeTierGold => 'Gold';

  @override
  String badgeTimes(int count) {
    return '×$count';
  }

  @override
  String badgeEarnedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Earned $count times',
      one: 'Earned once',
    );
    return '$_temp0';
  }

  @override
  String badgeLastEarned(String date) {
    return 'Last earned: $date';
  }

  @override
  String get close => 'Close';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsUnread(String count) {
    return 'Notifications, $count unread';
  }

  @override
  String get notificationsReadAll => 'Mark all as read';

  @override
  String get notificationsEmptyTitle => 'All quiet';

  @override
  String get notificationsEmptyBody =>
      'News about your friends and challenges shows up here.';

  @override
  String get notificationsOlder => 'Older notifications';

  @override
  String get notificationUnread => 'Unread';

  @override
  String notificationFriendRequest(String name) {
    return '$name sent you a friend request';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$name accepted your friend request';
  }

  @override
  String notificationChallengeInvite(String name, String title) {
    return '$name invited you to $title';
  }

  @override
  String notificationModeratorInvite(String name, String title) {
    return '$name wants you to moderate $title';
  }

  @override
  String notificationStarted(String title) {
    return '$title has started';
  }

  @override
  String notificationEnded(String title) {
    return '$title is over, see the results';
  }

  @override
  String notificationCancelled(String title) {
    return '$title was cancelled';
  }

  @override
  String notificationCancelledModerator(String title) {
    return '$title was cancelled: no moderator had accepted by the start';
  }

  @override
  String notificationCancelledPlayers(String title) {
    return '$title was cancelled: there were fewer than two players at the start';
  }

  @override
  String notificationCancelledOwner(String title) {
    return '$title was cancelled: its owner deleted their account';
  }

  @override
  String notificationTermsChanged(String title) {
    return 'The terms of $title have changed';
  }

  @override
  String notificationReviewPending(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins are waiting for your review',
      one: '1 check-in is waiting for your review',
    );
    return '$title: $_temp0';
  }

  @override
  String notificationApproved(String day) {
    return 'Your check-in of $day was approved';
  }

  @override
  String notificationAutoApproved(String day) {
    return 'Your check-in of $day was approved automatically when the time for the review was up';
  }

  @override
  String notificationAppealApproved(String day) {
    return 'Your appeal was accepted, your check-in of $day is approved';
  }

  @override
  String notificationRejected(String day) {
    return 'Your check-in of $day was rejected. You can appeal';
  }

  @override
  String notificationAutoRejected(String day) {
    return 'Your check-in of $day was rejected because the time for more photos was up. You can appeal';
  }

  @override
  String notificationAppealRejected(String day) {
    return 'Your appeal was rejected, the decision on your check-in of $day is final';
  }

  @override
  String notificationMoreProof(String day) {
    return 'More photos are needed for your check-in of $day';
  }

  @override
  String notificationPenalty(String title, String day, String what) {
    return '$title: you got a penalty for $day ($what)';
  }

  @override
  String notificationPenaltyPoints(int points) {
    return '−$points points';
  }

  @override
  String get notificationPenaltyTask => 'a task';

  @override
  String notificationPenaltyBoth(int points) {
    return '−$points points and a task';
  }

  @override
  String notificationPenaltyWaived(String title, String day) {
    return '$title: your penalty for $day was waived';
  }

  @override
  String notificationComment(String name) {
    return '$name commented on your check-in';
  }

  @override
  String notificationBadge(String badge) {
    return 'You earned the $badge badge';
  }

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get cancelReasonModeration =>
      'This challenge was cancelled by the Vow team.';

  @override
  String get decisionRemove => 'Removed by the Vow team';

  @override
  String notificationCancelledModeration(String title) {
    return '$title was cancelled by the Vow team';
  }

  @override
  String notificationRemoved(String day) {
    return 'Your proof for $day was removed because it breaks the rules';
  }

  @override
  String notificationWarning(String reason) {
    return 'Warning from the Vow team: $reason';
  }

  @override
  String get notificationReportReviewed =>
      'We looked into your report. Thank you';

  @override
  String get errorTargetNotFound => 'This content is gone';

  @override
  String get errorContentChanged => 'The content changed, look at it again';

  @override
  String get errorTargetIsAdmin => 'Take away the admin role first';

  @override
  String get errorStateChanged => 'The state has changed';

  @override
  String get errorInvalidDecision => 'Check your choice and the reason';

  @override
  String blockedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String blockedUntil(String time) {
    return 'You can use it again after $time.';
  }

  @override
  String get adminTitle => 'Administration';

  @override
  String get adminOnly => 'Only admins can open this page';

  @override
  String get adminReports => 'Reports';

  @override
  String get adminUsers => 'Users';

  @override
  String get adminCategories => 'Categories';

  @override
  String get adminBadges => 'Badges';

  @override
  String get adminCountReports => 'Open reports';

  @override
  String get adminCountSuspended => 'Suspended accounts';

  @override
  String get adminCountBanned => 'Banned accounts';

  @override
  String get adminCountChallenges => 'Active challenges';

  @override
  String get adminReportsEmpty => 'No reports waiting';

  @override
  String get adminReportsMore => 'More reports';

  @override
  String get adminTargetUser => 'Reported user';

  @override
  String get adminTargetCheckIn => 'Reported proof';

  @override
  String get adminTargetComment => 'Reported comment';

  @override
  String get adminReportReason => 'Why it was reported';

  @override
  String adminReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open reports about this',
      one: 'The only open report',
    );
    return '$_temp0';
  }

  @override
  String get adminReportClosed => 'This report is closed';

  @override
  String get adminReportGone => 'Report not found';

  @override
  String get adminContent => 'What was reported';

  @override
  String get adminContentGone => 'This content is gone';

  @override
  String get adminContentEmpty => 'No photos and no note';

  @override
  String get adminPhotoChanged => 'The photo changed after the report';

  @override
  String get adminReveal => 'Tap to see it';

  @override
  String get adminCommentHidden => 'This comment is hidden';

  @override
  String get adminCommentDeleted => 'Its author deleted this comment';

  @override
  String get adminSubject => 'Whose it is';

  @override
  String get adminSubjectGone => 'This account is gone';

  @override
  String get adminDecision => 'Decision';

  @override
  String get adminOwnSubject =>
      'You cannot decide about yourself. Another admin has to.';

  @override
  String get adminSubjectIsAdmin =>
      'This is an admin. Take away the role before acting on the account.';

  @override
  String get adminContentAction => 'Content';

  @override
  String get adminAccountAction => 'Account';

  @override
  String get adminKeepContent => 'Leave the content';

  @override
  String get adminRemoveCheckIn => 'Remove the photos and the note';

  @override
  String get adminRemoveComment => 'Hide the comment';

  @override
  String get adminRestoreComment => 'Bring the comment back';

  @override
  String get adminCleanProfile => 'Clean the profile';

  @override
  String get adminLeaveAccount => 'Leave the account';

  @override
  String get adminWarn => 'Warn';

  @override
  String get adminSuspend => 'Suspend';

  @override
  String get adminBan => 'Ban';

  @override
  String get adminReinstate => 'Lift the block';

  @override
  String adminDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get adminReason => 'Reason';

  @override
  String get adminReasonShown => 'The person will read this';

  @override
  String get adminReasonHidden => 'Only admins will read this';

  @override
  String get adminDismiss => 'Close as unfounded';

  @override
  String get adminApply => 'Carry out';

  @override
  String get adminApplyTitle => 'Carry this out?';

  @override
  String get adminConfirmRemoveCheckIn =>
      'The photos are deleted for good. If the challenge is running, the proof counts as rejected.';

  @override
  String get adminConfirmRemoveComment =>
      'The comment is hidden. You can bring it back on the page of the user.';

  @override
  String get adminConfirmCleanProfile =>
      'Photo and bio are deleted for good, the display name becomes the username.';

  @override
  String adminConfirmSuspend(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'The account is closed for $_temp0. They stay in their challenges, and days without a proof count as missed.';
  }

  @override
  String get adminConfirmBan =>
      'The account is closed for good and leaves its challenges. Lifting the ban does not bring them back.';

  @override
  String get adminConfirmReinstate => 'The account opens again at once.';

  @override
  String get adminDone => 'Done';

  @override
  String get adminDismissed => 'Report closed';

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminStatusSuspended => 'Suspended';

  @override
  String adminStatusSuspendedUntil(String time) {
    return 'Suspended until $time';
  }

  @override
  String get adminStatusBanned => 'Banned';

  @override
  String get adminRole => 'Admin';

  @override
  String get adminGrant => 'Make admin';

  @override
  String adminGrantBody(String name) {
    return '$name will be able to look at reports, close accounts and make others admins.';
  }

  @override
  String get adminRevoke => 'Take away the admin role';

  @override
  String adminRevokeBody(String name) {
    return '$name will not be able to open the admin screens any more.';
  }

  @override
  String get adminRoleChanged => 'Role changed';

  @override
  String get adminHiddenComments => 'Hidden comments';

  @override
  String get adminNoHiddenComments => 'No hidden comments';

  @override
  String get adminCannotRestore => 'Cannot come back: its proof was deleted';

  @override
  String get adminHistory => 'History';

  @override
  String get adminNoHistory => 'Nothing on record';

  @override
  String get adminHistoryMore => 'Older entries';

  @override
  String get adminDidWarn => 'Warned';

  @override
  String adminDidSuspend(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Suspended for $_temp0';
  }

  @override
  String get adminDidBan => 'Banned';

  @override
  String get adminDidReinstate => 'Block lifted';

  @override
  String get adminDidGrant => 'Made an admin';

  @override
  String get adminDidRevoke => 'Admin role taken away';

  @override
  String get adminDidRemoveCheckIn => 'Proof removed';

  @override
  String get adminDidRemoveComment => 'Comment hidden';

  @override
  String get adminDidRestoreComment => 'Comment brought back';

  @override
  String get adminDidCleanProfile => 'Profile cleaned';

  @override
  String get adminDidDismiss => 'A report was unfounded';

  @override
  String get adminCatalogEmpty => 'Nothing here yet';

  @override
  String get adminAddCategory => 'Add category';

  @override
  String get adminAddBadge => 'Add badge';

  @override
  String get adminEditCategory => 'Edit category';

  @override
  String get adminEditBadge => 'Edit badge';

  @override
  String get adminOff => 'Off';

  @override
  String get adminRecordGone => 'There is no such record';

  @override
  String get adminSlug => 'Short name (slug)';

  @override
  String get adminSlugHint =>
      'Lowercase letters, digits and hyphens. It cannot be changed later.';

  @override
  String get adminSlugInvalid =>
      'Use 2–40 lowercase letters, digits or hyphens. It cannot be \"new\".';

  @override
  String get adminSlugTaken => 'This short name is taken.';

  @override
  String get adminNameTr => 'Name (Turkish)';

  @override
  String get adminNameEn => 'Name (English)';

  @override
  String get adminDescriptionTr => 'Description (Turkish)';

  @override
  String get adminDescriptionEn => 'Description (English)';

  @override
  String get adminIcon => 'Icon';

  @override
  String get adminColor => 'Color';

  @override
  String get adminChooseOne => 'Choose one.';

  @override
  String get adminOrder => 'Order';

  @override
  String get adminOrderHint => 'Lower numbers come first.';

  @override
  String get adminOrderInvalid => 'Enter a number, 0 or higher.';

  @override
  String get adminActive => 'On';

  @override
  String get adminCategoryOffHint =>
      'A category that is off cannot be chosen for new challenges. Published ones are not affected.';

  @override
  String get adminBadgeOffHint =>
      'A badge that is off is not awarded. Those who earned it keep it.';

  @override
  String get adminTier => 'Tier';

  @override
  String get adminCriteria => 'Condition';

  @override
  String get adminCriteriaHint =>
      'The condition and threshold cannot be changed later. Add a new badge for another condition.';

  @override
  String get adminCriteriaStreak => 'Longest overall streak (days)';

  @override
  String get adminCriteriaCompleted => 'Challenges completed';

  @override
  String get adminCriteriaPerfect => 'Perfect challenges';

  @override
  String get adminCriteriaWins => 'Challenges won';

  @override
  String get adminCriteriaModerated => 'Challenges moderated';

  @override
  String get adminCriteriaUnknown => 'A condition this version does not know';

  @override
  String get adminThreshold => 'Threshold';

  @override
  String adminThresholdInvalid(int max) {
    return 'Enter a number from 1 to $max.';
  }

  @override
  String adminCriteriaValue(String criteria, int threshold) {
    return '$criteria: $threshold';
  }

  @override
  String get adminSaved => 'Saved.';

  @override
  String adminIconName(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'fitness_center': 'Dumbbell',
      'directions_walk': 'Person walking',
      'directions_run': 'Person running',
      'directions_bike': 'Cyclist',
      'menu_book': 'Book',
      'alarm': 'Alarm clock',
      'bedtime': 'Moon',
      'restaurant': 'Fork and knife',
      'water_drop': 'Water drop',
      'school': 'Graduation cap',
      'self_improvement': 'Meditation',
      'music_note': 'Music note',
      'savings': 'Piggy bank',
      'category': 'Shapes',
      'flag': 'Flag',
      'local_fire_department': 'Flame',
      'whatshot': 'Big flame',
      'verified': 'Check mark',
      'emoji_events': 'Trophy',
      'gavel': 'Gavel',
      'star': 'Star',
      'bolt': 'Lightning bolt',
      'favorite': 'Heart',
      'military_tech': 'Medal',
      'other': 'Another icon',
    });
    return '$_temp0';
  }

  @override
  String adminColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'brick': 'Brick red',
      'orange': 'Orange',
      'lightGreen': 'Light green',
      'green': 'Green',
      'lightBlue': 'Light blue',
      'blue': 'Blue',
      'indigo': 'Indigo',
      'purple': 'Purple',
      'cherry': 'Cherry',
      'grey': 'Grey',
      'other': 'Another color',
    });
    return '$_temp0';
  }

  @override
  String greeting(String part, String name) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'Good morning, $name',
      'day': 'Hello, $name',
      'other': 'Good evening, $name',
    });
    return '$_temp0';
  }

  @override
  String get stampApproved => 'APPROVED';

  @override
  String get stampRejected => 'REJECTED';

  @override
  String ticketDay(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String ticketProgress(int day, int total) {
    return '$day/$total days';
  }

  @override
  String get ticketRankTitle => 'Rank';

  @override
  String ticketRank(String rank) {
    return '#$rank';
  }

  @override
  String get ticketPointsTitle => 'Points';

  @override
  String get ticketStreakTitle => 'Streak';

  @override
  String ticketWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String ticketModerator(String name) {
    return '$name is reviewing';
  }

  @override
  String ticketGain(String points) {
    return '$points points';
  }

  @override
  String get ticketInvite => 'Invite';
}
