import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/badges/data/badges_data_providers.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/badges/domain/services/showcase.dart';

part 'badges_providers.g.dart';

@Riverpod(retry: noRetry)
Stream<List<Badge>> activeBadges(Ref ref) {
  // Closes the listener on sign-out.
  if (ref.watch(activeUidProvider) == null) return const Stream.empty();
  return ref.watch(badgeRepositoryProvider).watchBadges();
}

@Riverpod(retry: noRetry)
Stream<List<EarnedBadge>> earnedBadges(Ref ref, String uid) {
  if (ref.watch(activeUidProvider) == null) return const Stream.empty();
  return ref.watch(badgeRepositoryProvider).watchEarned(uid);
}

/// The badges on the profile of [uid] (modules/badges-comments BR-18).
@riverpod
AsyncValue<List<ShowcaseBadge>> badgeShowcase(Ref ref, String uid) {
  final badges = ref.watch(activeBadgesProvider);
  final earned = ref.watch(earnedBadgesProvider(uid));
  final isMine = ref.watch(activeUidProvider) == uid;
  if ((badges.value, earned.value) case (final badges?, final earned?)) {
    return AsyncData(showcase(badges, earned, isMine: isMine));
  }
  for (final part in [badges, earned]) {
    if (part.hasError && !part.isLoading) {
      return AsyncError(part.error!, part.stackTrace ?? StackTrace.empty);
    }
  }
  return const AsyncLoading();
}
