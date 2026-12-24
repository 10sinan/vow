import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';

abstract interface class UserSearchRepository {
  /// Up to 20 users whose username starts with [prefix], in order.
  Future<Result<List<AppUser>>> searchByUsername(String prefix);
}
