import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

/// The signed-in Firebase Auth account (modules/auth §8.1).
@freezed
abstract class AuthUser with _$AuthUser {
  const factory({
    required String uid,
    required String? email,
    required bool emailVerified,
  }) = _AuthUser;
}
