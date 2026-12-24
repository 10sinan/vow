import 'package:freezed_annotation/freezed_annotation.dart';

part 'friendship.freezed.dart';

enum FriendshipStatus {
  pending,
  accepted,
  declined,
  blocked;

  /// Unknown values fail closed: nothing is allowed on a blocked record.
  static FriendshipStatus parse(String? value) => switch (value) {
    'pending' => pending,
    'accepted' => accepted,
    'declined' => declined,
    _ => blocked,
  };
}

/// `friendships/{a}_{b}`: the one record two users share (BR-05).
@freezed
abstract class Friendship with _$Friendship {
  const factory({
    required String requesterId,
    required String addresseeId,
    required FriendshipStatus status,
    String? blockedBy,
    DateTime? updatedAt,
  }) = _Friendship;

  const new _();

  String get id => friendshipId(requesterId, addresseeId);

  /// The person on the other side of [me].
  String otherThan(String me) => requesterId == me ? addresseeId : requesterId;
}

/// Both users' IDs in ascending order (docs/04 §3.14). `compareTo` orders by
/// UTF-16 unit, which matches the `<` of the Security Rules for UIDs.
List<String> friendshipUserIds(String a, String b) =>
    a.compareTo(b) < 0 ? [a, b] : [b, a];

String friendshipId(String a, String b) => friendshipUserIds(a, b).join('_');
