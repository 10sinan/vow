import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/checkins/domain/entities/check_in.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

part 'report.freezed.dart';

/// `reports/{id}` (docs/04 §3.16), without who sent it: nothing depends on it.
@freezed
abstract class Report with _$Report {
  const factory({
    required String id,
    required ReportTargetType targetType,

    /// Whoever reports writes it, so it may be anything.
    required String targetId,
    required String reason,
    required bool isOpen,
    required DateTime createdAt,
  }) = _Report;
}

enum CommentStatus {
  visible,
  hidden,
  deleted;

  /// Unknown values allow nothing.
  static CommentStatus parse(String? wire) =>
      values.asNameMap()[wire] ?? deleted;
}

/// A comment as admins see it: also when it is hidden or deleted (BR-08).
@freezed
abstract class ModeratedComment with _$ModeratedComment {
  const factory({
    required String id,
    required String authorId,
    required String text,
    required CommentStatus status,
    required DateTime createdAt,

    /// When the check-in above it was created; `null` if that is gone. Only
    /// known for a hidden comment, which it may keep from coming back (BR-12).
    DateTime? checkInCreatedAt,
  }) = _ModeratedComment;
}

/// What was reported, as it is now.
sealed class ReportTarget {
  const new();

  /// Whose it is; `null` if that is not known any more.
  String? get subjectId;
}

final class UserTarget extends ReportTarget {
  const new(this.user);

  final AppUser user;

  @override
  String get subjectId => user.uid;
}

final class CheckInTarget extends ReportTarget {
  const new(this.checkIn);

  final CheckIn checkIn;

  @override
  String get subjectId => checkIn.userId;
}

final class CommentTarget extends ReportTarget {
  const new(this.comment);

  final ModeratedComment comment;

  @override
  String get subjectId => comment.authorId;
}

/// Deleted, or never there. The report can still be closed (BR-08).
final class GoneTarget extends ReportTarget {
  const new([this.subjectId]);

  @override
  final String? subjectId;
}
