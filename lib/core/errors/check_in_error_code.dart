/// Why a check-in Function said no (modules/checkins-review §11). [wire] is the
/// message of the error, which is part of the contract with the server.
enum CheckInErrorCode {
  windowClosed('window-closed'),
  dayChanged('day-changed'),
  challengeNotActive('challenge-not-active'),
  alreadySubmitted('already-submitted'),
  weekComplete('week-complete'),
  photoMissing('photo-missing'),
  cameraRequired('camera-required'),
  noteRequired('note-required'),
  invalidContent('invalid-content'),
  notFound('check-in-not-found'),
  changed('check-in-changed'),
  closed('check-in-closed'),
  deadlinePassed('deadline-passed'),
  notAllowed('not-allowed'),
  penaltyNotFound('penalty-not-found'),
  penaltyClosed('penalty-closed');

  new(this.wire);

  final String wire;

  static CheckInErrorCode? parse(Object? wire) {
    for (final code in values) {
      if (code.wire == wire) return code;
    }
    return null;
  }
}
