import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

/// [at] on the clock of the phone.
String localTime(BuildContext context, WidgetRef ref, DateTime at) =>
    ChallengeFormat.of(context)
        .start(at, ref.watch(deviceTimezoneProvider).value ?? 'UTC', null);

String targetLabel(AppLocalizations l10n, ReportTargetType type) =>
    switch (type) {
      ReportTargetType.user => l10n.adminTargetUser,
      ReportTargetType.checkin => l10n.adminTargetCheckIn,
      ReportTargetType.comment => l10n.adminTargetComment,
    };

IconData targetIcon(ReportTargetType type) => switch (type) {
  ReportTargetType.user => Icons.person_rounded,
  ReportTargetType.checkin => Icons.photo_rounded,
  ReportTargetType.comment => Icons.mode_comment_rounded,
};

/// State and role of an account.
String accountState(BuildContext context, WidgetRef ref, AppUser user) {
  final l10n = AppLocalizations.of(context);
  final until = user.suspendedUntil;
  return [
    switch (user.status) {
      UserStatus.active => l10n.adminStatusActive,
      UserStatus.suspended =>
        until == null
            ? l10n.adminStatusSuspended
            : l10n.adminStatusSuspendedUntil(localTime(context, ref, until)),
      UserStatus.banned => l10n.adminStatusBanned,
    },
    if (user.globalRole == GlobalRole.admin) l10n.adminRole,
  ].join(' · ');
}

/// The choice for [action] in the decision form.
String contentLabel(
  AppLocalizations l10n,
  ReportTargetType type,
  ContentAction action,
) => switch ((action, type)) {
  (ContentAction.none, _) => l10n.adminKeepContent,
  (ContentAction.restore, _) => l10n.adminRestoreComment,
  (_, ReportTargetType.user) => l10n.adminCleanProfile,
  (_, ReportTargetType.checkin) => l10n.adminRemoveCheckIn,
  (_, ReportTargetType.comment) => l10n.adminRemoveComment,
};

String accountLabel(AppLocalizations l10n, AccountAction action) =>
    switch (action) {
      AccountAction.none => l10n.adminLeaveAccount,
      AccountAction.warn => l10n.adminWarn,
      AccountAction.suspend => l10n.adminSuspend,
      AccountAction.ban => l10n.adminBan,
      AccountAction.reinstate => l10n.adminReinstate,
      AccountAction.grantAdmin => l10n.adminGrant,
      AccountAction.revokeAdmin => l10n.adminRevoke,
    };

/// What carrying out [decision] leads to; empty if nothing needs to be asked.
String consequences(
  AppLocalizations l10n,
  ReportTargetType type,
  ModerationDecision decision,
) => [
  if (decision.content == ContentAction.remove)
    switch (type) {
      ReportTargetType.user => l10n.adminConfirmCleanProfile,
      ReportTargetType.checkin => l10n.adminConfirmRemoveCheckIn,
      ReportTargetType.comment => l10n.adminConfirmRemoveComment,
    },
  ?switch (decision.account) {
    AccountAction.suspend => l10n.adminConfirmSuspend(decision.length.days),
    AccountAction.ban => l10n.adminConfirmBan,
    AccountAction.reinstate => l10n.adminConfirmReinstate,
    _ => null,
  },
].join('\n\n');

/// What was done, for the history of an account.
String actionText(AppLocalizations l10n, ModerationAction action) {
  final parts = [
    ?switch ((action.content, action.targetType)) {
      (ContentAction.none, _) => null,
      (ContentAction.restore, _) => l10n.adminDidRestoreComment,
      (_, ReportTargetType.user) => l10n.adminDidCleanProfile,
      (_, ReportTargetType.checkin) => l10n.adminDidRemoveCheckIn,
      (_, ReportTargetType.comment) => l10n.adminDidRemoveComment,
    },
    ?switch (action.account) {
      AccountAction.none => null,
      AccountAction.warn => l10n.adminDidWarn,
      AccountAction.suspend => l10n.adminDidSuspend(action.days ?? 1),
      AccountAction.ban => l10n.adminDidBan,
      AccountAction.reinstate => l10n.adminDidReinstate,
      AccountAction.grantAdmin => l10n.adminDidGrant,
      AccountAction.revokeAdmin => l10n.adminDidRevoke,
    },
  ];
  return parts.isEmpty ? l10n.adminDidDismiss : parts.join(' · ');
}
