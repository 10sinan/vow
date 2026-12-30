import 'package:meta/meta.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';

/// Everything the route guard needs, captured at redirect time.
@immutable
class AuthSnapshot {
  const new({
    required this.isLoading,
    this.authUser,
    this.appUser,
    this.onboardingSeen = false,
  });

  /// True until the auth state is known, and — for a verified account — until
  /// `users/{uid}` has arrived (see [appUser]).
  final bool isLoading;
  final AuthUser? authUser;

  /// Must belong to [authUser]; `null` while it has not been loaded.
  final AppUser? appUser;
  final bool onboardingSeen;
}

/// Route guard (modules/auth §6, docs/05 §4.2). Checks, in order: no session →
/// unverified e-mail → blocked → missing profile → admin pages. Returns the
/// location to go to, or `null` to stay. Pure, so every combination is
/// unit-tested.
String? authRedirect({required AuthSnapshot state, required Uri location}) {
  final path = location.path;
  final target = _target(location);

  String? goTo(String route, {String? from}) {
    final uri = Uri(
      path: route,
      queryParameters: from == null ? null : {'from': from},
    ).toString();
    return uri == location.toString() ? null : uri;
  }

  if (state.isLoading) {
    return path == AppRoutes.splash
        ? null
        : goTo(AppRoutes.splash, from: target);
  }

  final user = state.authUser;
  if (user == null) {
    if (AppRoutes.guestOnly.contains(path)) return null;
    if (path == AppRoutes.splash) {
      return state.onboardingSeen
          ? goTo(AppRoutes.login, from: target)
          : AppRoutes.onboarding;
    }
    // Any other (protected) route.
    return goTo(AppRoutes.login, from: target);
  }

  if (!user.emailVerified) {
    return path == AppRoutes.verifyEmail ? null : AppRoutes.verifyEmail;
  }

  final appUser = state.appUser;
  if (appUser == null || appUser.uid != user.uid) {
    // users/{uid} not there yet (onUserCreate delay): wait on the splash.
    return path == AppRoutes.splash
        ? null
        : goTo(AppRoutes.splash, from: target);
  }
  if (appUser.status.isBlocked) {
    return path == AppRoutes.blocked ? null : AppRoutes.blocked;
  }
  if (!appUser.isProfileComplete) {
    return path == AppRoutes.setupProfile ? null : AppRoutes.setupProfile;
  }
  if (AppRoutes.authFlow.contains(path)) return target ?? AppRoutes.home;
  if (AppRoutes.isAdminPath(path) && appUser.globalRole != GlobalRole.admin) {
    return AppRoutes.home;
  }
  return null;
}

/// Where to continue after the funnel: the `from` parameter if it is a safe
/// in-app path, otherwise the current location when it is a real (non-funnel)
/// route.
String? _target(Uri location) {
  final from = location.queryParameters['from'];
  if (from != null) return _isSafe(from) ? from : null;
  if (AppRoutes.authFlow.contains(location.path)) return null;
  return location.toString();
}

bool _isSafe(String from) {
  if (!from.startsWith('/') || from.startsWith('//')) return false;
  final uri = Uri.tryParse(from);
  return uri != null &&
      !uri.hasScheme &&
      !uri.hasAuthority &&
      !AppRoutes.authFlow.contains(uri.path);
}
