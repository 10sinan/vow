import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_stats.freezed.dart';

/// `users/{uid}.stats`, written only by Functions (docs/04 §3.1).
@freezed
abstract class UserStats with _$UserStats {
  const factory({
    @Default(0) int challengesJoined,
    @Default(0) int challengesWon,
    @Default(0) int totalApproved,
    @Default(0) int totalScore,
  }) = _UserStats;
}
