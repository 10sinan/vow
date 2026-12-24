/// Bio rules (modules/profile-friends BR-01). Counted in UTF-16 units like
/// the Security Rules do.
abstract final class Bio {
  static const maxLength = 160;

  /// Blank text is stored as `null`.
  static String? normalize(String? input) {
    final v = input?.trim() ?? '';
    return v.isEmpty ? null : v;
  }

  static bool isValid(String? input) =>
      (normalize(input)?.length ?? 0) <= maxLength;
}
