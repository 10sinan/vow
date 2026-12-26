import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';

/// Signed out there is nothing to show, and nothing to listen to. Streams are
/// keyed by the user, so another account on the same device never sees what
/// the previous one had.
AsyncValue<T> forSession<T>(Ref ref, AsyncValue<T> Function(String uid) watch) {
  final uid = ref.watch(activeUidProvider);
  return uid == null ? AsyncLoading<T>() : watch(uid);
}

T valueOrThrow<T>(Result<T> result) => switch (result) {
  Success(:final value) => value,
  // The screen turns a Failure into a message.
  // ignore: only_throw_errors
  Err(:final failure) => throw failure,
};
