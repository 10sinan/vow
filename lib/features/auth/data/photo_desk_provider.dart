import 'dart:async';

import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/photos/photo_desk.dart';
import 'package:vow/core/storage/preferences_provider.dart';
import 'package:vow/features/auth/data/auth_data_providers.dart';

part 'photo_desk_provider.g.dart';

/// The one place that opens the camera and the gallery.
@Riverpod(keepAlive: true)
PhotoDesk photoDesk(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  final desk = PhotoDesk(
    ImagePicker(),
    ref.watch(sharedPreferencesProvider),
    // The first event is the restored session.
    () async => (await auth.authStateChanges().first)?.uid,
  );
  String? last;
  final session = auth.authStateChanges().listen((user) {
    if (last != null && user?.uid != last) desk.forget();
    last = user?.uid;
  });
  ref.onDispose(() => unawaited(session.cancel()));
  return desk;
}
