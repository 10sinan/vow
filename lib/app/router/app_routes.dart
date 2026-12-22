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
  static const settings = '/settings';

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
