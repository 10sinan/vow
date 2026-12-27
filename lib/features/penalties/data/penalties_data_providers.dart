import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/penalties/data/datasources/penalty_firestore_data_source.dart';
import 'package:vow/features/penalties/data/datasources/penalty_functions_data_source.dart';
import 'package:vow/features/penalties/data/repositories/penalty_repository_impl.dart';
import 'package:vow/features/penalties/domain/repositories/penalty_repository.dart';

part 'penalties_data_providers.g.dart';

@Riverpod(keepAlive: true)
PenaltyRepository penaltyRepository(Ref ref) => PenaltyRepositoryImpl(
  PenaltyFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
  PenaltyFunctionsDataSource(ref.watch(firebaseFunctionsProvider)),
);
