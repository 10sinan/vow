/// Route paths (docs/05 §3).
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const setupProfile = '/setup-profile';
  static const blocked = '/blocked';
  static const home = '/home';
  static const friends = '/friends';
  static const userSearch = '/friends/search';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const settings = '/settings';
  static const blockedUsers = '/settings/blocked';

  /// S21.
  static const notifications = '/notifications';

  /// S19; [user] builds the location for one user.
  static const userPattern = '/users/:uid';
  static String user(String uid) => '/users/${Uri.encodeComponent(uid)}';

  static const challenges = '/challenges';
  static const newChallenge = '/challenges/new';
  static const challengePattern = '/challenges/:id';
  static const editChallengePattern = '/challenges/:id/edit';
  static const inviteFriendsPattern = '/challenges/:id/invite';

  /// S16: S10 with the leaderboard open.
  static const leaderboardPattern = '/challenges/:id/leaderboard';

  /// S17: the penalties of a challenge, and the proof of one.
  static const penaltiesPattern = '/challenges/:id/penalties';
  static const penaltyProofPattern = '/penalties/:id/proof';

  static const join = '/join';
  static const joinCodePattern = '/join/:code';

  /// The invite of the signed-in user to one challenge.
  static const invitePattern = '/invites/:id';

  /// S12 for today's check-in, and for one that is there already.
  static const addCheckInPattern = '/challenges/:id/check-in';
  static const editCheckInPattern = '/check-ins/:id/edit';

  /// S13.
  static const checkInPattern = '/check-ins/:id';

  /// S14 and S15.
  static const reviewQueuePattern = '/challenges/:id/review';
  static const reviewPattern = '/check-ins/:id/review';

  static String addCheckIn(String challengeId) =>
      '${challenge(challengeId)}/check-in';
  static String checkIn(String id) => '/check-ins/${Uri.encodeComponent(id)}';
  static String editCheckIn(String id) => '${checkIn(id)}/edit';
  static String reviewQueue(String challengeId) =>
      '${challenge(challengeId)}/review';
  static String review(String checkInId) => '${checkIn(checkInId)}/review';

  static String challenge(String id) =>
      '/challenges/${Uri.encodeComponent(id)}';

  /// [moderator] opens the last step, where the moderator is chosen.
  static String editChallenge(String id, {bool moderator = false}) =>
      '${challenge(id)}/edit${moderator ? '?step=people' : ''}';
  static String inviteFriends(String id) => '${challenge(id)}/invite';
  static String leaderboard(String id) => '${challenge(id)}/leaderboard';
  static String penalties(String challengeId) =>
      '${challenge(challengeId)}/penalties';
  static String penaltyProof(String id) =>
      '/penalties/${Uri.encodeComponent(id)}/proof';

  /// [fromSummary]: opened on top of the summary of the same challenge, so
  /// joining goes back to it instead of opening it twice.
  static String joinCode(String code, {bool fromSummary = false}) =>
      '/join/${Uri.encodeComponent(code)}${_from(summary: fromSummary)}';
  static String invite(String id, {bool fromSummary = false}) =>
      '/invites/${Uri.encodeComponent(id)}${_from(summary: fromSummary)}';
  static String _from({required bool summary}) =>
      summary ? '?from=summary' : '';
  static bool isFromSummary(Uri uri) =>
      uri.queryParameters['from'] == 'summary';

  /// S23–S25, only for admins (modules/admin §8.3).
  static const admin = '/admin';
  static const adminReports = '/admin/reports';
  static const adminReportPattern = '/admin/reports/:id';
  static const adminUsers = '/admin/users';
  static const adminUserPattern = '/admin/users/:uid';
  static const adminCategories = '/admin/categories';
  static const newCategory = '/admin/categories/new';
  static const categoryPattern = '/admin/categories/:slug';
  static const adminBadges = '/admin/badges';
  static const newBadge = '/admin/badges/new';
  static const badgePattern = '/admin/badges/:slug';

  static String adminReport(String id) =>
      '$adminReports/${Uri.encodeComponent(id)}';
  static String adminUser(String uid) =>
      '$adminUsers/${Uri.encodeComponent(uid)}';
  static String category(String slug) =>
      '$adminCategories/${Uri.encodeComponent(slug)}';
  static String badge(String slug) =>
      '$adminBadges/${Uri.encodeComponent(slug)}';

  static bool isAdminPath(String path) =>
      path == admin || path.startsWith('$admin/');

  /// Reachable only while signed out (modules/auth §6).
  static const Set<String> guestOnly = {
    onboarding,
    login,
    register,
    forgotPassword,
  };

  /// Steps of the sign-in funnel; never used as a `from` target.
  static const Set<String> authFlow = {
    splash,
    ...guestOnly,
    verifyEmail,
    setupProfile,
    blocked,
  };
}
