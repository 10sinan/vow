/// The code people type to join (BR-12).
abstract final class InviteCode {
  /// No I, O, 0 or 1, which are easy to mix up.
  static const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const length = 6;

  /// Fixes case and spaces, like `normalizeInviteCode` on the server; `null`
  /// if [input] cannot be a code.
  static String? tryParse(String input) {
    final code = input.replaceAll(RegExp(r'\s'), '').toUpperCase();
    return code.length == length && code.split('').every(alphabet.contains)
        ? code
        : null;
  }
}
