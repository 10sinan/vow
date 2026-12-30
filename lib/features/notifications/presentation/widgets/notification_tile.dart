import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/friends/presentation/widgets/user_tile.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';
import 'package:vow/features/notifications/presentation/notification_location.dart';
import 'package:vow/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:vow/features/notifications/presentation/widgets/notification_format.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';

/// One notification of S21.
class NotificationTile extends ConsumerWidget {
  const new(this.notification, {super.key});

  final AppNotification notification;

  void _open(BuildContext context, WidgetRef ref) {
    // The screen does not wait for it (BR-20).
    unawaited(ref.read(notificationReaderProvider.notifier).open(notification));
    final location = notificationLocation(notification.event);
    if (location == null) return;
    // A tab cannot be put on top of the tabs.
    if (location == AppRoutes.profile) {
      context.go(location);
    } else {
      unawaited(context.push(location));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final format = ChallengeFormat.of(context);
    final event = notification.event;
    final actorId = notificationActor(event);

    // Names are not part of the notification (BR-07).
    final profile = actorId == null
        ? null
        : ref.watch(userProfileProvider(actorId));
    if (profile != null && profile.isLoading && !profile.hasValue) {
      return const UserTileSkeleton();
    }
    final user = profile?.value;
    final actor = user == null || user.status.isBlocked ? null : user;

    final isUnread = !notification.isRead;
    final text = notificationText(
      l10n,
      format,
      event,
      actor: actor?.displayName ?? l10n.userUnavailable,
    );
    final details = [
      ?notificationContext(event),
      timeAgo(
        l10n,
        format,
        notification.createdAt,
        now: ref.watch(minuteClockProvider),
        timezone: ref.watch(deviceTimezoneProvider).value ?? 'UTC',
      ),
    ];
    void open() => _open(context, ref);
    return Semantics(
      button: true,
      label:
          '${isUnread ? '${l10n.notificationUnread}. ' : ''}'
          '${[text, ...details].join(', ')}',
      onTap: open,
      excludeSemantics: true,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              if (actorId != null)
                UserAvatar(
                  name: actor?.displayName ?? '',
                  photoUrl: actor?.photoUrl,
                )
              else
                CircleAvatar(radius: 24, child: Icon(notificationIcon(event))),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Text(
                      text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: isUnread ? FontWeight.bold : null,
                      ),
                    ),
                    Text(
                      details.join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Next to the bold text: colour alone says nothing (docs/05 §1.3).
              if (isUnread)
                Icon(
                  Icons.circle,
                  key: Key('unread-${notification.id}'),
                  size: 12,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
