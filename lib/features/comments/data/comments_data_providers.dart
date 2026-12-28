import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/comments/data/datasources/comment_firestore_data_source.dart';
import 'package:vow/features/comments/data/repositories/comment_repository_impl.dart';
import 'package:vow/features/comments/domain/repositories/comment_repository.dart';

part 'comments_data_providers.g.dart';

@Riverpod(keepAlive: true)
CommentRepository commentRepository(Ref ref) => CommentRepositoryImpl(
  CommentFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
);
