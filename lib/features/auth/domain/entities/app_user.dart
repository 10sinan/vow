import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/features/auth/domain/entities/notification_prefs.dart';
import 'package:vow/features/auth/domain/entities/user_stats.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';

part 'app_user.freezed.dart';

/// Public profile from `users/{uid}` (modules/auth §8.1).
@freezed
abstract class AppUser with _$AppUser {
  const factory({
    required String uid,
    required String? username,
    required String displayName,
    required UserStatus status,
    required GlobalRole globalRole,
    required String timezone,
    required String locale,
    String? photoUrl,
    String? bio,
    @Default(NotificationPrefs()) NotificationPrefs notificationPrefs,
    @Default(UserStats()) UserStats stats,

    /// When a suspension ends; it may take some minutes longer (modules/admin
    /// BR-17). `null` unless suspended.
    DateTime? suspendedUntil,
  }) = _AppUser;

  const new _();

  /// BR-06: the profile is complete once a username has been set.
  bool get isProfileComplete => username != null;
}
