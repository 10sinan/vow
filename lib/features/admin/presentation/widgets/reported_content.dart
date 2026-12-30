import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/admin/domain/services/moderation_rules.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';
import 'package:vow/features/admin/presentation/widgets/concealed.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/proof_photos.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';

/// What was reported at [reportedAt], as it is now (BR-08, BR-09).
class ReportedContent extends StatelessWidget {
  const new({required this.target, required this.reportedAt, super.key});

  final ReportTarget target;
  final DateTime reportedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (target) {
      GoneTarget() => Text(l10n.adminContentGone),
      UserTarget(:final user) => _Profile(user),
      CommentTarget(:final comment) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(comment.text),
          if (comment.status != CommentStatus.visible)
            _Notice(
              comment.status == CommentStatus.hidden
                  ? l10n.adminCommentHidden
                  : l10n.adminCommentDeleted,
            ),
        ],
      ),
      CheckInTarget(:final checkIn) => _CheckIn(checkIn, reportedAt),
    };
  }
}

class _Notice extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.xs,
    children: [
      const Icon(Icons.info_outline_rounded),
      Expanded(child: Text(text)),
    ],
  );
}

class _Profile extends StatelessWidget {
  const new(this.user);

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final avatar = UserAvatar(
      name: user.displayName,
      photoUrl: user.photoUrl,
      radius: 64,
    );
    final bio = user.bio;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        if (user.photoUrl case final url?)
          // As wide as the screen: the hint does not fit on the photo alone
          // with large text.
          Concealed(
            key: ValueKey(url),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: avatar,
            ),
          ),
        Text(user.displayName, style: Theme.of(context).textTheme.titleMedium),
        if (bio != null) Text(bio),
      ],
    );
  }
}

class _CheckIn extends ConsumerWidget {
  const new(this.checkIn, this.reportedAt);

  final CheckIn checkIn;
  final DateTime reportedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = checkIn;
    final day = ChallengeFormat.of(context).day(c.day);
    final name =
        ref.watch(userProfileProvider(c.userId)).value?.displayName ??
        l10n.userUnavailable;
    final times = ref.watch(photoTimesProvider(c.challengeId, c.id));
    final hasPhotos = c.mediaIds.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Text(day, style: Theme.of(context).textTheme.titleMedium),
        StatusRow(statusLook(context, c.status)),
        if (times.value case final at?
            when photosChangedSince(c, at, reportedAt))
          _Notice(l10n.adminPhotoChanged)
        else if (hasPhotos && times.hasError && !times.isLoading)
          // Not known whether these are the photos that were reported.
          InlineError(
            message: failureMessage(l10n, times.error!),
            onRetry: () =>
                ref.invalidate(photoTimesProvider(c.challengeId, c.id)),
          ),
        for (final (i, id) in c.mediaIds.indexed)
          _photo(
            context,
            id,
            l10n.photoLabel(name, day, i + 1, c.mediaIds.length),
          ),
        if (!hasPhotos && c.note == null) Text(l10n.adminContentEmpty),
        if (c.note case final note?) ...[
          SectionHeader(l10n.checkInNote),
          Text(note),
        ],
        if (c.appealReason case final reason?) ...[
          SectionHeader(l10n.checkInAppealReason),
          Text(reason),
        ],
      ],
    );
  }

  Widget _photo(BuildContext context, String id, String label) {
    final path = checkIn.photoPath(id);
    return Concealed(
      key: Key('reported-$id'),
      child: SizedBox(
        height: 280,
        child: Semantics(
          button: true,
          label: label,
          onTapHint: AppLocalizations.of(context).photoEnlarge,
          child: GestureDetector(
            key: Key('photo-$id'),
            onTap: () => unawaited(showProofPhoto(context, path, label)),
            child: ProofImage(path, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
