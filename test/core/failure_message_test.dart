import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/errors/moderation_error_code.dart';

import '../helpers/pump_app.dart';

void main() {
  test('every admin error says what is wrong (modules/admin §11)', () async {
    final l10n = await trL10n();
    final messages = {
      for (final code in ModerationErrorCode.values)
        failureMessage(l10n, Failure.moderation(code)),
    };
    expect(messages, isNot(contains(l10n.genericError)));
    expect(messages, hasLength(ModerationErrorCode.values.length));
  });

  test('every challenge error says what is wrong', () async {
    final l10n = await trL10n();
    final messages = {
      for (final code in ChallengeErrorCode.values)
        code: failureMessage(l10n, Failure.challenge(code)),
    };
    expect(messages.values, isNot(contains(l10n.genericError)));
    // modules/challenges §11.
    expect(messages[ChallengeErrorCode.invalidCode], 'Kod geçersiz.');
    expect(messages[ChallengeErrorCode.challengeFull], 'Düello dolu.');
    expect(messages.values.toSet(), hasLength(messages.length));
  });
}
