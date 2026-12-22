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

  /// S19; [user] builds the location for one user.
  static const userPattern = '/users/:uid';
  static String user(String uid) => '/users/${Uri.encodeComponent(uid)}';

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
