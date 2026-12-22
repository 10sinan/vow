import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';

void main() {
  group('Username (BR-03)', () {
    for (final valid in ['abc', 'a_b', 'user123', 'a' * 20, 'z_9']) {
      test('accepts "$valid"', () {
        expect(Username.validate(valid), isNull);
        expect(Username.create(valid), isA<Success<Username>>());
      });
    }

    final invalid = {
      '': UsernameError.empty,
      '   ': UsernameError.empty,
      'ab': UsernameError.tooShort,
      'a' * 21: UsernameError.tooLong,
      '1abc': UsernameError.mustStartWithLetter,
      '_abc': UsernameError.mustStartWithLetter,
      'ab-c': UsernameError.invalidChars,
      'ab c': UsernameError.invalidChars,
      'çağrı': UsernameError.mustStartWithLetter,
      'ali.veli': UsernameError.invalidChars,
    };
    for (final MapEntry(key: input, value: error) in invalid.entries) {
      test('rejects "$input" with $error', () {
        expect(Username.validate(input), error);
        final result = Username.create(input);
        expect(result, isA<Err<Username>>());
        expect(
          (result as Err<Username>).failure,
          Failure.validation(message: error.name),
        );
      });
    }

    test('normalizes by trimming and lowercasing', () {
      final result = Username.create('  Ali_Veli ') as Success<Username>;
      expect(result.value.value, 'ali_veli');
    });

    test('matches the shared BR-03 regex for every valid value', () {
      for (final v in ['abc', 'a1_', 'q' * 20]) {
        expect(Username.pattern.hasMatch(v), isTrue);
      }
    });
  });
}
