/// Why a display name was rejected.
enum DisplayNameError { empty, tooLong }

/// Display name rules shared by profile setup and profile editing.
///
/// Length is counted in UTF-16 units (`String.length`), exactly like the
/// `completeProfile` Function and the Security Rules do; an emoji counts as
/// two. A name the rules reject would block every later profile update.
abstract final class DisplayName {
  static const maxLength = 40;

  static String normalize(String input) => input.trim();

  static DisplayNameError? validate(String input) {
    final v = normalize(input);
    if (v.isEmpty) return DisplayNameError.empty;
    return v.length > maxLength ? DisplayNameError.tooLong : null;
  }
}
