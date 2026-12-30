import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

part 'moderation.freezed.dart';

/// What happens to the content (modules/admin BR-12–BR-14). Removing a profile
/// means cleaning it.
enum ContentAction {
  none,
  remove,
  restore;

  static ContentAction parse(String? wire) => values.asNameMap()[wire] ?? none;
}

/// What happens to the account (BR-15).
enum AccountAction {
  none('none'),
  warn('warn'),
  suspend('suspend'),
  ban('ban'),
  reinstate('reinstate'),

  /// Only in the log: the role has a Function of its own (BR-02).
  grantAdmin('grant_admin'),
  revokeAdmin('revoke_admin');

  new(this.wire);

  final String wire;

  static AccountAction parse(String? wire) =>
      values.where((a) => a.wire == wire).firstOrNull ?? none;
}

/// BR-15.
enum SuspensionLength {
  day(1),
  week(7),
  month(30);

  new(this.days);

  final int days;
}

/// Counted in UTF-16 units and trimmed, like the server does (BR-06).
abstract final class ModerationReason {
  static const minLength = 10;
  static const maxLength = 500;

  static bool isValid(String input) {
    final length = input.trim().length;
    return length >= minLength && length <= maxLength;
  }
}

/// What an admin chose, and why.
@freezed
abstract class ModerationDecision with _$ModerationDecision {
  const factory({
    @Default(ContentAction.none) ContentAction content,
    @Default(AccountAction.none) AccountAction account,

    /// Only counts for a suspension.
    @Default(SuspensionLength.day) SuspensionLength length,
    @Default('') String reason,
  }) = _ModerationDecision;

  const new _();

  /// The report is only closed, as unfounded.
  bool get doesNothing =>
      content == ContentAction.none && account == AccountAction.none;

  bool get isValid => doesNothing || ModerationReason.isValid(reason);

  /// §9.
  bool get needsConfirmation =>
      content == ContentAction.remove ||
      account == AccountAction.suspend ||
      account == AccountAction.ban ||
      account == AccountAction.reinstate;
}

/// One call of the `moderate` Function.
@freezed
abstract class ModerationRequest with _$ModerationRequest {
  const factory({
    /// Repeating the call under the same ID does nothing twice (§8.4).
    required String actionId,
    required ReportTargetType targetType,
    required String targetId,
    required ModerationDecision decision,

    /// The content the admin saw; needed to remove a check-in (BR-09).
    String? revision,

    /// The latest report the admin saw (BR-07); `null` without a report.
    DateTime? reportsUntil,
  }) = _ModerationRequest;
}

/// One entry of `moderationActions` (BR-21).
@freezed
abstract class ModerationAction with _$ModerationAction {
  const factory({
    required String id,
    required ReportTargetType targetType,
    required ContentAction content,
    required AccountAction account,
    required DateTime createdAt,
    int? days,
    String? reason,
  }) = _ModerationAction;
}
