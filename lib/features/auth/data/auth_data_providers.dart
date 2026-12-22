import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:vow/features/auth/data/datasources/profile_functions_data_source.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:vow/features/auth/data/repositories/user_repository_impl.dart';
import 'package:vow/features/auth/domain/repositories/auth_repository.dart';
import 'package:vow/features/auth/domain/repositories/user_repository.dart';

part 'auth_data_providers.g.dart';

@Riverpod(keepAlive: true)
UserFirestoreDataSource userFirestoreDataSource(Ref ref) =>
    UserFirestoreDataSource(ref.watch(firebaseFirestoreProvider));

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => AuthRepositoryImpl(
  FirebaseAuthDataSource(ref.watch(firebaseAuthProvider)),
  ref.watch(userFirestoreDataSourceProvider),
);

@Riverpod(keepAlive: true)
UserRepository userRepository(Ref ref) => UserRepositoryImpl(
  ref.watch(userFirestoreDataSourceProvider),
  ProfileFunctionsDataSource(ref.watch(firebaseFunctionsProvider)),
);
