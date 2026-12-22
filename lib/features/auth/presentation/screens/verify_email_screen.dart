import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/features/auth/presentation/providers/auth_controllers.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';

/// BR-02: the only screen an unverified account can see.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const new({super.key});

  /// Wait between two resend requests.
  static const resendCooldown = 60;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

enum _Action { confirm, resend, signOut }

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  Timer? _timer;

  /// The verification e-mail was just sent on sign-up, so start cooling down.
  int _cooldown = VerifyEmailScreen.resendCooldown;
  _Action? _running;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    // Plain assignment: this also runs from initState (no setState there);
    // callers after the first build rebuild via their own setState.
    _cooldown = VerifyEmailScreen.resendCooldown;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _running = _Action.confirm);
    final verified = await ref
        .read(verifyEmailControllerProvider.notifier)
        .confirm();
    if (!mounted) return;
    setState(() => _running = null);
    // On success the route guard leaves this screen by itself.
    if (verified == false) showSnack(context, l10n.verifyEmailNotYet);
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _running = _Action.resend);
    final ok = await ref.read(verifyEmailControllerProvider.notifier).resend();
    if (!mounted) return;
    setState(() => _running = null);
    if (ok) {
      showSnack(context, l10n.verifyEmailResent);
      setState(_startCooldown);
    }
  }

  Future<void> _signOut() async {
    setState(() => _running = _Action.signOut);
    await ref.read(accountControllerProvider.notifier).signOut();
    if (mounted) setState(() => _running = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref
      ..listen(verifyEmailControllerProvider, (_, next) {
        if (next case AsyncError(:final error)) {
          showSnack(context, failureMessage(l10n, error));
        }
      })
      ..listen(accountControllerProvider, (_, next) {
        if (next case AsyncError(:final error)) {
          showSnack(context, failureMessage(l10n, error));
        }
      });
    final email = ref.watch(authStateProvider).value?.email ?? '';
    final busy = _running != null;

    return AuthScaffold(
      title: l10n.verifyEmailTitle,
      children: [
        Icon(
          Icons.mark_email_unread_rounded,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.verifyEmailBody(email), textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.lg),
        SubmitButton(
          key: const Key('verify-confirm'),
          label: l10n.verifyEmailConfirm,
          loading: _running == _Action.confirm,
          onPressed: busy ? null : _confirm,
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          key: const Key('verify-resend'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSpacing.minTouchTarget),
          ),
          onPressed: busy || _cooldown > 0 ? null : _resend,
          child: Text(
            _cooldown > 0
                ? l10n.verifyEmailResendIn(_cooldown)
                : l10n.verifyEmailResend,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          key: const Key('verify-sign-out'),
          onPressed: busy ? null : _signOut,
          child: Text(l10n.signOut),
        ),
      ],
    );
  }
}
