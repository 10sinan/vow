import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

part 'moderation_dtos.freezed.dart';
part 'moderation_dtos.g.dart';

ReportTargetType _targetType(String wire) =>
    ReportTargetType.values.asNameMap()[wire] ?? ReportTargetType.user;

/// The rules and the server always set one.
DateTime _time(DateTime? at) => at ?? DateTime.fromMillisecondsSinceEpoch(0);

/// Firestore shape of `reports/{id}` (docs/04 §3.16).
@freezed
abstract class ReportDto with _$ReportDto {
  const factory({
    required String id,
    required String targetType,
    required String targetId,
    @Default('') String reason,
    @Default('') String status,
    @TimestampConverter() DateTime? createdAt,
  }) = _ReportDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$ReportDtoFromJson(json);

  Report toDomain() => Report(
    id: id,
    targetType: _targetType(targetType),
    targetId: targetId,
    reason: reason,
    isOpen: status == 'open',
    createdAt: _time(createdAt),
  );
}

/// `comments/{id}` with what only admins look at.
@freezed
abstract class ModeratedCommentDto with _$ModeratedCommentDto {
  const factory({
    required String id,
    required String authorId,
    required String checkInId,
    @Default('') String text,
    String? status,
    @TimestampConverter() DateTime? createdAt,
  }) = _ModeratedCommentDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$ModeratedCommentDtoFromJson(json);

  ModeratedComment toDomain({DateTime? checkInCreatedAt}) => ModeratedComment(
    id: id,
    authorId: authorId,
    text: text,
    status: CommentStatus.parse(status),
    createdAt: _time(createdAt),
    checkInCreatedAt: checkInCreatedAt,
  );
}

/// `moderationActions/{id}` (modules/admin §5).
@freezed
abstract class ModerationActionDto with _$ModerationActionDto {
  const factory({
    required String id,
    @Default('') String targetType,
    String? content,
    String? account,
    int? days,
    String? reason,
    @TimestampConverter() DateTime? createdAt,
  }) = _ModerationActionDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$ModerationActionDtoFromJson(json);

  ModerationAction toDomain() => ModerationAction(
    id: id,
    targetType: _targetType(targetType),
    content: ContentAction.parse(content),
    account: AccountAction.parse(account),
    days: days,
    reason: reason,
    createdAt: _time(createdAt),
  );
}
