import 'package:vow/features/friends/domain/entities/friendship.dart';

/// How the signed-in user relates to someone else (modules/profile-friends §6).
enum FriendRelation {
  none,
  outgoing,
  incoming,
  friends,
  declinedByMe,
  declinedByThem,
  blockedByMe,
  blockedByThem,
}

enum FriendAction { add, withdraw, accept, decline, remove, block, unblock }

FriendRelation relationOf(Friendship? friendship, String me) {
  if (friendship == null) return FriendRelation.none;
  final iAsked = friendship.requesterId == me;
  return switch (friendship.status) {
    FriendshipStatus.pending =>
      iAsked ? FriendRelation.outgoing : FriendRelation.incoming,
    FriendshipStatus.accepted => FriendRelation.friends,
    FriendshipStatus.declined =>
      iAsked ? FriendRelation.declinedByThem : FriendRelation.declinedByMe,
    FriendshipStatus.blocked =>
      friendship.blockedBy == me
          ? FriendRelation.blockedByMe
          : FriendRelation.blockedByThem,
  };
}

/// What the Security Rules let the user do. The UI and the repository both
/// take it from here, so a button is never offered that the server rejects.
Set<FriendAction> allowedActions(FriendRelation relation) => switch (relation) {
  FriendRelation.none ||
  FriendRelation.declinedByMe => const {FriendAction.add, FriendAction.block},
  FriendRelation.outgoing => const {FriendAction.withdraw, FriendAction.block},
  FriendRelation.incoming => const {
    FriendAction.accept,
    FriendAction.decline,
    FriendAction.block,
  },
  FriendRelation.friends => const {FriendAction.remove, FriendAction.block},
  FriendRelation.blockedByMe => const {FriendAction.unblock},
  FriendRelation.declinedByThem || FriendRelation.blockedByThem => const {},
};
