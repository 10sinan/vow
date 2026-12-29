import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/router/app_shell.dart';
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
import 'package:vow/features/challenges/domain/services/validate_settings.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_preview_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenge_wizard_screen.dart';
import 'package:vow/features/challenges/presentation/screens/challenges_screen.dart';
import 'package:vow/features/challenges/presentation/screens/invite_friends_screen.dart';
import 'package:vow/features/challenges/presentation/screens/join_screen.dart';
import 'package:vow/features/checkins/presentation/screens/check_in_form_screen.dart';
import 'package:vow/features/checkins/presentation/screens/check_in_screen.dart';
import 'package:vow/features/friends/presentation/screens/blocked_users_screen.dart';
import 'package:vow/features/friends/presentation/screens/friends_screen.dart';
import 'package:vow/features/friends/presentation/screens/user_profile_screen.dart';
import 'package:vow/features/friends/presentation/screens/user_search_screen.dart';
import 'package:vow/features/home/presentation/home_screen.dart';
import 'package:vow/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:vow/features/penalties/presentation/screens/penalties_screen.dart';
import 'package:vow/features/penalties/presentation/screens/penalty_proof_screen.dart';
import 'package:vow/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:vow/features/profile/presentation/screens/profile_screen.dart';
import 'package:vow/features/reviews/presentation/screens/review_queue_screen.dart';
import 'package:vow/features/reviews/presentation/screens/review_screen.dart';
import 'package:vow/features/settings/presentation/settings_screen.dart';

export 'package:vow/app/router/app_routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Re-runs the guard whenever something it looks at changes (modules/auth
  // §8.3). Not on every change of the user document: a refresh undoes a pop
  // that happens at the same moment, so saving the profile would leave the
  // edit screen open.
  final refresh = _RefreshNotifier();
  void notify(Object? _, Object? _) => refresh.ping();
  ref
    ..listen(authStateProvider, notify)
    ..listen(
      currentAppUserProvider.select((user) {
        final u = user.value;
        return (
          user.isLoading,
          user.hasError,
          u?.uid,
          u?.status,
          u?.isProfileComplete,
        );
      }),
      notify,
    )
    ..listen(onboardingSeenProvider, notify);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (_, state) =>
        authRedirect(state: readAuthSnapshot(ref), location: state.uri),
    routes: [
      // No transitions between splash and shell: the shell has a global key, so
      // it must not come back while its old page is still animating out.
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (_, state) =>
            NoTransitionPage(key: state.pageKey, child: const SplashScreen()),
      ),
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
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, state, shell) => NoTransitionPage(
          key: state.pageKey,
          child: AppShell(shell: shell),
        ),
        branches: [
          for (final (path, screen) in const [
            (AppRoutes.home, HomeScreen()),
            (AppRoutes.challenges, ChallengesScreen()),
            (AppRoutes.friends, FriendsScreen()),
            (AppRoutes.profile, ProfileScreen()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => screen)],
            ),
        ],
      ),
      // Before the pattern, which would take "new" for an ID.
      GoRoute(
        path: AppRoutes.newChallenge,
        builder: (_, _) => const ChallengeWizardScreen(),
      ),
      GoRoute(
        path: AppRoutes.challengePattern,
        builder: (_, state) => ChallengeScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.leaderboardPattern,
        builder: (_, state) => ChallengeScreen(
          id: state.pathParameters['id']!,
          opensLeaderboard: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.penaltiesPattern,
        builder: (_, state) =>
            PenaltiesScreen(challengeId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.penaltyProofPattern,
        builder: (_, state) =>
            PenaltyProofScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.editChallengePattern,
        builder: (_, state) => ChallengeWizardScreen(
          id: state.pathParameters['id'],
          firstStep: WizardStep.values
              .asNameMap()[state.uri.queryParameters['step']],
        ),
      ),
      GoRoute(
        path: AppRoutes.inviteFriendsPattern,
        builder: (_, state) =>
            InviteFriendsScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.addCheckInPattern,
        builder: (_, state) =>
            CheckInFormScreen.forToday(state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.editCheckInPattern,
        builder: (_, state) =>
            CheckInFormScreen.forCheckIn(state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.checkInPattern,
        builder: (_, state) => CheckInScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.reviewQueuePattern,
        builder: (_, state) =>
            ReviewQueueScreen(challengeId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.reviewPattern,
        builder: (_, state) => ReviewScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.join, builder: (_, _) => const JoinScreen()),
      GoRoute(
        path: AppRoutes.joinCodePattern,
        builder: (_, state) => ChallengePreviewScreen.byCode(
          state.pathParameters['code']!,
          fromSummary: AppRoutes.isFromSummary(state.uri),
        ),
      ),
      GoRoute(
        path: AppRoutes.invitePattern,
        builder: (_, state) => ChallengePreviewScreen.byInvite(
          state.pathParameters['id']!,
          fromSummary: AppRoutes.isFromSummary(state.uri),
        ),
      ),
      GoRoute(
        path: AppRoutes.userSearch,
        builder: (_, _) => const UserSearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.userPattern,
        redirect: (_, state) =>
            state.pathParameters['uid'] == ref.read(activeUidProvider)
            ? AppRoutes.profile
            : null,
        builder: (_, state) =>
            UserProfileScreen(uid: state.pathParameters['uid']!),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.blockedUsers,
        builder: (_, _) => const BlockedUsersScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, _) => const NotificationsScreen(),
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
