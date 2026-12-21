import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';

void main() {
  group('Result', () {
    test('Success exposes its value', () {
      const Result<int> result = Success(42);
      expect(result.isSuccess, isTrue);
      expect(result.when(success: (v) => v, failure: (_) => -1), 42);
    });

    test('Err exposes its failure', () {
      const Result<int> result = Err(Failure.notFound());
      expect(result.isSuccess, isFalse);
      expect(
        result.when(success: (_) => null, failure: (f) => f),
        const Failure.notFound(),
      );
    });

    test('pattern matching is exhaustive', () {
      const Result<String> result = Success('ok');
      final text = switch (result) {
        Success(:final value) => value,
        Err() => 'error',
      };
      expect(text, 'ok');
    });
  });
}
