import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:vow/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:vow/features/profile/data/services/image_avatar_picker.dart';
import 'package:vow/features/profile/domain/repositories/profile_repository.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';

part 'profile_data_providers.g.dart';

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) => ProfileRepositoryImpl(
  ref.watch(userFirestoreDataSourceProvider),
  AvatarStorageDataSource(ref.watch(firebaseStorageProvider)),
);

@Riverpod(keepAlive: true)
AvatarPicker avatarPicker(Ref ref) => ImageAvatarPicker(ImagePicker());
