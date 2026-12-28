import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';

part 'comment.freezed.dart';

/// A visible `comments/{id}` (docs/04 §3.11); others cannot be read.
@freezed
abstract class Comment with _$Comment {
  const factory({
    required String id,
    required String authorId,
    required String text,

    /// The author when they wrote it. Only for those without a record in the
    /// challenge (BR-09).
    @Default(PersonSnapshot()) PersonSnapshot author,
    DateTime? createdAt,
  }) = _Comment;
}

/// Text rules, counted in UTF-16 units like the Security Rules do (BR-01).
abstract final class CommentText {
  static const maxLength = 300;

  static String normalize(String input) => input.trim();

  static bool isValid(String input) {
    final length = normalize(input).length;
    return length >= 1 && length <= maxLength;
  }
}
