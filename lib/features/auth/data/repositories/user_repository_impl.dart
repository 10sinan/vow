import 'package:cloud_functions/cloud_functions.dart'
    show FirebaseFunctionsException;
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/callable_failure_mapper.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/datasources/profile_functions_data_source.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/repositories/user_repository.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';

class UserRepositoryImpl implements UserRepository {
  const new(this._users, this._functions);

  final UserFirestoreDataSource _users;
  final ProfileFunctionsDataSource _functions;

  @override
  Stream<AppUser?> watchUser(String uid) => _users
      .watchUser(uid)
      .map((dto) => dto?.toDomain())
      // ignore: only_throw_errors, the UI expects a Failure
      .handleError((Object e) => throw mapFirebaseFailure(e));

  @override
  Stream<String?> watchBlockReason(String uid) => _users
      .watchBlockReason(uid)
      // ignore: only_throw_errors, the UI expects a Failure
      .handleError((Object e) => throw mapFirebaseFailure(e));

  @override
  Future<Result<void>> completeProfile({
    required Username username,
    required String displayName,
    required String timezone,
  }) async {
    try {
      await _functions.completeProfile(
        username: username.value,
        displayName: displayName.trim(),
        timezone: timezone,
      );
      return const Success(null);
    } on FirebaseFunctionsException catch (e) {
      return Err<void>(mapCompleteProfileFailure(e.code, e.message));
    } on Object catch (e) {
      return Err<void>(mapFirebaseFailure(e));
    }
  }

  /// Maps `completeProfile` HttpsError codes (functions/src/callable).
  static Failure mapCompleteProfileFailure(String code, String? message) =>
      switch (code) {
        'already-exists' => Failure.auth(
          AuthErrorCode.usernameTaken,
          message: message,
        ),
        'failed-precondition' when message == 'profile-already-completed' =>
          Failure.auth(AuthErrorCode.profileAlreadyCompleted, message: message),
        'failed-precondition' => Failure.auth(
          AuthErrorCode.emailNotVerified,
          message: message,
        ),
        _ => mapCallableCode(code, message),
      };
}
