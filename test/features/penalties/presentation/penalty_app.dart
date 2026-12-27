import 'package:vow/features/challenges/domain/entities/challenge_settings.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

/// The one of `u1` for 12 January 2027 in `c1`: a social task still to do.
Penalty penalty({
  String userId = 'u1',
  String day = '20270112',
  PenaltyReason reason = PenaltyReason.missed,
  PenaltyType type = PenaltyType.both,
  PenaltyStatus status = PenaltyStatus.pending,
  String? socialText = 'Gruba kahve ısmarla',
  List<String> proofMediaIds = const [],
  String? waiveReason,
}) {
  final id = 'c1_${userId}_$day';
  return Penalty(
    id: id,
    challengeId: 'c1',
    userId: userId,
    checkInId: id,
    reason: reason,
    type: type,
    points: type == PenaltyType.social ? 0 : 5,
    status: status,
    socialText: type == PenaltyType.points ? null : socialText,
    proofMediaIds: proofMediaIds,
    waiveReason: waiveReason,
  );
}
