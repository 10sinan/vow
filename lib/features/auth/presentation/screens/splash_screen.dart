import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';

/// S01. Shown while the route guard waits for the auth state and, for a
/// verified account, for `users/{uid}` (which `onUserCreate` may write a
/// moment after sign-up). If that document has not arrived in [timeout], an
/// error with "Try again" is shown (modules/auth §11).
class SplashScreen extends ConsumerStatefulWidget {
  const new({super.key, this.timeout = const Duration(seconds: 10)});

  final Duration timeout;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;
  var _timedOut = false;

  /// Providers keep their old error while they reload.
  var _retrying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(widget.timeout, () {
      if (!mounted) return;
      setState(() {
        _timedOut = true;
        _retrying = false;
      });
    });
  }

  void _retry() {
    ref
      ..invalidate(authStateProvider)
      ..invalidate(currentAppUserProvider);
    setState(() {
      _timedOut = false;
      _retrying = true;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasError =
        ref.watch(authStateProvider).hasError ||
        ref.watch(currentAppUserProvider).hasError;
    final failed = _timedOut || (hasError && !_retrying);

    return Scaffold(
      key: const Key('splash'),
      body: SafeArea(
        child: failed
            ? AppErrorView(
                key: const Key('splash-error'),
                message: l10n.splashLoadFailed,
                icon: Icons.cloud_off_rounded,
                onRetry: _retry,
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.handshake_rounded,
                      size: 96,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 24),
                    // Full-screen indicator is allowed here (docs/05 L1).
                    CircularProgressIndicator(semanticsLabel: l10n.appTitle),
                  ],
                ),
              ),
      ),
    );
  }
}
