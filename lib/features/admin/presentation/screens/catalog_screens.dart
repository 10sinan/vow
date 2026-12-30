import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/presentation/providers/catalog_providers.dart';
import 'package:vow/features/admin/presentation/widgets/catalog_choices.dart';
import 'package:vow/features/badges/presentation/widgets/badge_showcase.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';

/// S24: all categories in the order in which they are offered.
class CategoriesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _CatalogScaffold<CategoryDraft>(
      key: const Key('categories'),
      title: l10n.adminCategories,
      icon: Icons.category_outlined,
      addLabel: l10n.adminAddCategory,
      addRoute: AppRoutes.newCategory,
      records: ref.watch(categoryRecordsProvider),
      onRetry: () => ref.invalidate(categoryRecordsProvider),
      tile: (c) => _RecordTile(
        key: Key('category-${c.slug}'),
        icon: categoryIcon(c.icon),
        color: catalogColor(c.color),
        name: c.name.of(l10n.localeName),
        details: c.slug,
        isActive: c.isActive,
        route: AppRoutes.category(c.slug),
      ),
    );
  }
}

/// S24: all badges.
class BadgesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _CatalogScaffold<BadgeDraft>(
      key: const Key('badges'),
      title: l10n.adminBadges,
      icon: Icons.military_tech_outlined,
      addLabel: l10n.adminAddBadge,
      addRoute: AppRoutes.newBadge,
      records: ref.watch(badgeRecordsProvider),
      onRetry: () => ref.invalidate(badgeRecordsProvider),
      tile: (b) => _RecordTile(
        key: Key('badge-${b.slug}'),
        icon: badgeIcon(b.icon),
        name: b.name.of(l10n.localeName),
        details: '${b.slug} · ${tierLabel(l10n, b.tier)}',
        isActive: b.isActive,
        route: AppRoutes.badge(b.slug),
      ),
    );
  }
}

class _CatalogScaffold<T> extends StatelessWidget {
  const new({
    required this.title,
    required this.icon,
    required this.addLabel,
    required this.addRoute,
    required this.records,
    required this.onRetry,
    required this.tile,
    super.key,
  });

  final String title;
  final IconData icon;
  final String addLabel;
  final String addRoute;
  final AsyncValue<List<T>> records;
  final VoidCallback onRetry;
  final Widget Function(T record) tile;

  @override
  Widget build(BuildContext context) {
    void add() => unawaited(context.push(addRoute));
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            key: const Key('add'),
            tooltip: addLabel,
            onPressed: add,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: _body(AppLocalizations.of(context), add),
    );
  }

  Widget _body(AppLocalizations l10n, VoidCallback add) {
    if (!records.hasValue) {
      return records.isLoading
          ? const UserListSkeleton()
          : AppErrorView(
              message: failureMessage(l10n, records.error!),
              onRetry: onRetry,
            );
    }
    final all = records.requireValue;
    if (all.isEmpty) {
      return AppEmptyView(
        icon: icon,
        title: l10n.adminCatalogEmpty,
        actionLabel: addLabel,
        onAction: add,
      );
    }
    return ListView.builder(
      itemCount: all.length,
      itemBuilder: (_, i) => tile(all[i]),
    );
  }
}

/// Faded when it is switched off. The text says so, too (docs/05 §1.3).
class _RecordTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.name,
    required this.details,
    required this.isActive,
    required this.route,
    this.color,
    super.key,
  });

  final IconData icon;
  final Color? color;
  final String name;
  final String details;
  final bool isActive;
  final String route;

  @override
  Widget build(BuildContext context) {
    final off = AppLocalizations.of(context).adminOff;
    final faded = isActive ? null : Theme.of(context).colorScheme.outline;
    return ListTile(
      leading: Icon(icon, color: faded ?? color),
      title: Text(name, style: TextStyle(color: faded)),
      subtitle: Text(isActive ? details : '$details · $off'),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => unawaited(context.push(route)),
    );
  }
}
