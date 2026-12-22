import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_prefs.freezed.dart';

/// Push categories of `users/{uid}.notificationPrefs` (docs/04 §3.1).
@freezed
abstract class NotificationPrefs with _$NotificationPrefs {
  const factory({
    @Default(true) bool reminders,
    @Default(true) bool reviews,
    @Default(true) bool social,
    @Default(true) bool penalties,
  }) = _NotificationPrefs;
}
