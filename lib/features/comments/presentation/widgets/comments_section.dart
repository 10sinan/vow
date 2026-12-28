import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/confirm_dialog.dart';
import 'package:vow/core/widgets/delayed_loading.dart';
import 'package:vow/core/widgets/skeleton.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/reactions.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';
import 'package:vow/features/comments/domain/repositories/comment_repository.dart';
import 'package:vow/features/comments/domain/services/comment_rules.dart';
import 'package:vow/features/comments/presentation/providers/comments_providers.dart';
import 'package:vow/features/reports/domain/entities/report.dart';
import 'package:vow/features/reports/presentation/widgets/report_dialog.dart';

/// Reactions and comments at the end of S13. Loads and fails by itself; the
/// check-in above does not wait for it.
class CommentsSection extends ConsumerStatefulWidget {
  const new({required this.checkIn, required this.challenge, super.key});

  static const pageSize = 30;

  final CheckIn checkIn;
  final Challenge challenge;

  @override
  ConsumerState<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends ConsumerState<CommentsSection>
    with AutomaticKeepAliveClientMixin {
  final _text = TextEditingController();
  final _focus = FocusNode();
  int _limit = CommentsSection.pageSize;

  /// Stays while a longer list loads.
  CommentPage? _shown;

  /// Part of a list that drops what is scrolled away, and with it a comment
  /// that is being written.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final sent = await ref
        .read(commentSenderProvider(widget.checkIn.id).notifier)
        .send(widget.checkIn, _text.text);
    if (mounted && (sent?.isSuccess ?? false)) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final (c, challenge) = (widget.checkIn, widget.challenge);
    final me = ref.watch(activeUidProvider) ?? '';
    final page = ref.watch(commentsProvider(c.challengeId, c.id, _limit));
    final shown = page.value ?? _shown;
    if (page.hasValue) _shown = page.value;
    final isOpen = canComment(challenge, me: me);
    return Column(
      key: const Key('comments'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        ReactionBar(checkIn: c, challenge: challenge),
        SectionHeader(l10n.commentsTitle),
        if (isOpen)
          _Composer(
            checkInId: c.id,
            text: _text,
            focus: _focus,
            onSend: () => unawaited(_send()),
          )
        else
          Text(l10n.commentsClosed),
        const SizedBox(height: AppSpacing.xs),
        if (shown != null) ...[
          for (final comment in shown.items)
            _CommentTile(
              key: Key('comment-${comment.id}'),
              comment: comment,
              checkIn: c,
              challenge: challenge,
              isShown: _isShown,
            ),
          if (shown.items.isEmpty)
            if (isOpen)
              TextButton(
                key: const Key('comments-empty'),
                onPressed: _focus.requestFocus,
                child: Text(l10n.commentsEmpty),
              )
            else
              Text(l10n.commentsNone),
        ],
        if (page.isLoading && !page.hasValue)
          const DelayedLoading(child: _CommentsSkeleton())
        else if (page.hasError && !page.hasValue)
          InlineError(
            message: failureMessage(l10n, page.error!),
            onRetry: () => ref.invalidate(
              commentsOfProvider(me, c.challengeId, c.id, _limit),
            ),
          )
        else if (shown?.hasMore ?? false)
          TextButton(
            key: const Key('comments-older'),
            onPressed: () => setState(() => _limit += CommentsSection.pageSize),
            child: Text(l10n.commentsOlder),
          ),
      ],
    );
  }

  bool _isShown(String id) => _shown?.items.any((c) => c.id == id) ?? false;
}

class _CommentsSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Column(
    spacing: AppSpacing.xs,
    children: [Skeleton(height: 48), Skeleton(height: 48)],
  );
}

class _Composer extends ConsumerWidget {
  const new({
    required this.checkInId,
    required this.text,
    required this.focus,
    required this.onSend,
  });

  final String checkInId;
  final TextEditingController text;
  final FocusNode focus;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sending = ref.watch(commentSenderProvider(checkInId));
    final error = sending.isLoading ? null : sending.error;
    return ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) {
        final length = CommentText.normalize(value.text).length;
        final isTooLong = length > CommentText.maxLength;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            Expanded(
              child: TextField(
                key: const Key('comment-text'),
                controller: text,
                focusNode: focus,
                enabled: !sending.isLoading,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.commentHint,
                  // Counted like the server does, which is not by character.
                  counterText: '$length/${CommentText.maxLength}',
                  errorText: isTooLong
                      ? l10n.textTooLong(CommentText.maxLength)
                      : error == null
                      ? null
                      : failureMessage(l10n, error),
                  errorMaxLines: 5,
                ),
              ),
            ),
            IconButton.filled(
              key: const Key('comment-send'),
              tooltip: l10n.commentSend,
              onPressed: sending.isLoading || !CommentText.isValid(value.text)
                  ? null
                  : onSend,
              icon: sending.isLoading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
            ),
          ],
        );
      },
    );
  }
}

class _CommentTile extends ConsumerWidget {
  const new({
    required this.comment,
    required this.checkIn,
    required this.challenge,
    required this.isShown,
    super.key,
  });

  final Comment comment;
  final CheckIn checkIn;
  final Challenge challenge;

  /// Whether a comment is still in the list.
  final bool Function(String id) isShown;

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref, {
    required bool isHiding,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // The comment, and this tile with it, may disappear at any moment.
    final remover = ref.read(commentRemoverProvider(checkIn.id).notifier);
    final confirmed = await confirmDestructive(
      context,
      title: isHiding ? l10n.commentHide : l10n.commentDelete,
      body: isHiding ? l10n.commentHideBody : l10n.commentDeleteBody,
      action: isHiding ? l10n.commentHideAction : l10n.delete,
    );
    if (!confirmed || !messenger.mounted) return;
    final result = await (isHiding
        ? remover.hide(comment)
        : remover.delete(comment));
    if (result case Err(:final failure) when messenger.mounted) {
      // Somebody else was faster, and the comment is gone as intended (§11).
      if (failure is ConflictFailure && !isShown(comment.id)) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = ref.watch(activeUidProvider) ?? '';
    // The removal goes on while the question is closing.
    final isBusy = ref.watch(commentRemoverProvider(checkIn.id)).isLoading;
    final author =
        ref
            .watch(participantsProvider(checkIn.challengeId))
            .value
            ?.where((p) => p.userId == comment.authorId)
            .firstOrNull
            ?.person ??
        comment.author;
    final name = author.isDeleted ? l10n.deletedUser : author.displayName;
    final at = comment.createdAt;
    final actions = commentActions(comment, challenge, me: me);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          ExcludeSemantics(
            child: UserAvatar(
              name: author.displayName,
              photoUrl: author.photoUrl,
              radius: 18,
            ),
          ),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    comment.authorId == me ? l10n.youLabel(name) : name,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(comment.text),
                  if (at != null)
                    Text(
                      ChallengeFormat.of(context).start(
                        at,
                        challenge.settings.timezone,
                        ref.watch(deviceTimezoneProvider).value,
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
          if (actions.isNotEmpty)
            PopupMenuButton<void>(
              key: Key('comment-menu-${comment.id}'),
              tooltip: l10n.commentMenu(name),
              enabled: !isBusy,
              itemBuilder: (_) => [
                if (actions.contains(CommentAction.delete))
                  PopupMenuItem(
                    key: const Key('comment-delete'),
                    onTap: () =>
                        unawaited(_remove(context, ref, isHiding: false)),
                    child: Text(l10n.commentDelete),
                  ),
                if (actions.contains(CommentAction.hide))
                  PopupMenuItem(
                    key: const Key('comment-hide'),
                    onTap: () =>
                        unawaited(_remove(context, ref, isHiding: true)),
                    child: Text(l10n.commentHide),
                  ),
                if (actions.contains(CommentAction.report))
                  PopupMenuItem(
                    key: const Key('comment-report'),
                    onTap: () => unawaited(
                      showReportDialog(
                        context,
                        ScaffoldMessenger.of(context),
                        ReportTargetType.comment,
                        comment.id,
                      ),
                    ),
                    child: Text(l10n.commentReport),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
