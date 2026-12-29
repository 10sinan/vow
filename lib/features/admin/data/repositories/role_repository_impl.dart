import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/data/datasources/admin_functions_data_source.dart';
import 'package:vow/features/admin/data/repositories/moderation_repository_impl.dart';
import 'package:vow/features/admin/domain/repositories/role_repository.dart';
import 'package:vow/features/auth/data/datasources/firebase_auth_data_source.dart';

class RoleRepositoryImpl implements RoleRepository {
  const new(this._auth, this._functions);

  final FirebaseAuthDataSource _auth;
  final AdminFunctionsDataSource _functions;

  @override
  Future<Result<void>> prepareAccess() async {
    final hasClaim = await tryModeration(() async {
      for (final refresh in [false, true]) {
        final isAdmin = await _auth
            .hasAdminClaim(refresh: refresh)
            .timeout(onlineTimeout);
        if (isAdmin) return true;
      }
      return false;
    });
    return switch (hasClaim) {
      Success(value: true) => const Success(null),
      Success() => const Err(Failure.permission()),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> setAdmin(
    String userId, {
    required bool isAdmin,
    required String actionId,
  }) => tryModeration(
    () => _functions.call('setUserRole', {
      'userId': userId,
      'role': isAdmin ? 'admin' : 'user',
      'actionId': actionId,
    }),
  );
}
