/// Limits of what people send, the same as on the server
/// (functions/src/callable/checkInCallable.ts). Texts are trimmed and counted
/// in UTF-16 units there.
abstract final class CheckInLimits {
  /// Of one check-in, and again of the extra proof (BR-04, BR-12).
  static const maxPhotos = 3;

  /// Of notes and reasons.
  static const maxText = 500;

  /// Of the reason for a rejection or an appeal (BR-10, BR-14).
  static const minReason = 10;
}
