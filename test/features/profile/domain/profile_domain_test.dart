import 'package:flutter_test/flutter_test.dart';
import 'package:vow/features/auth/domain/value_objects/display_name.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';
import 'package:vow/features/profile/domain/value_objects/bio.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

import '../../../helpers/fakes.dart';

void main() {
  test('DisplayName: 1–40 characters after trimming', () {
    expect(DisplayName.validate('  '), DisplayNameError.empty);
    expect(DisplayName.validate(' ş '), isNull);
    expect(DisplayName.validate('ş' * 40), isNull);
    expect(DisplayName.validate('ş' * 41), DisplayNameError.tooLong);
  });

  test('lengths are counted like in firestore.rules: an emoji is two', () {
    expect(DisplayName.validate('😀' * 20), isNull);
    expect(DisplayName.validate('😀' * 21), DisplayNameError.tooLong);
    expect(Bio.isValid('😀' * 80), isTrue);
    expect(Bio.isValid('😀' * 81), isFalse);
  });

  test('Bio: blank becomes null, at most 160 characters', () {
    expect(Bio.normalize('  '), isNull);
    expect(Bio.normalize(' hi '), 'hi');
    expect(Bio.isValid(null), isTrue);
    expect(Bio.isValid(' ${'x' * 160} '), isTrue);
    expect(Bio.isValid('x' * 161), isFalse);
  });

  test('ReportReason: 1–500 characters', () {
    expect(ReportReason.isValid('  '), isFalse);
    expect(ReportReason.isValid('x' * 500), isTrue);
    expect(ReportReason.isValid('x' * 501), isFalse);
  });

  group('ProfileUpdate.diff (BR-01)', () {
    final user = appUser(bio: 'old');
    ProfileUpdate diff({
      String name = 'Ayşe',
      String bio = 'old',
      String zone = 'Europe/Istanbul',
    }) => ProfileUpdate.diff(user, displayName: name, bio: bio, timezone: zone);

    test('is empty when nothing changed, ignoring surrounding spaces', () {
      expect(diff(name: ' Ayşe ', bio: ' old ').isEmpty, isTrue);
    });

    test('holds only the changed fields', () {
      final update = diff(name: 'Ada');
      expect(update.displayName, 'Ada');
      expect(update.bio, isNull);
      expect(update.timezone, isNull);
    });

    test('clearing the bio is a change to null, not "unchanged"', () {
      final update = diff(bio: ' ');
      expect(update.isEmpty, isFalse);
      expect(update.bio, (value: null));
    });
  });
}
