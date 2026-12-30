import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/ticket_colors.dart';
import 'package:vow/core/time/minute_clock.dart';
import 'package:vow/core/widgets/ticket.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/challenges/presentation/providers/challenges_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/presentation/widgets/check_in_format.dart';
import 'package:vow/features/checkins/presentation/widgets/proof_photos.dart';
import 'package:vow/features/checkins/presentation/widgets/reactions.dart';

/// One check-in in a list, with its first photo at the left like a stub.
class CheckInTile extends ConsumerWidget {
  const new({
    required this.checkIn,
    required this.onTap,
    this.title,
    this.showsTimeLeft = false,
    this.isActive = true,
    this.showsFeedback = false,
    super.key,
  });

  final CheckIn checkIn;
  final VoidCallback onTap;

  /// Instead of the name of the player.
  final String? title;
  final bool showsTimeLeft;

  /// Whether the challenge is: nothing is settled while it is frozen (§11).
  final bool isActive;

  /// Whether reactions and comments are counted; not where the moderator
  /// decides (modules/badges-comments §8.3).
  final bool showsFeedback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = checkIn;
    final participants = this.title == null
        ? ref.watch(participantsProvider(c.challengeId)).value
        : null;
    final title = this.title ?? memberName(l10n, participants, c.userId);
    final person = participants
        ?.where((p) => p.userId == c.userId)
        .firstOrNull
        ?.person;
    final colors = TicketColors.of(context);
    final now = ref.watch(minuteClockProvider);
    final isOverdue = c.isOverdue(now);
    final deadline = c.deadline;
    final note = c.note;
    final look = statusLook(
      context,
      c.status,
      isOverdue: isOverdue && isActive,
    );
    final photo = c.mediaIds.firstOrNull;
    final photoWidth = hasLargeText(context) ? 76.0 : 112.0;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // The text says how high it is, the photo fills the left side.
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: photoWidth,
              child: ColoredBox(
                color: colors.secondPaper,
                child: photo == null
                    // Nothing was handed in.
                    ? Icon(look.icon, size: 36, color: look.color)
                    : ProofImage(c.photoPath(photo), isSmall: true),
              ),
            ),
            Container(
              constraints: const BoxConstraints(minHeight: 124),
              margin: EdgeInsets.only(left: photoWidth),
              foregroundDecoration: _Perforation(colors.paper),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xxs,
                children: [
                  Row(
                    spacing: 7,
                    children: [
                      if (person != null)
                        UserAvatar(
                          name: person.displayName,
                          photoUrl: person.photoUrl,
                          radius: 14,
                        ),
                      Expanded(
                        child: Text(title, style: theme.textTheme.titleMedium),
                      ),
                    ],
                  ),
                  Text(
                    [
                      ChallengeFormat.of(context).shortDay(c.day),
                      // A missed day never had any.
                      if (c.status != CheckInStatus.missed)
                        l10n.photoCount(c.mediaIds.length),
                    ].join(' · '),
                    style: TextStyle(color: colors.faded),
                  ),
                  if (note != null)
                    Text(note, maxLines: 2, overflow: TextOverflow.ellipsis),
                  StatusRow(look),
                  if (showsTimeLeft && deadline != null && !isOverdue)
                    Text(
                      l10n.timeLeft(
                        durationText(l10n, deadline.difference(now)),
                      ),
                    ),
                  if (showsFeedback) FeedbackCounts(c),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Holes along the left side, where the photo could be torn off.
class _Perforation extends Decoration {
  const new(this.color);

  final Color color;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _Holes(color);
}

class _Holes extends BoxPainter {
  new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final height = configuration.size!.height;
    final count = (height / 10).floor();
    final paint = Paint()..color = color;
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(
        offset + Offset(0, height * (i + 0.5) / count),
        2.5,
        paint,
      );
    }
  }
}
