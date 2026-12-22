import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/reports/presentation/widgets/report_dialog.dart';

/// Asks for confirmation where needed, runs [action] and reports the outcome.
Future<void> runFriendAction(
  BuildContext context,
  WidgetRef ref,
  FriendAction action, {
  required String uid,
  required String name,
}) async {
  final l10n = AppLocalizations.of(context);
  // The row may be gone by the time the action ends; the messenger is not.
  final messenger = ScaffoldMessenger.of(context);
  final question = switch (action) {
    FriendAction.remove => (
      l10n.friendRemoveTitle,
      l10n.friendRemoveBody(name),
      l10n.friendRemove,
    ),
    FriendAction.block => (
      l10n.userBlockTitle,
      l10n.userBlockBody(name),
      l10n.userBlock,
    ),
    _ => null,
  };
  if (question case (final title, final body, final label)) {
    final confirmed = await confirmDestructive(
      context,
      title: title,
      body: body,
      action: label,
    );
    if (!confirmed || !context.mounted) return;
  }
  // Read only now: without a listener it would not outlive the dialog.
  final outcome = await ref
      .read(friendActionControllerProvider(uid).notifier)
      .perform(action);
  final failure = outcome.failure;
  if (!outcome.done && failure == null) return;
  final message = failure != null
      ? failureMessage(l10n, failure)
      : switch (action) {
          FriendAction.add => l10n.friendSnackSent,
          FriendAction.withdraw => l10n.friendSnackWithdrawn,
          FriendAction.accept => l10n.friendSnackAccepted,
          FriendAction.decline => l10n.friendSnackDeclined,
          FriendAction.remove => l10n.friendSnackRemoved,
          FriendAction.block => l10n.friendSnackBlocked,
          FriendAction.unblock => l10n.friendSnackUnblocked,
        };
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// The main button(s) for a relation (modules/profile-friends §6).
class FriendActionButtons extends ConsumerWidget {
  const new({
    required this.uid,
    required this.name,
    required this.relation,
    super.key,
  });

  final String uid;
  final String name;
  final FriendRelation relation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(friendActionControllerProvider(uid)).isLoading;
    final allowed = allowedActions(relation);

    final buttons = [
      for (final (action, label, primary) in [
        (FriendAction.add, l10n.friendAdd, true),
        (FriendAction.accept, l10n.friendAccept, true),
        (FriendAction.decline, l10n.friendDecline, false),
        (FriendAction.withdraw, l10n.friendWithdraw, false),
        (FriendAction.unblock, l10n.userUnblock, false),
      ])
        if (allowed.contains(action))
          (primary ? FilledButton.new : OutlinedButton.new)(
            key: Key('friend-${action.name}-$uid'),
            onPressed: busy
                ? null
                : () => runFriendAction(
                    context,
                    ref,
                    action,
                    uid: uid,
                    name: name,
                  ),
            child: Text(label),
          ),
      if (relation == FriendRelation.friends)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            Flexible(child: Text(l10n.friendAlready)),
          ],
        ),
      // D5: does not say that the request was declined.
      if (relation == FriendRelation.declinedByThem)
        FilledButton(
          key: Key('friend-unavailable-$uid'),
          onPressed: null,
          child: Text(l10n.friendRequestUnavailable),
        ),
    ];
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...buttons,
        if (busy)
          const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }
}

/// The remaining actions: remove, block and report.
class FriendMenuButton extends ConsumerWidget {
  const new({
    required this.uid,
    required this.name,
    required this.relation,
    super.key,
  });

  final String uid;
  final String name;
  final FriendRelation relation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final allowed = allowedActions(relation);
    return PopupMenuButton<FriendAction?>(
      key: Key('friend-menu-$uid'),
      tooltip: l10n.userMenu,
      itemBuilder: (_) => [
        for (final (action, label) in [
          (FriendAction.remove, l10n.friendRemove),
          (FriendAction.block, l10n.userBlock),
        ])
          if (allowed.contains(action))
            PopupMenuItem(
              key: Key('menu-${action.name}'),
              onTap: () =>
                  runFriendAction(context, ref, action, uid: uid, name: name),
              child: Text(label),
            ),
        PopupMenuItem(
          key: const Key('menu-report'),
          onTap: () => showReportUserDialog(context, uid),
          child: Text(l10n.userReport),
        ),
      ],
    );
  }
}
