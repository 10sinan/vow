import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';

/// Shows an admin screen once the token carries the role (modules/admin §8.2).
/// Whoever does not have the role never gets here: see the route guard.
class AdminGate extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(adminAccessProvider);
    if (access.hasValue) return child;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const Key('admin-gate'),
      appBar: AppBar(title: Text(l10n.adminTitle)),
      body: access.isLoading
          ? const UserListSkeleton()
          : AppErrorView(
              message: failureMessage(l10n, access.error!),
              onRetry: () => ref.invalidate(adminAccessProvider),
            ),
    );
  }
}
