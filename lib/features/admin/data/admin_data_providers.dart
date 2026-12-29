import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/admin/data/datasources/admin_functions_data_source.dart';
import 'package:vow/features/admin/data/datasources/moderation_firestore_data_source.dart';
import 'package:vow/features/admin/data/repositories/catalog_repository_impl.dart';
import 'package:vow/features/admin/data/repositories/moderation_repository_impl.dart';
import 'package:vow/features/admin/data/repositories/role_repository_impl.dart';
import 'package:vow/features/admin/domain/repositories/catalog_repository.dart';
import 'package:vow/features/admin/domain/repositories/moderation_repository.dart';
import 'package:vow/features/admin/domain/repositories/role_repository.dart';
import 'package:vow/features/auth/data/datasources/firebase_auth_data_source.dart';

part 'admin_data_providers.g.dart';

@Riverpod(keepAlive: true)
ModerationRepository moderationRepository(Ref ref) => ModerationRepositoryImpl(
  ModerationFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
  AdminFunctionsDataSource(ref.watch(firebaseFunctionsProvider)),
);

@Riverpod(keepAlive: true)
RoleRepository roleRepository(Ref ref) => RoleRepositoryImpl(
  FirebaseAuthDataSource(ref.watch(firebaseAuthProvider)),
  AdminFunctionsDataSource(ref.watch(firebaseFunctionsProvider)),
);

@Riverpod(keepAlive: true)
CatalogRepository catalogRepository(Ref ref) =>
    CatalogRepositoryImpl(ref.watch(firebaseFirestoreProvider));
