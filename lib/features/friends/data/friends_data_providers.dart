import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';
import 'package:vow/features/friends/data/datasources/friendship_firestore_data_source.dart';
import 'package:vow/features/friends/data/repositories/friendship_repository_impl.dart';
import 'package:vow/features/friends/data/repositories/user_search_repository_impl.dart';
import 'package:vow/features/friends/domain/repositories/friendship_repository.dart';
import 'package:vow/features/friends/domain/repositories/user_search_repository.dart';

part 'friends_data_providers.g.dart';

@Riverpod(keepAlive: true)
FriendshipRepository friendshipRepository(Ref ref) => FriendshipRepositoryImpl(
  FriendshipFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
);

@Riverpod(keepAlive: true)
UserSearchRepository userSearchRepository(Ref ref) =>
    UserSearchRepositoryImpl(ref.watch(userFirestoreDataSourceProvider));
