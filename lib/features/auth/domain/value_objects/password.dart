import 'package:meta/meta.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';

/// Why a password was rejected (BR-01).
enum PasswordError { empty, tooShort, missingLetter, missingDigit }

/// A password that meets the policy (BR-01): at least 8 characters with at
/// least one letter and one digit. Never trimmed.
@immutable
final class Password {
  const new _(this.value);

  static const minLength = 8;

  final String value;

  static PasswordError? validate(String input) {
    if (input.isEmpty) return PasswordError.empty;
    if (input.length < minLength) return PasswordError.tooShort;
    if (!RegExp(r'\p{L}', unicode: true).hasMatch(input)) {
      return PasswordError.missingLetter;
    }
    if (!RegExp(r'\d').hasMatch(input)) return PasswordError.missingDigit;
    return null;
  }

  static Result<Password> create(String input) {
    final error = validate(input);
    return error == null
        ? Success(Password._(input))
        : Err(Failure.validation(message: error.name));
  }

  @override
  bool operator ==(Object other) => other is Password && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Password(***)';
}
