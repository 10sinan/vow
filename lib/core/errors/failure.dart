import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vow/core/errors/auth_error_code.dart';
import 'package:vow/core/errors/challenge_error_code.dart';
import 'package:vow/core/errors/check_in_error_code.dart';
import 'package:vow/core/errors/moderation_error_code.dart';

part 'failure.freezed.dart';

/// Domain-level error. The data layer maps every Firebase/platform exception
/// to one of these; the UI never sees raw exceptions (docs/03 §5).
@freezed
sealed class Failure with _$Failure {
  const factory network({String? message}) = NetworkFailure;
  const factory permission({String? message}) = PermissionFailure;
  const factory notFound({String? message}) = NotFoundFailure;
  const factory validation({String? message}) = ValidationFailure;

  /// The record changed in the meantime, so the action no longer applies.
  const factory conflict({String? message}) = ConflictFailure;

  /// The user stopped the operation; not shown as an error.
  const factory cancelled({String? message}) = CancelledFailure;

  /// The camera or the photo library cannot be used without permission.
  const factory photoAccess({String? message}) = PhotoAccessFailure;

  /// Authentication / account failures (modules/auth BR-10).
  const factory auth(AuthErrorCode code, {String? message}) = AuthFailure;

  /// A challenge rule said no (modules/challenges §11): which setting, whose
  /// account or which challenge it is about, if the server named one.
  const factory challenge(
    ChallengeErrorCode code, {
    String? field,
    String? userId,
    String? challengeId,
    String? message,
  }) = ChallengeFailure;

  /// A check-in rule said no (modules/checkins-review §11): which photo or
  /// input it is about, if the server named one.
  const factory checkIn(
    CheckInErrorCode code, {
    String? mediaId,
    String? field,
    String? message,
  }) = CheckInFailure;

  /// An admin rule said no (modules/admin §11): which input it is about, if the
  /// server named one.
  const factory moderation(
    ModerationErrorCode code, {
    String? field,
    String? message,
  }) = ModerationFailure;
  const factory unknown({String? message}) = UnknownFailure;
}
