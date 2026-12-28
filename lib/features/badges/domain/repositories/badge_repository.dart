import 'package:vow/features/badges/domain/entities/badge.dart';

/// Badges are defined by admins and awarded by Cloud Functions only. Streams
/// fail with a `Failure`.
abstract interface class BadgeRepository {
  /// The active definitions.
  Stream<List<Badge>> watchBadges();

  /// Everything [uid] has earned, in no particular order.
  Stream<List<EarnedBadge>> watchEarned(String uid);
}
