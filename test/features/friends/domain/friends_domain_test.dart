import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';
import 'package:vow/features/friends/domain/value_objects/user_search_query.dart';

import '../../../helpers/fakes.dart';

void main() {
  group('friendshipId', () {
    test('is the same from both sides, in ascending order', () {
      expect(friendshipId('bob', 'alice'), 'alice_bob');
      expect(friendshipId('alice', 'bob'), 'alice_bob');
      expect(friendshipUserIds('b', 'a'), ['a', 'b']);
    });

    test('orders by code unit like the Security Rules', () {
      // Digits < upper case < lower case.
      expect(friendshipUserIds('a1', 'Z9'), ['Z9', 'a1']);
      expect(friendshipUserIds('Z9', '09'), ['09', 'Z9']);
    });
  });

  group('relations (modules/profile-friends §6)', () {
    const expected = {
      FriendRelation.none: {FriendAction.add, FriendAction.block},
      FriendRelation.outgoing: {FriendAction.withdraw, FriendAction.block},
      FriendRelation.incoming: {
        FriendAction.accept,
        FriendAction.decline,
        FriendAction.block,
      },
      FriendRelation.friends: {FriendAction.remove, FriendAction.block},
      FriendRelation.declinedByMe: {FriendAction.add, FriendAction.block},
      FriendRelation.declinedByThem: <FriendAction>{},
      FriendRelation.blockedByMe: {FriendAction.unblock},
      FriendRelation.blockedByThem: <FriendAction>{},
    };
    test('the table covers every relation', () {
      expect(expected.keys, unorderedEquals(FriendRelation.values));
    });
    for (final MapEntry(key: relation, value: actions) in expected.entries) {
      test('$relation', () {
        expect(relationOf(friendshipFor(relation, 'u2'), 'u1'), relation);
        expect(allowedActions(relation), actions);
      });
    }

    test('the other side sees the mirrored relation', () {
      FriendRelation theirs(FriendRelation mine) =>
          relationOf(friendshipFor(mine, 'u2'), 'u2');
      expect(theirs(FriendRelation.outgoing), FriendRelation.incoming);
      expect(
        theirs(FriendRelation.declinedByMe),
        FriendRelation.declinedByThem,
      );
      expect(theirs(FriendRelation.blockedByMe), FriendRelation.blockedByThem);
    });

    test('an unknown status fails closed', () {
      expect(FriendshipStatus.parse('new'), FriendshipStatus.blocked);
      expect(FriendshipStatus.parse(null), FriendshipStatus.blocked);
    });
  });

  group('UserSearchQuery (BR-04)', () {
    for (final (input, prefix) in [
      ('ali', 'ali'),
      ('  @Ali_1 ', 'ali_1'),
      ('İPEK', 'ipek'),
      ('@ ali', 'ali'),
    ]) {
      test('"$input" searches for $prefix', () {
        expect(
          UserSearchQuery.parse(input),
          isA<SearchPrefix>().having((q) => q.value, 'value', prefix),
        );
      });
    }
    for (final input in ['', 'al', '@al', '  a ']) {
      test('"$input" is too short', () {
        expect(UserSearchQuery.parse(input), isA<SearchTooShort>());
      });
    }
    for (final input in ['1ali', 'ali veli', 'şule', 'a-b-c', 'a' * 21]) {
      test('"$input" cannot match any username', () {
        expect(UserSearchQuery.parse(input), isA<SearchImpossible>());
      });
    }
  });
}
