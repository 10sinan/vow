import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';

/// `users/{uid}` access (modules/auth §8.1).
abstract interface class UserRepository {
  /// Emits `null` while the document does not exist yet (BR-05 delay).
  Stream<AppUser?> watchUser(String uid);

  /// Why the account is blocked, for its owner and for admins (modules/admin
  /// BR-18); `null` if it is not, or if nothing was recorded.
  Stream<String?> watchBlockReason(String uid);

  /// BR-04: calls the `completeProfile` Function. A taken username fails
  /// with `Failure.auth(AuthErrorCode.usernameTaken)`.
  Future<Result<void>> completeProfile({
    required Username username,
    required String displayName,
    required String timezone,
  });
}
