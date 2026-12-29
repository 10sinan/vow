import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/features/notifications/presentation/providers/notifications_providers.dart';

/// Opens the notifications and shows how many are unread (BR-19). In the app
/// bar of every tab, always in the same place: the last one.
class NotificationBell extends ConsumerWidget {
  const new({super.key});

  static const _max = 99;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = ref.watch(unreadCountProvider);
    return IconButton(
      key: const Key('notification-bell'),
      tooltip: count == 0
          ? l10n.notificationsTitle
          : l10n.notificationsUnread(count > _max ? '$_max+' : '$count'),
      icon: ExcludeSemantics(
        child: Badge.count(
          count: count,
          maxCount: _max,
          isLabelVisible: count > 0,
          child: const Icon(Icons.notifications_outlined),
        ),
      ),
      onPressed: () => unawaited(context.push(AppRoutes.notifications)),
    );
  }
}
