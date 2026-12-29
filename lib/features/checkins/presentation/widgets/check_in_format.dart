import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/app/theme/status_colors.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/checkins/domain/services/check_in_rules.dart';

/// Two units at most, and never zero while something is left.
String durationText(AppLocalizations l10n, Duration left) {
  final minutes = (left.inSeconds / Duration.secondsPerMinute).ceil();
  final (days, rest) = (
    minutes ~/ Duration.minutesPerDay,
    minutes % Duration.minutesPerDay,
  );
  final hours = rest ~/ Duration.minutesPerHour;
  return days > 0
      ? l10n.durationDays(days, hours)
      : hours > 0
      ? l10n.durationHours(hours, rest % Duration.minutesPerHour)
      : l10n.durationMinutes(rest < 1 ? 1 : rest);
}

/// The name of [uid] as the challenge knows it; empty while it loads.
String memberName(
  AppLocalizations l10n,
  List<ChallengeParticipant>? participants,
  String uid,
) {
  if (participants == null) return '';
  final person = participants.where((p) => p.userId == uid).firstOrNull?.person;
  return person == null
      ? l10n.userUnavailable
      : person.isDeleted
      ? l10n.deletedUser
      : person.displayName;
}

typedef StatusLook = ({IconData icon, Color color, String label});

StatusColors statusColorsOf(BuildContext context) =>
    Theme.of(context).extension<StatusColors>() ?? StatusColors.light;

StatusLook statusLook(
  BuildContext context,
  CheckInStatus status, {
  bool isOverdue = false,
}) {
  final l10n = AppLocalizations.of(context);
  final colors = statusColorsOf(context);
  if (status.isOpen && isOverdue) {
    return (
      icon: Icons.hourglass_bottom_rounded,
      color: colors.pending,
      label: l10n.checkInSettling,
    );
  }
  return switch (status) {
    CheckInStatus.pendingReview => (
      icon: Icons.hourglass_top_rounded,
      color: colors.pending,
      label: l10n.checkInStatusInReview,
    ),
    CheckInStatus.needsMoreProof => (
      icon: Icons.add_a_photo_rounded,
      color: colors.pending,
      label: l10n.checkInStatusMoreProof,
    ),
    CheckInStatus.approved => (
      icon: Icons.check_circle_rounded,
      color: colors.approved,
      label: l10n.checkInStatusApproved,
    ),
    CheckInStatus.autoApproved => (
      icon: Icons.check_circle_outline_rounded,
      color: colors.approved,
      label: l10n.checkInStatusAutoApproved,
    ),
    CheckInStatus.rejected => (
      icon: Icons.cancel_rounded,
      color: colors.rejected,
      label: l10n.checkInStatusRejected,
    ),
    CheckInStatus.appealed => (
      icon: Icons.balance_rounded,
      color: colors.pending,
      label: l10n.checkInStatusAppealed,
    ),
    CheckInStatus.missed => (
      icon: Icons.event_busy_rounded,
      color: colors.missed,
      label: l10n.checkInStatusMissed,
    ),
  };
}

StatusLook dayLook(BuildContext context, DayState state) {
  final l10n = AppLocalizations.of(context);
  final colors = statusColorsOf(context);
  final scheme = Theme.of(context).colorScheme;
  return switch (state) {
    DayState.upcoming => (
      icon: Icons.circle_outlined,
      color: scheme.outline,
      label: l10n.dayUpcoming,
    ),
    DayState.today => (
      icon: Icons.today_rounded,
      color: scheme.primary,
      label: l10n.dayToday,
    ),
    DayState.inReview => (
      icon: Icons.hourglass_top_rounded,
      color: colors.pending,
      label: l10n.dayInReview,
    ),
    DayState.approved => (
      icon: Icons.check_circle_rounded,
      color: colors.approved,
      label: l10n.dayApproved,
    ),
    DayState.rejected => (
      icon: Icons.cancel_rounded,
      color: colors.rejected,
      label: l10n.checkInStatusRejected,
    ),
    DayState.missed => (
      icon: Icons.event_busy_rounded,
      color: colors.missed,
      label: l10n.checkInStatusMissed,
    ),
    DayState.none => (
      icon: Icons.remove_rounded,
      color: colors.missed,
      label: l10n.checkInStatusNone,
    ),
  };
}

String decisionLabel(AppLocalizations l10n, ReviewDecision decision) =>
    switch (decision) {
      ReviewDecision.approve => l10n.decisionApprove,
      ReviewDecision.reject => l10n.decisionReject,
      ReviewDecision.requestMoreProof => l10n.decisionMoreProof,
      ReviewDecision.appeal => l10n.decisionAppeal,
      ReviewDecision.appealApprove => l10n.decisionAppealApprove,
      ReviewDecision.appealReject => l10n.decisionAppealReject,
      ReviewDecision.autoApprove => l10n.decisionAutoApprove,
      ReviewDecision.autoReject => l10n.decisionAutoReject,
      ReviewDecision.remove => l10n.decisionRemove,
    };

/// Icon and label: colour alone never carries the meaning (docs/05 §1.3).
class StatusRow extends StatelessWidget {
  const new(this.look, {super.key});

  final StatusLook look;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.xxs,
    children: [
      Icon(look.icon, size: 18, color: look.color),
      Flexible(
        child: Text(look.label, style: Theme.of(context).textTheme.labelLarge),
      ),
    ],
  );
}

/// Why something small on a screen could not be loaded, with a retry.
class InlineError extends StatelessWidget {
  const new({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: Text(AppLocalizations.of(context).retry),
      ),
    ],
  );
}
