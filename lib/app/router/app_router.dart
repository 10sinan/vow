import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/router/auth_redirect.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/screens/blocked_screen.dart';
import 'package:vow/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:vow/features/auth/presentation/screens/login_screen.dart';
import 'package:vow/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:vow/features/auth/presentation/screens/register_screen.dart';
import 'package:vow/features/auth/presentation/screens/setup_profile_screen.dart';
import 'package:vow/features/auth/presentation/screens/splash_screen.dart';
import 'package:vow/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:vow/features/home/presentation/home_screen.dart';
import 'package:vow/features/settings/presentation/settings_screen.dart';

export 'package:vow/app/router/app_routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Re-runs the guard whenever the session, the user document or the
  // onboarding flag changes (modules/auth §8.3).
  final refresh = _RefreshNotifier();
  void notify(Object? _, Object? _) => refresh.ping();
  ref
    ..listen(authStateProvider, notify)
    ..listen(currentAppUserProvider, notify)
    ..listen(onboardingSeenProvider, notify);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (_, state) =>
        authRedirect(state: readAuthSnapshot(ref), location: state.uri),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (_, _) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: AppRoutes.setupProfile,
        builder: (_, _) => const SetupProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.blocked,
        builder: (_, _) => const BlockedScreen(),
      ),
      GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}

/// Reads the providers the guard depends on into an [AuthSnapshot].
@visibleForTesting
AuthSnapshot readAuthSnapshot(Ref ref) {
  final auth = ref.read(authStateProvider);
  final onboardingSeen = ref.read(onboardingSeenProvider);
  if (!auth.hasValue) {
    // Still loading, or errored (the splash shows the error).
    return AuthSnapshot(isLoading: true, onboardingSeen: onboardingSeen);
  }
  final user = auth.value;
  return AuthSnapshot(
    isLoading: false,
    authUser: user,
    appUser: user != null && user.emailVerified
        ? ref.read(currentAppUserProvider).value
        : null,
    onboardingSeen: onboardingSeen,
  );
}

class _RefreshNotifier extends ChangeNotifier {
  void ping() => notifyListeners();
}
