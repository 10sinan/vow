import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/friends/presentation/widgets/user_tile.dart';
import 'package:vow/features/notifications/domain/repositories/notification_repository.dart';
import 'package:vow/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_tile.dart';

/// S21: what happened, the latest first.
class NotificationsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  static const pageSize = 30;

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  int _limit = NotificationsScreen.pageSize;

  /// Stays while a longer list loads.
  NotificationPage? _shown;

  Future<void> _markAll(DateTime upTo) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(notificationReaderProvider.notifier)
        .markAll(upTo: upTo);
    if (result case Err(:final failure) when messenger.mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
    }
  }

  void _retry() {
    final me = ref.read(activeUidProvider);
    if (me != null) ref.invalidate(notificationsOfProvider(me, _limit));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final page = ref.watch(notificationsProvider(_limit));
    if (page.hasValue) _shown = page.value;
    final shown = page.value ?? _shown;
    final isMarking = ref.watch(notificationReaderProvider).isLoading;
    final latest = shown?.items.firstOrNull;
    // The count may be unknown while the list is there.
    final hasUnread =
        ref.watch(unreadCountProvider) > 0 ||
        (shown?.items.any((n) => !n.isRead) ?? false);
    return Scaffold(
      key: const Key('notifications'),
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          IconButton(
            key: const Key('notifications-read-all'),
            tooltip: l10n.notificationsReadAll,
            icon: const Icon(Icons.done_all_rounded),
            onPressed: isMarking || !hasUnread || latest == null
                ? null
                : () => unawaited(_markAll(latest.createdAt)),
          ),
        ],
      ),
      body: _body(l10n, page, shown),
    );
  }

  Widget _body(
    AppLocalizations l10n,
    AsyncValue<NotificationPage> page,
    NotificationPage? shown,
  ) {
    final isLoading = page.isLoading && !page.hasValue;
    final error = page.hasValue || page.isLoading ? null : page.error;
    if (shown == null) {
      return error == null
          ? DelayedLoading(
              child: ListView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < 6; i++) const UserTileSkeleton(),
                ],
              ),
            )
          : AppErrorView(message: failureMessage(l10n, error), onRetry: _retry);
    }
    if (shown.items.isEmpty && !shown.hasMore) {
      return AppEmptyView(
        icon: Icons.notifications_none_rounded,
        title: l10n.notificationsEmptyTitle,
        description: l10n.notificationsEmptyBody,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      itemCount: shown.items.length + 1,
      itemBuilder: (context, i) {
        if (i < shown.items.length) {
          final notification = shown.items[i];
          return NotificationTile(
            notification,
            key: Key('notification-${notification.id}'),
          );
        }
        if (isLoading) return const DelayedLoading(child: UserTileSkeleton());
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: error != null
              ? InlineError(
                  message: failureMessage(l10n, error),
                  onRetry: _retry,
                )
              : shown.hasMore
              ? TextButton(
                  key: const Key('notifications-older'),
                  onPressed: () =>
                      setState(() => _limit += NotificationsScreen.pageSize),
                  child: Text(l10n.notificationsOlder),
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }
}
