import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/reports/domain/entities/report.dart';
import 'package:vow/features/reports/presentation/widgets/report_dialog.dart';

/// Runs friend actions for a widget that may disappear meanwhile.
///
/// Rows come and go with the live list, even while their menu or a dialog is
/// open. What the user has confirmed must still happen, so everything needed is
/// captured up front instead of being looked up through the row.
class FriendActionRunner {
  factory of(BuildContext context) => FriendActionRunner._(
    AppLocalizations.of(context),
    ScaffoldMessenger.of(context),
    ProviderScope.containerOf(context, listen: false),
    Navigator.of(context, rootNavigator: true),
  );

  const new _(this._l10n, this._messenger, this._container, this._navigator);

  final AppLocalizations _l10n;
  final ScaffoldMessengerState _messenger;
  final ProviderContainer _container;
  final NavigatorState _navigator;

  /// Asks for confirmation where needed, runs [action], reports the outcome.
  Future<void> run(
    FriendAction action, {
    required String uid,
    required String name,
  }) async {
    final question = switch (action) {
      FriendAction.remove => (
        _l10n.friendRemoveTitle,
        _l10n.friendRemoveBody(name),
        _l10n.friendRemove,
      ),
      FriendAction.block => (
        _l10n.userBlockTitle,
        _l10n.userBlockBody(name),
        _l10n.userBlock,
      ),
      _ => null,
    };
    if (question case (final title, final body, final label)) {
      if (!_navigator.mounted) return;
      final confirmed = await confirmDestructive(
        _navigator.context,
        title: title,
        body: body,
        action: label,
      );
      if (!confirmed) return;
    }
    // Read only now: without a listener it would not outlive the dialog.
    final outcome = await _container
        .read(friendActionControllerProvider(uid).notifier)
        .perform(action);
    final failure = outcome.failure;
    if (!outcome.done && failure == null) return;
    final message = failure != null
        ? failureMessage(_l10n, failure)
        : switch (action) {
            FriendAction.add => _l10n.friendSnackSent,
            FriendAction.withdraw => _l10n.friendSnackWithdrawn,
            FriendAction.accept => _l10n.friendSnackAccepted,
            FriendAction.decline => _l10n.friendSnackDeclined,
            FriendAction.remove => _l10n.friendSnackRemoved,
            FriendAction.block => _l10n.friendSnackBlocked,
            FriendAction.unblock => _l10n.friendSnackUnblocked,
          };
    if (!_messenger.mounted) return;
    _messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> report(String uid) async {
    if (!_navigator.mounted) return;
    await showReportDialog(
      _navigator.context,
      _messenger,
      ReportTargetType.user,
      uid,
    );
  }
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
                : () =>
                      FriendActionRunner.of(context)
                          .run(action, uid: uid, name: name),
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
      itemBuilder: (_) {
        final actions = FriendActionRunner.of(context);
        return [
          for (final (action, label) in [
            (FriendAction.remove, l10n.friendRemove),
            (FriendAction.block, l10n.userBlock),
          ])
            if (allowed.contains(action))
              PopupMenuItem(
                key: Key('menu-${action.name}'),
                onTap: () => actions.run(action, uid: uid, name: name),
                child: Text(label),
              ),
          PopupMenuItem(
            key: const Key('menu-report'),
            onTap: () => actions.report(uid),
            child: Text(l10n.userReport),
          ),
        ];
      },
    );
  }
}
