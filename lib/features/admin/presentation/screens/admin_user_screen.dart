import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/services/moderation_rules.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';
import 'package:vow/features/admin/presentation/providers/moderation_controller.dart';
import 'package:vow/features/admin/presentation/widgets/admin_format.dart';
import 'package:vow/features/admin/presentation/widgets/admin_user_tile.dart';
import 'package:vow/features/admin/presentation/widgets/async_section.dart';
import 'package:vow/features/admin/presentation/widgets/decision_form.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

/// S25: one account, what was done to it and what can be done.
class AdminUserScreen extends ConsumerWidget {
  const new({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(userProfileProvider(uid));
    final user = profile.value;
    return Scaffold(
      key: const Key('admin-user'),
      appBar: AppBar(title: Text(l10n.adminUsers)),
      body: user != null
          ? _User(user)
          : profile.hasValue
          ? AppEmptyView(
              icon: Icons.person_off_rounded,
              title: l10n.userNotFound,
            )
          : profile.isLoading
          ? const UserListSkeleton()
          : AppErrorView(
              message: failureMessage(l10n, profile.error!),
              onRetry: () => ref.invalidate(userProfileProvider(uid)),
            ),
    );
  }
}

class _User extends ConsumerStatefulWidget {
  const new(this.user);

  final AppUser user;

  @override
  ConsumerState<_User> createState() => _UserState();
}

class _UserState extends ConsumerState<_User> {
  /// Decisions carried out here; the form starts anew after each.
  int _done = 0;

  String get _uid => widget.user.uid;

  Future<void> _decide(ModerationDecision decision) async {
    final done = AppLocalizations.of(context).adminDone;
    final result = await ref
        .read(
          moderationControllerProvider(ReportTargetType.user, _uid).notifier,
        )
        .decide(decision);
    if (!mounted || result is! Success) return;
    setState(() => _done++);
    showSnack(context, done);
  }

  Future<void> _setAdmin({required bool isAdmin}) async {
    final l10n = AppLocalizations.of(context);
    final name = widget.user.displayName;
    final confirmed = await confirmDestructive(
      context,
      title: isAdmin ? l10n.adminGrant : l10n.adminRevoke,
      body: isAdmin ? l10n.adminGrantBody(name) : l10n.adminRevokeBody(name),
      action: isAdmin ? l10n.adminGrant : l10n.adminRevoke,
    );
    if (!confirmed || !mounted) return;
    final result = await ref
        .read(roleControllerProvider(_uid).notifier)
        .setAdmin(isAdmin: isAdmin);
    if (!mounted || result == null) return;
    showSnack(
      context,
      result.when(
        success: (_) => l10n.adminRoleChanged,
        failure: (f) => failureMessage(l10n, f),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = widget.user;
    final me = ref.watch(activeUidProvider) ?? '';
    final isMe = user.uid == me;
    final isAdmin = user.globalRole == GlobalRole.admin;
    final sent = ref.watch(
      moderationControllerProvider(ReportTargetType.user, _uid),
    );
    final isRoleBusy = ref.watch(roleControllerProvider(_uid)).isLoading;
    final content = contentActions(UserTarget(user));
    final account = accountActions(user, me: me);
    // Not a lazy list: the reason must survive scrolling.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminUserTile(user),
          if (user.bio case final bio?) Text(bio),
          SectionHeader(l10n.adminDecision),
          if (isMe)
            Text(l10n.adminOwnSubject)
          else ...[
            if (isAdmin) Text(l10n.adminSubjectIsAdmin),
            if (content.isNotEmpty || account.isNotEmpty || sent.isLoading)
              DecisionForm(
                key: ValueKey(_done),
                type: ReportTargetType.user,
                contentOptions: content,
                accountOptions: account,
                canClose: false,
                isBusy: sent.isLoading,
                failure: switch (sent.error) {
                  final Failure failure when !sent.isLoading => failure,
                  _ => null,
                },
                onSubmit: (decision) => unawaited(_decide(decision)),
              ),
            // Whoever is blocked or has no profile cannot become one (BR-02).
            if (isAdmin ||
                (user.isProfileComplete && !user.status.isBlocked)) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                key: const Key('set-role'),
                onPressed: isRoleBusy
                    ? null
                    : () => unawaited(_setAdmin(isAdmin: !isAdmin)),
                icon: isRoleBusy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.shield_rounded),
                label: Text(isAdmin ? l10n.adminRevoke : l10n.adminGrant),
              ),
            ],
          ],
          SectionHeader(l10n.adminHiddenComments),
          _HiddenComments(uid: _uid, canRestore: !isMe),
          SectionHeader(l10n.adminHistory),
          _History(uid: _uid),
        ],
      ),
    );
  }
}

/// Also those the moderator of a challenge hid: nobody reported them (BR-12).
class _HiddenComments extends ConsumerWidget {
  const new({required this.uid, required this.canRestore});

  final String uid;
  final bool canRestore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AsyncSection(
      value: ref.watch(hiddenCommentsProvider(uid)),
      onRetry: () => ref.invalidate(hiddenCommentsProvider(uid)),
      builder: (comments) => comments.isEmpty
          ? Text(l10n.adminNoHiddenComments)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final c in comments)
                  ListTile(
                    key: Key('hidden-${c.id}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(c.text),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(localTime(context, ref, c.createdAt)),
                        if (contentActions(CommentTarget(c)).isEmpty)
                          Text(l10n.adminCannotRestore)
                        else if (canRestore)
                          TextButton(
                            key: Key('restore-${c.id}'),
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => _RestoreDialog(c),
                            ),
                            child: Text(l10n.adminRestoreComment),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _RestoreDialog extends ConsumerWidget {
  const new(this.comment);

  final ModeratedComment comment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = moderationControllerProvider(
      ReportTargetType.comment,
      comment.id,
    );
    final sent = ref.watch(provider);
    Future<void> restore(ModerationDecision decision) async {
      final result = await ref.read(provider.notifier).decide(decision);
      if (!context.mounted || result is! Success) return;
      showSnack(context, l10n.adminDone);
      Navigator.of(context).pop();
    }

    return AlertDialog(
      key: const Key('restore-dialog'),
      scrollable: true,
      title: Text(l10n.adminRestoreComment),
      content: SizedBox(
        width: double.maxFinite,
        child: DecisionForm(
          type: ReportTargetType.comment,
          contentOptions: const [ContentAction.restore],
          accountOptions: const [],
          canClose: false,
          fixed: ContentAction.restore,
          isBusy: sent.isLoading,
          failure: switch (sent.error) {
            final Failure failure when !sent.isLoading => failure,
            _ => null,
          },
          onSubmit: (decision) => unawaited(restore(decision)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: sent.isLoading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

class _History extends ConsumerStatefulWidget {
  const new({required this.uid});

  final String uid;

  static const pageSize = 20;

  @override
  ConsumerState<_History> createState() => _HistoryState();
}

class _HistoryState extends ConsumerState<_History> {
  int _limit = _History.pageSize;

  /// Stays while a longer list loads.
  List<ModerationAction>? _shown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = moderationHistoryProvider(widget.uid, _limit);
    final history = ref.watch(provider);
    if (history.hasValue) _shown = history.value;
    final shown = _shown;
    return AsyncSection(
      value: shown != null && history.isLoading ? AsyncData(shown) : history,
      onRetry: () => ref.invalidate(provider),
      builder: (actions) => actions.isEmpty
          ? Text(l10n.adminNoHistory)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final a in actions)
                  ListTile(
                    key: Key('action-${a.id}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(actionText(l10n, a)),
                    subtitle: Text(
                      [
                        ?a.reason,
                        localTime(context, ref, a.createdAt),
                      ].join('\n'),
                    ),
                  ),
                if (actions.length >= _limit)
                  TextButton(
                    key: const Key('history-more'),
                    onPressed: () =>
                        setState(() => _limit += _History.pageSize),
                    child: Text(l10n.adminHistoryMore),
                  ),
              ],
            ),
    );
  }
}
