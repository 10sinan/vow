// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_member_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChallengeParticipantDto _$ChallengeParticipantDtoFromJson(
  Map<String, dynamic> json,
) => _ChallengeParticipantDto(
  userId: json['userId'] as String,
  role: json['role'] as String,
  status: json['status'] as String,
  userSnapshot:
      json['userSnapshot'] as Map<String, dynamic>? ??
      const <String, dynamic>{},
  acceptedTermsVersion: (json['acceptedTermsVersion'] as num?)?.toInt() ?? 1,
  joinedAt: const TimestampConverter().fromJson(json['joinedAt']),
);

Map<String, dynamic> _$ChallengeParticipantDtoToJson(
  _ChallengeParticipantDto instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'role': instance.role,
  'status': instance.status,
  'userSnapshot': instance.userSnapshot,
  'acceptedTermsVersion': instance.acceptedTermsVersion,
  'joinedAt': const TimestampConverter().toJson(instance.joinedAt),
};

_ChallengeInviteDto _$ChallengeInviteDtoFromJson(Map<String, dynamic> json) =>
    _ChallengeInviteDto(
      challengeId: json['challengeId'] as String,
      inviterId: json['inviterId'] as String,
      inviteeId: json['inviteeId'] as String,
      role: json['role'] as String,
      status: json['status'] as String,
      challengeSnapshot:
          json['challengeSnapshot'] as Map<String, dynamic>? ??
          const <String, dynamic>{},
      sendCount: (json['sendCount'] as num?)?.toInt() ?? 1,
      declinedRoles:
          (json['declinedRoles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$ChallengeInviteDtoToJson(_ChallengeInviteDto instance) =>
    <String, dynamic>{
      'challengeId': instance.challengeId,
      'inviterId': instance.inviterId,
      'inviteeId': instance.inviteeId,
      'role': instance.role,
      'status': instance.status,
      'challengeSnapshot': instance.challengeSnapshot,
      'sendCount': instance.sendCount,
      'declinedRoles': instance.declinedRoles,
    };
