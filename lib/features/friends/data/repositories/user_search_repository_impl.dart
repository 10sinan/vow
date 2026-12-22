import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/friends/domain/repositories/user_search_repository.dart';

class UserSearchRepositoryImpl implements UserSearchRepository {
  const new(this._users);

  static const pageSize = 20;

  final UserFirestoreDataSource _users;

  @override
  Future<Result<List<AppUser>>> searchByUsername(String prefix) async {
    try {
      final found = await _users.searchByUsername(prefix, limit: pageSize);
      return Success([for (final dto in found) dto.toDomain()]);
    } on Object catch (e) {
      return Err(mapFirebaseFailure(e));
    }
  }
}
