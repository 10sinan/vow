import 'package:cloud_functions/cloud_functions.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';

/// What a callable's status code means when its message says nothing more
/// specific.
Failure mapCallableCode(String code, String? message) => switch (code) {
  'invalid-argument' => Failure.validation(message: message),
  'unauthenticated' => Failure.permission(message: message),
  'unavailable' || 'deadline-exceeded' => Failure.network(message: message),
  _ => Failure.unknown(message: message),
};

/// Maps errors of the challenge Functions. They carry one of the fixed names
/// in modules/challenges §11 as the message and, where it helps, the setting,
/// person or challenge as details.
Failure mapChallengeFailure(Object error) {
  if (error is Failure) return error;
  if (error is! FirebaseFunctionsException) return mapFirebaseFailure(error);
  final message = error.message;
  final code = ChallengeErrorCode.parse(message);
  if (code != null) {
    final details = error.details;
    String? detail(String key) => switch (details) {
      Map() when details[key] is String => details[key] as String,
      _ => null,
    };
    return Failure.challenge(
      code,
      field: detail('field'),
      userId: detail('userId'),
      challengeId: detail('challengeId'),
      message: message,
    );
  }
  return switch (message) {
    'email-not-verified' => Failure.auth(
      AuthErrorCode.emailNotVerified,
      message: message,
    ),
    _ when error.code == 'permission-denied' => Failure.permission(
      message: message,
    ),
    _ => mapCallableCode(error.code, message),
  };
}
