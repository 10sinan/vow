import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/challenges/data/datasources/challenge_firestore_data_source.dart';
import 'package:vow/features/challenges/data/datasources/challenge_functions_data_source.dart';
import 'package:vow/features/challenges/data/repositories/challenge_repository_impl.dart';
import 'package:vow/features/challenges/domain/repositories/challenge_repository.dart';

part 'challenges_data_providers.g.dart';

@Riverpod(keepAlive: true)
ChallengeRepository challengeRepository(Ref ref) => ChallengeRepositoryImpl(
  ChallengeFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
  ChallengeFunctionsDataSource(ref.watch(firebaseFunctionsProvider)),
);

@Riverpod(keepAlive: true)
ChallengeCategoryRepository challengeCategoryRepository(Ref ref) =>
    ChallengeCategoryRepositoryImpl(
      CategoryFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
    );
