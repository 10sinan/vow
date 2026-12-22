import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/result/result.dart';

/// Turns a repository [Result] into the [AsyncValue] a screen controller
/// exposes; failures carry the domain `Failure` as the error.
AsyncValue<T> asyncFromResult<T>(Result<T> result) => result.when(
  success: AsyncData.new,
  failure: (f) => AsyncError<T>(f, StackTrace.current),
);
