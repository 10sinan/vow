import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const home = '/home';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) => GoRouter(
  initialLocation: AppRoutes.splash,
  redirect: _redirect,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, _) => const _PlaceholderScreen(key: Key('splash')),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (_, _) => const _PlaceholderScreen(key: Key('home')),
    ),
  ],
);

// TODO(prompt-02): implement the docs/05 §4.2 guards (no session →
// /login?from=, unverified e-mail → /verify-email, missing profile →
// /setup-profile, banned/suspended → /blocked, /admin/** for admins only).
String? _redirect(BuildContext context, GoRouterState state) => null;

/// Temporary screen for the skeleton; replaced by real screens in later
/// prompts.
class _PlaceholderScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).appTitle)),
    body: Center(
      child: Icon(
        Icons.handshake_rounded,
        size: 96,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
