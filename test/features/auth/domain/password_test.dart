import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';

void main() {
  group('Password (BR-01)', () {
    for (final valid in ['abcdefg1', 'Şifre1234', '1234567a', 'p@ss w0rd']) {
      test('accepts "$valid"', () {
        expect(Password.validate(valid), isNull);
        expect(Password.create(valid), isA<Success<Password>>());
      });
    }

    final invalid = {
      '': PasswordError.empty,
      'abc1': PasswordError.tooShort,
      '12345678': PasswordError.missingLetter,
      'abcdefgh': PasswordError.missingDigit,
      '!!!!!!!1': PasswordError.missingLetter,
    };
    for (final MapEntry(key: input, value: error) in invalid.entries) {
      test('rejects "$input" with $error', () {
        expect(Password.validate(input), error);
        expect(
          (Password.create(input) as Err<Password>).failure,
          Failure.validation(message: error.name),
        );
      });
    }

    test('never exposes the value in toString', () {
      final p = (Password.create('secret123') as Success<Password>).value;
      expect(p.toString(), isNot(contains('secret')));
    });
  });
}
