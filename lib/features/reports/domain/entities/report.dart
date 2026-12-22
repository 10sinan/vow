/// What a report is about (docs/04 §3.16).
enum ReportTargetType { user, checkin, comment }

/// Reason rules, counted in UTF-16 units like the Security Rules do.
abstract final class ReportReason {
  static const maxLength = 500;

  static String normalize(String input) => input.trim();

  static bool isValid(String input) {
    final length = normalize(input).length;
    return length >= 1 && length <= maxLength;
  }
}
