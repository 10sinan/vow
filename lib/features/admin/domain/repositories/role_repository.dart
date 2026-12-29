import 'package:vow/core/result/result.dart';

/// Who is an admin (BR-01, BR-02).
abstract interface class RoleRepository {
  /// Makes sure that the token of the signed-in user says they are an admin.
  /// It may be up to an hour older than the role (§8.2). Fails with a
  /// `PermissionFailure` if even a new one does not say so.
  Future<Result<void>> prepareAccess();

  /// Gives [userId] the role or takes it away.
  Future<Result<void>> setAdmin(
    String userId, {
    required bool isAdmin,
    required String actionId,
  });
}
