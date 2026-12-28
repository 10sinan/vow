import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/badges/data/datasources/badge_firestore_data_source.dart';
import 'package:vow/features/badges/data/repositories/badge_repository_impl.dart';
import 'package:vow/features/badges/domain/repositories/badge_repository.dart';

part 'badges_data_providers.g.dart';

@Riverpod(keepAlive: true)
BadgeRepository badgeRepository(Ref ref) => BadgeRepositoryImpl(
  BadgeFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
);
