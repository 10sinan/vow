// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CommentDto _$CommentDtoFromJson(Map<String, dynamic> json) => _CommentDto(
  id: json['id'] as String,
  authorId: json['authorId'] as String,
  text: json['text'] as String,
  authorSnapshot: json['authorSnapshot'] == null
      ? const CommentAuthorDto()
      : CommentAuthorDto.fromJson(
          json['authorSnapshot'] as Map<String, dynamic>,
        ),
  createdAt: const TimestampConverter().fromJson(json['createdAt']),
);

Map<String, dynamic> _$CommentDtoToJson(_CommentDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'authorId': instance.authorId,
      'text': instance.text,
      'authorSnapshot': instance.authorSnapshot.toJson(),
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
    };

_CommentAuthorDto _$CommentAuthorDtoFromJson(Map<String, dynamic> json) =>
    _CommentAuthorDto(
      username: json['username'] as String?,
      displayName: json['displayName'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
    );

Map<String, dynamic> _$CommentAuthorDtoToJson(_CommentAuthorDto instance) =>
    <String, dynamic>{
      'username': instance.username,
      'displayName': instance.displayName,
      'photoUrl': instance.photoUrl,
    };
