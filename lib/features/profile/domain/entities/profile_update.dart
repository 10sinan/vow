import 'package:meta/meta.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/notification_prefs.dart';
import 'package:vow/features/auth/domain/value_objects/display_name.dart';
import 'package:vow/features/profile/domain/value_objects/bio.dart';

/// A field that can be changed to `null`; the wrapper tells "set to null"
/// apart from "leave as it is".
typedef Change<T> = ({T value});

/// The profile fields to write; `null` means unchanged (BR-01).
@immutable
class ProfileUpdate {
  const new({
    this.displayName,
    this.bio,
    this.photoUrl,
    this.timezone,
    this.locale,
    this.notificationPrefs,
  });

  /// Only what differs from [current], normalized.
  factory diff(
    AppUser current, {
    required String displayName,
    required String bio,
    required String timezone,
  }) {
    final name = DisplayName.normalize(displayName);
    final newBio = Bio.normalize(bio);
    return ProfileUpdate(
      displayName: name == current.displayName ? null : name,
      bio: newBio == current.bio ? null : (value: newBio),
      timezone: timezone == current.timezone ? null : timezone,
    );
  }

  final String? displayName;
  final Change<String?>? bio;
  final Change<String?>? photoUrl;
  final String? timezone;
  final String? locale;
  final NotificationPrefs? notificationPrefs;

  bool get isEmpty =>
      displayName == null &&
      bio == null &&
      photoUrl == null &&
      timezone == null &&
      locale == null &&
      notificationPrefs == null;
}
