import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/firebase/timestamp_converter.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/notification_prefs.dart';
import 'package:vow/features/auth/domain/entities/user_stats.dart';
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
    String? photoUrl,
    String? bio,
    @Default(<String, dynamic>{}) Map<String, dynamic> notificationPrefs,
    @Default(<String, dynamic>{}) Map<String, dynamic> stats,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? suspendedUntil,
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
    photoUrl: photoUrl,
    bio: bio,
    notificationPrefs: NotificationPrefs(
      reminders: _pref('reminders'),
      reviews: _pref('reviews'),
      social: _pref('social'),
      penalties: _pref('penalties'),
    ),
    stats: UserStats(
      challengesJoined: _stat('challengesJoined'),
      challengesWon: _stat('challengesWon'),
      totalApproved: _stat('totalApproved'),
      totalScore: _stat('totalScore'),
    ),
    suspendedUntil: suspendedUntil,
  );

  bool _pref(String key) => notificationPrefs[key] != false;
  int _stat(String key) => (stats[key] as num?)?.toInt() ?? 0;

  /// Firestore shape of [prefs]; the rules accept exactly these keys.
  static Map<String, bool> prefsToJson(NotificationPrefs prefs) => {
    'reminders': prefs.reminders,
    'reviews': prefs.reviews,
    'social': prefs.social,
    'penalties': prefs.penalties,
  };
}
