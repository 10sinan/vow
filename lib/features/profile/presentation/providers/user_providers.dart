import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';

part 'user_providers.g.dart';

/// Someone's public profile, live. `null` if there is no such user.
@Riverpod(retry: noRetry)
Stream<AppUser?> userProfile(Ref ref, String uid) {
  // Closes the listener on sign-out.
  if (ref.watch(activeUidProvider) == null) return const Stream.empty();
  return ref.watch(userRepositoryProvider).watchUser(uid);
}
