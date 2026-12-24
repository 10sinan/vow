// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friendship_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FriendshipDto _$FriendshipDtoFromJson(Map<String, dynamic> json) =>
    _FriendshipDto(
      requesterId: json['requesterId'] as String,
      addresseeId: json['addresseeId'] as String,
      status: json['status'] as String,
      blockedBy: json['blockedBy'] as String?,
      updatedAt: const TimestampConverter().fromJson(json['updatedAt']),
    );

Map<String, dynamic> _$FriendshipDtoToJson(_FriendshipDto instance) =>
    <String, dynamic>{
      'requesterId': instance.requesterId,
      'addresseeId': instance.addresseeId,
      'status': instance.status,
      'blockedBy': instance.blockedBy,
      'updatedAt': const TimestampConverter().toJson(instance.updatedAt),
    };
