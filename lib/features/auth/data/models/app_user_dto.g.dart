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
  photoUrl: json['photoUrl'] as String?,
  bio: json['bio'] as String?,
  notificationPrefs:
      json['notificationPrefs'] as Map<String, dynamic>? ??
      const <String, dynamic>{},
  stats: json['stats'] as Map<String, dynamic>? ?? const <String, dynamic>{},
  createdAt: const TimestampConverter().fromJson(json['createdAt']),
  suspendedUntil: const TimestampConverter().fromJson(json['suspendedUntil']),
);

Map<String, dynamic> _$AppUserDtoToJson(
  _AppUserDto instance,
) => <String, dynamic>{
  'uid': instance.uid,
  'username': instance.username,
  'displayName': instance.displayName,
  'status': instance.status,
  'globalRole': instance.globalRole,
  'timezone': instance.timezone,
  'locale': instance.locale,
  'photoUrl': instance.photoUrl,
  'bio': instance.bio,
  'notificationPrefs': instance.notificationPrefs,
  'stats': instance.stats,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
  'suspendedUntil': const TimestampConverter().toJson(instance.suspendedUntil),
};
