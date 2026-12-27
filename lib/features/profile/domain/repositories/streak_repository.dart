import 'package:vow/features/profile/domain/entities/global_streak.dart';

abstract interface class StreakRepository {
  /// All zero if nothing was ever approved.
  Stream<GlobalStreak> watchGlobal(String uid);
}
