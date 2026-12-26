import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/checkins/data/datasources/check_in_firestore_data_source.dart';
import 'package:vow/features/checkins/data/datasources/check_in_functions_data_source.dart';
import 'package:vow/features/reviews/data/repositories/review_repository_impl.dart';
import 'package:vow/features/reviews/domain/repositories/review_repository.dart';

part 'reviews_data_providers.g.dart';

@Riverpod(keepAlive: true)
ReviewRepository reviewRepository(Ref ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return ReviewRepositoryImpl(
    firestore,
    CheckInFirestoreDataSource(firestore),
    CheckInFunctionsDataSource(ref.watch(firebaseFunctionsProvider)),
  );
}
