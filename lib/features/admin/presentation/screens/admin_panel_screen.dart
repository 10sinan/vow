import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/features/admin/domain/repositories/moderation_repository.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';

/// S23: how much there is to do, and the way to everything else.
class AdminPanelScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    Widget row(AdminCount a, AdminCount b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Expanded(child: _Count(a)),
          Expanded(child: _Count(b)),
        ],
      ),
    );
    return Scaffold(
      key: const Key('admin'),
      appBar: AppBar(title: Text(l10n.adminTitle)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(adminCountProvider),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            row(AdminCount.openReports, AdminCount.activeChallenges),
            const SizedBox(height: AppSpacing.xs),
            row(AdminCount.suspendedUsers, AdminCount.bannedUsers),
            const SizedBox(height: AppSpacing.md),
            for (final (key, icon, label, route) in [
              (
                'admin-reports',
                Icons.flag_rounded,
                l10n.adminReports,
                AppRoutes.adminReports,
              ),
              (
                'admin-users',
                Icons.group_rounded,
                l10n.adminUsers,
                AppRoutes.adminUsers,
              ),
              (
                'admin-categories',
                Icons.category_rounded,
                l10n.adminCategories,
                AppRoutes.adminCategories,
              ),
              (
                'admin-badges',
                Icons.military_tech_rounded,
                l10n.adminBadges,
                AppRoutes.adminBadges,
              ),
            ])
              ListTile(
                key: Key(key),
                contentPadding: EdgeInsets.zero,
                leading: Icon(icon),
                title: Text(label),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => unawaited(context.push(route)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Count extends ConsumerWidget {
  const new(this.what);

  final AdminCount what;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.titleLarge;
    final count = ref.watch(adminCountProvider(what));
    final hasFailed = count.hasError && !count.isLoading;
    return Card(
      key: Key('count-${what.name}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            MergeSemantics(
              child: Column(
                children: [
                  if (count.isLoading && !count.hasValue)
                    const Skeleton(height: 28, width: 40)
                  else
                    Text(hasFailed ? '—' : '${count.value}', style: style),
                  Text(switch (what) {
                    AdminCount.openReports => l10n.adminCountReports,
                    AdminCount.suspendedUsers => l10n.adminCountSuspended,
                    AdminCount.bannedUsers => l10n.adminCountBanned,
                    AdminCount.activeChallenges => l10n.adminCountChallenges,
                  }, textAlign: TextAlign.center),
                ],
              ),
            ),
            if (hasFailed)
              TextButton(
                onPressed: () => ref.invalidate(adminCountProvider(what)),
                child: Text(l10n.retry),
              ),
          ],
        ),
      ),
    );
  }
}
