import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/comments/domain/entities/comment.dart';

part 'comment_dto.freezed.dart';
part 'comment_dto.g.dart';

/// Firestore shape of `comments/{id}` (docs/04 §3.11).
@freezed
abstract class CommentDto with _$CommentDto {
  const factory({
    required String id,
    required String authorId,
    required String text,
    @Default(CommentAuthorDto()) CommentAuthorDto authorSnapshot,
    @TimestampConverter() DateTime? createdAt,
  }) = _CommentDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$CommentDtoFromJson(json);

  Comment toDomain() => Comment(
    id: id,
    authorId: authorId,
    text: text,
    author: PersonSnapshot(
      username: authorSnapshot.username,
      displayName: authorSnapshot.displayName,
      photoUrl: authorSnapshot.photoUrl,
    ),
    createdAt: createdAt,
  );
}

@freezed
abstract class CommentAuthorDto with _$CommentAuthorDto {
  const factory({
    String? username,
    @Default('') String displayName,
    String? photoUrl,
  }) = _CommentAuthorDto;

  factory fromJson(Map<String, dynamic> json) =>
      _$CommentAuthorDtoFromJson(json);
}
