import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/analytics/analytics.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';
import 'package:vow/features/profile/data/profile_data_providers.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';

part 'auth_controllers.g.dart';

// One controller per screen action. Each ignores calls while a previous one
// is in flight (docs/05 L2) and reports the outcome as an AsyncValue whose
// error is a domain `Failure`.

@riverpod
class LoginController extends _$LoginController with _ActionRunner {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> submit({required String email, required String password}) =>
      _run(() async {
        // Read before awaiting: the router may leave the screen (and dispose
        // this controller) as soon as the auth state changes.
        final analytics = ref.read(analyticsProvider);
        final r = await ref
            .read(authRepositoryProvider)
            .signIn(email: email, password: password);
        if (r.isSuccess) await analytics.log('login', {'method': 'email'});
        return r;
      });
}

@riverpod
class RegisterController extends _$RegisterController with _ActionRunner {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> submit({required String email, required Password password}) =>
      _run(() async {
        final analytics = ref.read(analyticsProvider);
        final r = await ref
            .read(authRepositoryProvider)
            .signUp(email: email, password: password);
        if (r.isSuccess) await analytics.log('sign_up', {'method': 'email'});
        return r;
      });
}

@riverpod
class ForgotPasswordController extends _$ForgotPasswordController
    with _ActionRunner {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> submit(String email) =>
      _run(() => ref.read(authRepositoryProvider).sendPasswordReset(email));
}

@riverpod
class VerifyEmailController extends _$VerifyEmailController with _ActionRunner {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Returns whether the e-mail is verified now (BR-02).
  Future<bool?> confirm() async {
    var verified = false;
    final ok = await _run<void>(() async {
      final r = await ref.read(authRepositoryProvider).reloadUser();
      return r.when<Result<void>>(
        success: (user) {
          verified = user.emailVerified;
          return const Success(null);
        },
        failure: Err.new,
      );
    });
    return ok ? verified : null;
  }

  Future<bool> resend() =>
      _run(() => ref.read(authRepositoryProvider).sendEmailVerification());
}

@riverpod
class SetupProfileController extends _$SetupProfileController
    with _ActionRunner {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> submit({
    required Username username,
    required String displayName,
    required String timezone,
    String? photoUrl,
    void Function()? onPhotoFailed,
  }) => _run(() async {
    // The guard leaves the screen (and disposes this controller) as soon as
    // the profile is complete, so nothing below may use `ref` again.
    final analytics = ref.read(analyticsProvider);
    final profiles = ref.read(profileRepositoryProvider);
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    final r = await ref
        .read(userRepositoryProvider)
        .completeProfile(
          username: username,
          displayName: displayName,
          timezone: timezone,
        );
    if (!r.isSuccess) return r;
    // The rules accept a photo only once the profile is complete (modules/
    // profile-friends BR-03). Without it the setup still counts.
    if (photoUrl != null && uid != null) {
      final photo = await profiles.updateProfile(
        uid,
        ProfileUpdate(photoUrl: (value: photoUrl)),
      );
      if (photo.isSuccess) {
        await analytics.log('avatar_updated', {'action': 'set'});
      } else {
        onPhotoFailed?.call();
      }
    }
    await analytics.log('profile_completed');
    return r;
  });
}

@riverpod
class AccountController extends _$AccountController with _ActionRunner {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> signOut() =>
      _run(() => ref.read(authRepositoryProvider).signOut());

  Future<bool> reauthenticate(String password) =>
      _run(() => ref.read(authRepositoryProvider).reauthenticate(password));

  Future<bool> deleteAccount() => _run(() async {
    final analytics = ref.read(analyticsProvider);
    final r = await ref.read(authRepositoryProvider).deleteAccount();
    if (r.isSuccess) await analytics.log('account_deleted');
    return r;
  });
}

/// Shared "run one action at a time" logic for the controllers above.
mixin _ActionRunner on AnyNotifier<AsyncValue<void>, AsyncValue<void>> {
  Future<bool> _run<T>(Future<Result<T>> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await action();
    if (!ref.mounted) return result.isSuccess;
    state = asyncFromResult<void>(
      result.when(success: (_) => const Success(null), failure: Err.new),
    );
    return result.isSuccess;
  }
}
