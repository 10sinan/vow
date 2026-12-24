import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';

part 'friendship_dto.freezed.dart';
part 'friendship_dto.g.dart';

/// Firestore shape of `friendships/{a}_{b}` (docs/04 §3.14).
@freezed
abstract class FriendshipDto with _$FriendshipDto {
  const factory({
    required String requesterId,
    required String addresseeId,
    required String status,
    String? blockedBy,
    @TimestampConverter() DateTime? updatedAt,
  }) = _FriendshipDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$FriendshipDtoFromJson(json);

  Friendship toDomain() => Friendship(
    requesterId: requesterId,
    addresseeId: addresseeId,
    status: FriendshipStatus.parse(status),
    blockedBy: blockedBy,
    updatedAt: updatedAt,
  );
}
