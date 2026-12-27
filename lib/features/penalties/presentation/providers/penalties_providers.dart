import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/features/auth/presentation/providers/session_value.dart';
import 'package:vow/features/penalties/data/penalties_data_providers.dart';
import 'package:vow/features/penalties/domain/entities/penalty.dart';

part 'penalties_providers.g.dart';

@Riverpod(retry: noRetry)
Stream<List<Penalty>> penaltiesOf(Ref ref, String uid, String challengeId) =>
    ref.watch(penaltyRepositoryProvider).watch(challengeId);

/// Every penalty of one challenge.
@riverpod
AsyncValue<List<Penalty>> penalties(Ref ref, String challengeId) =>
    forSession(ref, (uid) => ref.watch(penaltiesOfProvider(uid, challengeId)));

@Riverpod(retry: noRetry)
Stream<Penalty> penaltyOf(Ref ref, String uid, String id) =>
    ref.watch(penaltyRepositoryProvider).watchOne(id);

@riverpod
AsyncValue<Penalty> penalty(Ref ref, String id) =>
    forSession(ref, (uid) => ref.watch(penaltyOfProvider(uid, id)));
