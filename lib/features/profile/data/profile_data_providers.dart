import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/auth/data/photo_desk_provider.dart';
import 'package:vow/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:vow/features/profile/data/datasources/streak_firestore_data_source.dart';
import 'package:vow/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:vow/features/profile/data/repositories/streak_repository_impl.dart';
import 'package:vow/features/profile/data/services/avatar_image_picker.dart';
import 'package:vow/features/profile/data/services/image_avatar_picker.dart';
import 'package:vow/features/profile/domain/repositories/profile_repository.dart';
import 'package:vow/features/profile/domain/repositories/streak_repository.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';

part 'profile_data_providers.g.dart';

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) => ProfileRepositoryImpl(
  ref.watch(userFirestoreDataSourceProvider),
  AvatarStorageDataSource(ref.watch(firebaseStorageProvider)),
);

@Riverpod(keepAlive: true)
AvatarPicker avatarPicker(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  return ImageAvatarPicker(
    AvatarImagePicker(
      ref.watch(photoDeskProvider),
      () async => (await auth.authStateChanges().first)?.uid,
    ),
  );
}

@Riverpod(keepAlive: true)
StreakRepository streakRepository(Ref ref) => StreakRepositoryImpl(
  StreakFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
);
