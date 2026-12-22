// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppUserDto _$AppUserDtoFromJson(Map<String, dynamic> json) => _AppUserDto(
  uid: json['uid'] as String,
  username: json['username'] as String?,
  displayName: json['displayName'] as String? ?? '',
  status: json['status'] as String? ?? 'active',
  globalRole: json['globalRole'] as String? ?? 'user',
  timezone: json['timezone'] as String? ?? 'Europe/Istanbul',
  locale: json['locale'] as String? ?? 'tr',
  createdAt: const TimestampConverter().fromJson(json['createdAt']),
);

Map<String, dynamic> _$AppUserDtoToJson(_AppUserDto instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'username': instance.username,
      'displayName': instance.displayName,
      'status': instance.status,
      'globalRole': instance.globalRole,
      'timezone': instance.timezone,
      'locale': instance.locale,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
    };
