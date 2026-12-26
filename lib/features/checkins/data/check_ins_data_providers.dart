import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/core/time/clock.dart';
import 'package:vow/features/auth/data/photo_desk_provider.dart';
import 'package:vow/features/checkins/data/datasources/check_in_firestore_data_source.dart';
import 'package:vow/features/checkins/data/datasources/check_in_functions_data_source.dart';
import 'package:vow/features/checkins/data/datasources/proof_storage_data_source.dart';
import 'package:vow/features/checkins/data/repositories/check_in_repository_impl.dart';
import 'package:vow/features/checkins/data/repositories/proof_photo_repository_impl.dart';
import 'package:vow/features/checkins/data/services/image_proof_photo_picker.dart';
import 'package:vow/features/checkins/domain/repositories/check_in_repository.dart';
import 'package:vow/features/checkins/domain/repositories/proof_photo_repository.dart';
import 'package:vow/features/checkins/domain/services/proof_photo_picker.dart';

part 'check_ins_data_providers.g.dart';

@Riverpod(keepAlive: true)
CheckInRepository checkInRepository(Ref ref) => CheckInRepositoryImpl(
  CheckInFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
  CheckInFunctionsDataSource(ref.watch(firebaseFunctionsProvider)),
);

@Riverpod(keepAlive: true)
ProofPhotoRepository proofPhotoRepository(Ref ref) => ProofPhotoRepositoryImpl(
  CheckInFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
  ProofStorageDataSource(ref.watch(firebaseStorageProvider)),
);

@Riverpod(keepAlive: true)
ProofPhotoPicker proofPhotoPicker(Ref ref) => ImageProofPhotoPicker(
  ref.watch(photoDeskProvider),
  ref.watch(clockProvider),
);
