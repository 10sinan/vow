/// Why an admin Function said no (modules/admin §11). [wire] is the message of
/// the error, which is part of the contract with the server.
enum ModerationErrorCode {
  notAllowed('not-allowed'),
  targetNotFound('target-not-found'),
  contentChanged('content-changed'),
  targetIsAdmin('target-is-admin'),
  stateChanged('state-changed'),
  invalidContent('invalid-content');

  new(this.wire);

  final String wire;

  static ModerationErrorCode? parse(Object? wire) {
    for (final code in values) {
      if (code.wire == wire) return code;
    }
    return null;
  }
}
