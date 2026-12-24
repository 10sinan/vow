import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/notification_prefs.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/profile/data/profile_data_providers.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';

part 'profile_controllers.g.dart';

@riverpod
class EditProfileController extends _$EditProfileController {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// [original] is what the form was filled with. The live profile may have
  /// changed since on another device; fields the user did not touch must not
  /// undo that (BR-01).
  Future<bool> save({
    required AppUser original,
    required String displayName,
    required String bio,
    required String timezone,
  }) async {
    final user = ref.read(activeUserProvider);
    if (state.isLoading || user?.uid != original.uid) return false;
    final update = ProfileUpdate.diff(
      original,
      displayName: displayName,
      bio: bio,
      timezone: timezone,
    );
    if (update.isEmpty) return true;
    final analytics = ref.read(analyticsProvider);
    state = const AsyncLoading();
    final result = await ref
        .read(profileRepositoryProvider)
        .updateProfile(original.uid, update);
    if (ref.mounted) state = asyncFromResult(result);
    if (result.isSuccess) await analytics.log('profile_updated');
    return result.isSuccess;
  }
}

/// Notification switches. They flip at once and go back if saving fails.
///
/// The state is what the user chose on this screen, or `null` to show the
/// stored value.
@riverpod
class NotificationPrefsController extends _$NotificationPrefsController {
  Future<void> _queue = Future.value();
  int _latest = 0;

  @override
  NotificationPrefs? build() {
    // Another account starts from its own stored values.
    ref.watch(activeUidProvider);
    return null;
  }

  /// Returns why saving failed, or `null`.
  Future<Failure?> change(
    NotificationPrefs Function(NotificationPrefs current) edit,
  ) async {
    final user = ref.read(activeUserProvider);
    if (user == null) return null;
    final repository = ref.read(profileRepositoryProvider);
    final next = edit(state ?? user.notificationPrefs);
    // Leaving the screen must not drop the choice or the order of writes.
    final link = ref.keepAlive();
    final turn = ++_latest;
    state = next;
    // In order: each write holds the whole map, so an older one finishing last
    // would undo a newer choice.
    final result = _queue.then(
      (_) => repository.updateProfile(
        user.uid,
        ProfileUpdate(notificationPrefs: next),
      ),
    );
    _queue = result.then((_) {});
    final failure = (await result).when(
      success: (_) => null,
      failure: (f) => f,
    );
    link.close();
    // A newer choice contains this one and decides the outcome itself.
    if (failure == null || turn != _latest) return null;
    if (ref.mounted) state = null;
    return failure;
  }
}
