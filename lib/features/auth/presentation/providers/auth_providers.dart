import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/core/storage/preferences_provider.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';

part 'auth_providers.g.dart';

/// The signed-in account, or `null` when signed out.
@Riverpod(keepAlive: true)
Stream<AuthUser?> authState(Ref ref) =>
    ref.watch(authRepositoryProvider).authStateChanges();

/// `users/{uid}` of the signed-in account. `null` when signed out, while the
/// e-mail is unverified, or while `onUserCreate` has not written it yet.
@Riverpod(keepAlive: true)
Stream<AppUser?> currentAppUser(Ref ref) {
  final uid = ref.watch(
    authStateProvider.select((s) {
      final user = s.value;
      return user != null && user.emailVerified ? user.uid : null;
    }),
  );
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
}

/// Why the signed-in account is blocked (modules/admin BR-18). Not for
/// [activeUid], which such an account does not have.
@Riverpod(retry: noRetry)
Stream<String?> blockReason(Ref ref) {
  final uid = ref.watch(authStateProvider.select((s) => s.value?.uid));
  if (uid == null) return const Stream.empty();
  return ref.watch(userRepositoryProvider).watchBlockReason(uid);
}

/// Whether the onboarding (S02) has been seen on this device.
@Riverpod(keepAlive: true)
class OnboardingSeen extends _$OnboardingSeen {
  static const _key = 'onboarding_seen';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> markSeen() async {
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(_key, true);
  }
}

/// The signed-in user once they may use the app: profile complete and not
/// blocked. Everything that belongs to a user hangs off this (or [activeUid]),
/// so it goes away on sign-out.
@Riverpod(keepAlive: true)
AppUser? activeUser(Ref ref) {
  final uid = ref.watch(authStateProvider.select((s) => s.value?.uid));
  // While the next account loads, `value` still holds the previous one.
  final user = ref.watch(currentAppUserProvider).value;
  final usable =
      user != null &&
      user.uid == uid &&
      user.isProfileComplete &&
      !user.status.isBlocked;
  return usable ? user : null;
}

@Riverpod(keepAlive: true)
String? activeUid(Ref ref) =>
    ref.watch(activeUserProvider.select((user) => user?.uid));
