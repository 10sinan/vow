import 'package:flutter_test/flutter_test.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/router/auth_redirect.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';

import '../../helpers/fakes.dart';

String? redirect(AuthSnapshot state, String location) =>
    authRedirect(state: state, location: Uri.parse(location));

void main() {
  const loading = AuthSnapshot(isLoading: true);
  const signedOut = AuthSnapshot(isLoading: false);
  const signedOutSeen = AuthSnapshot(isLoading: false, onboardingSeen: true);
  const unverified = AuthSnapshot(isLoading: false, authUser: unverifiedUser);
  const docMissing = AuthSnapshot(isLoading: false, authUser: verifiedUser);
  final incomplete = AuthSnapshot(
    isLoading: false,
    authUser: verifiedUser,
    appUser: appUser(username: null),
  );
  final banned = AuthSnapshot(
    isLoading: false,
    authUser: verifiedUser,
    appUser: appUser(status: UserStatus.banned),
  );
  final suspendedIncomplete = AuthSnapshot(
    isLoading: false,
    authUser: verifiedUser,
    appUser: appUser(username: null, status: UserStatus.suspended),
  );
  final ready = AuthSnapshot(
    isLoading: false,
    authUser: verifiedUser,
    appUser: appUser(),
  );
  final admin = AuthSnapshot(
    isLoading: false,
    authUser: verifiedUser,
    appUser: appUser(role: GlobalRole.admin),
  );
  final bannedAdmin = AuthSnapshot(
    isLoading: false,
    authUser: verifiedUser,
    appUser: appUser(role: GlobalRole.admin, status: UserStatus.banned),
  );
  final otherUsersDoc = AuthSnapshot(
    isLoading: false,
    authUser: verifiedUser,
    appUser: appUser(uid: 'someone-else'),
  );

  // (description, state, location, expected redirect; null = stay)
  final cases = <(String, AuthSnapshot, String, String?)>[
    // Admin pages
    ('an admin opens the panel', admin, '/admin', null),
    ('an admin opens a report', admin, '/admin/reports/r1', null),
    ('nobody else opens the panel', ready, '/admin', '/home'),
    ('nobody else opens a report', ready, '/admin/reports/r1', '/home'),
    ('only whole segments count', ready, '/administration', null),
    ('a banned admin', bannedAdmin, '/admin', '/blocked'),
    ('signed out', signedOutSeen, '/admin', '/login?from=%2Fadmin'),
    // Loading
    ('loading stays on splash', loading, '/splash', null),
    (
      'loading keeps a deep link',
      loading,
      '/settings',
      '/splash?from=%2Fsettings',
    ),
    (
      'loading keeps an existing from',
      loading,
      '/login?from=/settings',
      '/splash?from=%2Fsettings',
    ),
    ('loading from a funnel route', loading, '/login', '/splash'),

    // Signed out
    ('signed out: splash → onboarding', signedOut, '/splash', '/onboarding'),
    (
      'signed out, onboarding seen: splash → login',
      signedOutSeen,
      '/splash',
      '/login',
    ),
    (
      'signed out: splash with from → login keeps it',
      signedOutSeen,
      '/splash?from=/settings',
      '/login?from=%2Fsettings',
    ),
    (
      'signed out: protected → login?from',
      signedOut,
      '/home',
      '/login?from=%2Fhome',
    ),
    (
      'signed out: settings → login?from',
      signedOut,
      '/settings',
      '/login?from=%2Fsettings',
    ),
    for (final r in AppRoutes.guestOnly)
      ('signed out: guest route $r stays', signedOut, r, null),
    ('signed out: verify-email → login', signedOut, '/verify-email', '/login'),
    (
      'signed out: setup-profile → login',
      signedOut,
      '/setup-profile',
      '/login',
    ),
    ('signed out: blocked → login', signedOut, '/blocked', '/login'),

    // Unverified (BR-02)
    ('unverified: home → verify', unverified, '/home', '/verify-email'),
    ('unverified: login → verify', unverified, '/login', '/verify-email'),
    ('unverified: splash → verify', unverified, '/splash', '/verify-email'),
    ('unverified: stays on verify', unverified, '/verify-email', null),
    (
      'unverified: setup-profile → verify',
      unverified,
      '/setup-profile',
      '/verify-email',
    ),

    // Verified, users/{uid} not there yet
    ('doc missing: waits on splash', docMissing, '/splash', null),
    (
      'doc missing: home → splash?from',
      docMissing,
      '/home',
      '/splash?from=%2Fhome',
    ),
    ('doc missing: login → splash', docMissing, '/login', '/splash'),
    (
      'doc of another uid is ignored',
      otherUsersDoc,
      '/home',
      '/splash?from=%2Fhome',
    ),

    // Blocked (BR-07) — checked before the profile
    ('banned: home → blocked', banned, '/home', '/blocked'),
    ('banned: stays on blocked', banned, '/blocked', null),
    ('banned: settings → blocked', banned, '/settings', '/blocked'),
    (
      'blocked wins over missing profile',
      suspendedIncomplete,
      '/setup-profile',
      '/blocked',
    ),

    // Profile missing (BR-06)
    ('incomplete: home → setup', incomplete, '/home', '/setup-profile'),
    ('incomplete: splash → setup', incomplete, '/splash', '/setup-profile'),
    ('incomplete: stays on setup', incomplete, '/setup-profile', null),
    ('incomplete: settings → setup', incomplete, '/settings', '/setup-profile'),

    // Ready
    ('ready: stays on home', ready, '/home', null),
    ('ready: stays on settings', ready, '/settings', null),
    ('ready: splash → home', ready, '/splash', '/home'),
    ('ready: login → home', ready, '/login', '/home'),
    ('ready: login?from → from', ready, '/login?from=/settings', '/settings'),
    (
      'ready: splash?from → from',
      ready,
      '/splash?from=%2Fsettings',
      '/settings',
    ),
    ('ready: setup-profile → home', ready, '/setup-profile', '/home'),
    ('ready: verify-email → home', ready, '/verify-email', '/home'),
    ('ready: blocked → home', ready, '/blocked', '/home'),
    for (final r in AppRoutes.guestOnly)
      ('ready: guest route $r → home', ready, r, '/home'),

    // Unsafe `from` values are ignored
    (
      'external from is ignored',
      ready,
      '/login?from=https://evil.example',
      '/home',
    ),
    (
      'protocol-relative from is ignored',
      ready,
      '/login?from=//evil.example',
      '/home',
    ),
    ('funnel from is ignored', ready, '/login?from=/login', '/home'),
  ];

  group('authRedirect', () {
    for (final (name, state, location, expected) in cases) {
      test(name, () => expect(redirect(state, location), expected));
    }

    test('never redirects to the current location (no loops)', () {
      final states = [
        loading,
        signedOut,
        signedOutSeen,
        unverified,
        docMissing,
        incomplete,
        banned,
        ready,
      ];
      final locations = [...AppRoutes.authFlow, '/home', '/settings'];
      for (final s in states) {
        for (final l in locations) {
          final first = redirect(s, l);
          if (first == null) continue;
          expect(first, isNot(l));
          // Following the redirect must settle immediately.
          expect(redirect(s, first), isNull, reason: '$l → $first');
        }
      }
    });
  });
}
