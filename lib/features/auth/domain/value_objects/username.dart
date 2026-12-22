import 'package:meta/meta.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';

/// Why a username was rejected (BR-03).
enum UsernameError {
  empty,
  tooShort,
  tooLong,
  mustStartWithLetter,
  invalidChars,
}

/// A valid, normalized username (BR-03): lowercase letters, digits and `_`,
/// 3–20 characters, starting with a letter.
@immutable
final class Username {
  const new _(this.value);

  static const minLength = 3;
  static const maxLength = 20;
  static final pattern = RegExp(r'^[a-z][a-z0-9_]{2,19}$');

  final String value;

  /// Trims and lowercases, the same way the `completeProfile` Function does.
  static String normalize(String input) => input.trim().toLowerCase();

  /// Returns the first rule [input] breaks, or `null` if it is valid.
  static UsernameError? validate(String input) {
    final v = normalize(input);
    if (v.isEmpty) return UsernameError.empty;
    if (!RegExp('^[a-z]').hasMatch(v)) {
      return UsernameError.mustStartWithLetter;
    }
    if (!RegExp(r'^[a-z0-9_]+$').hasMatch(v)) {
      return UsernameError.invalidChars;
    }
    if (v.length < minLength) return UsernameError.tooShort;
    if (v.length > maxLength) return UsernameError.tooLong;
    assert(pattern.hasMatch(v), 'rules above must match the BR-03 regex');
    return null;
  }

  static Result<Username> create(String input) {
    final error = validate(input);
    return error == null
        ? Success(Username._(normalize(input)))
        : Err(Failure.validation(message: error.name));
  }

  @override
  bool operator ==(Object other) => other is Username && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
