import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/presentation/providers/auth_controllers.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';

/// BR-07 / US-06: suspended or banned accounts can only sign out.
class BlockedScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(currentAppUserProvider).value?.status;
    final loading = ref.watch(accountControllerProvider).isLoading;

    return AuthScaffold(
      title: l10n.blockedTitle,
      children: [
        Icon(
          Icons.block_rounded,
          size: 64,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          status == UserStatus.suspended
              ? l10n.blockedBodySuspended
              : l10n.blockedBodyBanned,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        SubmitButton(
          key: const Key('blocked-sign-out'),
          label: l10n.signOut,
          loading: loading,
          onPressed: () =>
              ref.read(accountControllerProvider.notifier).signOut(),
        ),
      ],
    );
  }
}
