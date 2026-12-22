import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';

part 'app_user_dto.freezed.dart';
part 'app_user_dto.g.dart';

/// Firestore shape of `users/{uid}` (docs/04 §3.1). Only the fields the app
/// reads are modelled; unknown fields are ignored.
@freezed
abstract class AppUserDto with _$AppUserDto {
  const factory({
    required String uid,
    String? username,
    @Default('') String displayName,
    @Default('active') String status,
    @Default('user') String globalRole,
    @Default('Europe/Istanbul') String timezone,
    @Default('tr') String locale,
    @TimestampConverter() DateTime? createdAt,
  }) = _AppUserDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$AppUserDtoFromJson(json);

  AppUser toDomain() => AppUser(
    uid: uid,
    username: username,
    displayName: displayName,
    status: UserStatus.parse(status),
    globalRole: GlobalRole.parse(globalRole),
    timezone: timezone,
    locale: locale,
  );
}
