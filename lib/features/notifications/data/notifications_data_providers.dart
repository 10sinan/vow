import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/notifications/data/datasources/notification_firestore_data_source.dart';
import 'package:vow/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:vow/features/notifications/domain/repositories/notification_repository.dart';

part 'notifications_data_providers.g.dart';

@Riverpod(keepAlive: true)
NotificationRepository notificationRepository(Ref ref) =>
    NotificationRepositoryImpl(
      NotificationFirestoreDataSource(ref.watch(firebaseFirestoreProvider)),
    );
