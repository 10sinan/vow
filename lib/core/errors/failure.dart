import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Domain-level error. The data layer maps every Firebase/platform exception
/// to one of these; the UI never sees raw exceptions (docs/03 §5).
@freezed
sealed class Failure with _$Failure {
  const factory network({String? message}) = NetworkFailure;
  const factory permission({String? message}) = PermissionFailure;
  const factory notFound({String? message}) = NotFoundFailure;
  const factory validation({String? message}) = ValidationFailure;
  const factory unknown({String? message}) = UnknownFailure;
}
