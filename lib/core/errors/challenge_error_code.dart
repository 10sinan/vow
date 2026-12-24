/// Why a challenge Function said no (modules/challenges §11). [wire] is the
/// message of the error, which is part of the contract with the server.
enum ChallengeErrorCode {
  invalidCode('invalid-code'),
  challengeFull('challenge-full'),
  notOpen('challenge-not-open'),
  alreadyMember('already-member'),
  removed('removed-from-challenge'),
  useModeratorInvite('use-moderator-invite'),
  inviteNotFound('invite-not-found'),
  termsChanged('terms-changed'),
  notFriends('not-friends'),
  inviteDeclined('invite-declined'),
  inviteLimit('invite-limit'),
  invalidDates('invalid-dates'),
  invalidSettings('invalid-settings'),
  categoryInactive('category-inactive'),
  moderatorUnavailable('moderator-unavailable'),
  notAllowed('not-allowed');

  new(this.wire);

  final String wire;

  static ChallengeErrorCode? parse(Object? wire) {
    for (final code in values) {
      if (code.wire == wire) return code;
    }
    return null;
  }
}
