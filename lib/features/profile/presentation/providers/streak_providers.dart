import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/profile/data/profile_data_providers.dart';
import 'package:vow/features/profile/domain/entities/global_streak.dart';

part 'streak_providers.g.dart';

/// Someone's streak over all challenges, live.
@Riverpod(retry: noRetry)
Stream<GlobalStreak> globalStreak(Ref ref, String uid) {
  // Closes the listener on sign-out.
  if (ref.watch(activeUidProvider) == null) return const Stream.empty();
  return ref.watch(streakRepositoryProvider).watchGlobal(uid);
}
