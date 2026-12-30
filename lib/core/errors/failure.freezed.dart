// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Failure {

 String? get message;
/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureCopyWith<Failure> get copyWith => _$FailureCopyWithImpl<Failure>(this as Failure, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Failure;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as Failure;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as Failure;
  return 'Failure(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $FailureCopyWith<$Res>  {
  factory $FailureCopyWith(Failure value, $Res Function(Failure) _then) = _$FailureCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$FailureCopyWithImpl<$Res>
    implements $FailureCopyWith<$Res> {
  _$FailureCopyWithImpl(this._self, this._then);

  final Failure _self;
  final $Res Function(Failure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(_self.copyWith(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Failure].
extension FailurePatterns on Failure {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NetworkFailure value)?  network,TResult Function( PermissionFailure value)?  permission,TResult Function( NotFoundFailure value)?  notFound,TResult Function( ValidationFailure value)?  validation,TResult Function( ConflictFailure value)?  conflict,TResult Function( CancelledFailure value)?  cancelled,TResult Function( PhotoAccessFailure value)?  photoAccess,TResult Function( AuthFailure value)?  auth,TResult Function( ChallengeFailure value)?  challenge,TResult Function( CheckInFailure value)?  checkIn,TResult Function( ModerationFailure value)?  moderation,TResult Function( UnknownFailure value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case PermissionFailure() when permission != null:
return permission(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case ValidationFailure() when validation != null:
return validation(_that);case ConflictFailure() when conflict != null:
return conflict(_that);case CancelledFailure() when cancelled != null:
return cancelled(_that);case PhotoAccessFailure() when photoAccess != null:
return photoAccess(_that);case AuthFailure() when auth != null:
return auth(_that);case ChallengeFailure() when challenge != null:
return challenge(_that);case CheckInFailure() when checkIn != null:
return checkIn(_that);case ModerationFailure() when moderation != null:
return moderation(_that);case UnknownFailure() when unknown != null:
return unknown(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NetworkFailure value)  network,required TResult Function( PermissionFailure value)  permission,required TResult Function( NotFoundFailure value)  notFound,required TResult Function( ValidationFailure value)  validation,required TResult Function( ConflictFailure value)  conflict,required TResult Function( CancelledFailure value)  cancelled,required TResult Function( PhotoAccessFailure value)  photoAccess,required TResult Function( AuthFailure value)  auth,required TResult Function( ChallengeFailure value)  challenge,required TResult Function( CheckInFailure value)  checkIn,required TResult Function( ModerationFailure value)  moderation,required TResult Function( UnknownFailure value)  unknown,}){
final _that = this;
switch (_that) {
case NetworkFailure():
return network(_that);case PermissionFailure():
return permission(_that);case NotFoundFailure():
return notFound(_that);case ValidationFailure():
return validation(_that);case ConflictFailure():
return conflict(_that);case CancelledFailure():
return cancelled(_that);case PhotoAccessFailure():
return photoAccess(_that);case AuthFailure():
return auth(_that);case ChallengeFailure():
return challenge(_that);case CheckInFailure():
return checkIn(_that);case ModerationFailure():
return moderation(_that);case UnknownFailure():
return unknown(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NetworkFailure value)?  network,TResult? Function( PermissionFailure value)?  permission,TResult? Function( NotFoundFailure value)?  notFound,TResult? Function( ValidationFailure value)?  validation,TResult? Function( ConflictFailure value)?  conflict,TResult? Function( CancelledFailure value)?  cancelled,TResult? Function( PhotoAccessFailure value)?  photoAccess,TResult? Function( AuthFailure value)?  auth,TResult? Function( ChallengeFailure value)?  challenge,TResult? Function( CheckInFailure value)?  checkIn,TResult? Function( ModerationFailure value)?  moderation,TResult? Function( UnknownFailure value)?  unknown,}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case PermissionFailure() when permission != null:
return permission(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case ValidationFailure() when validation != null:
return validation(_that);case ConflictFailure() when conflict != null:
return conflict(_that);case CancelledFailure() when cancelled != null:
return cancelled(_that);case PhotoAccessFailure() when photoAccess != null:
return photoAccess(_that);case AuthFailure() when auth != null:
return auth(_that);case ChallengeFailure() when challenge != null:
return challenge(_that);case CheckInFailure() when checkIn != null:
return checkIn(_that);case ModerationFailure() when moderation != null:
return moderation(_that);case UnknownFailure() when unknown != null:
return unknown(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? message)?  network,TResult Function( String? message)?  permission,TResult Function( String? message)?  notFound,TResult Function( String? message)?  validation,TResult Function( String? message)?  conflict,TResult Function( String? message)?  cancelled,TResult Function( String? message)?  photoAccess,TResult Function( AuthErrorCode code,  String? message)?  auth,TResult Function( ChallengeErrorCode code,  String? field,  String? userId,  String? challengeId,  String? message)?  challenge,TResult Function( CheckInErrorCode code,  String? mediaId,  String? field,  String? message)?  checkIn,TResult Function( ModerationErrorCode code,  String? field,  String? message)?  moderation,TResult Function( String? message)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that.message);case PermissionFailure() when permission != null:
return permission(_that.message);case NotFoundFailure() when notFound != null:
return notFound(_that.message);case ValidationFailure() when validation != null:
return validation(_that.message);case ConflictFailure() when conflict != null:
return conflict(_that.message);case CancelledFailure() when cancelled != null:
return cancelled(_that.message);case PhotoAccessFailure() when photoAccess != null:
return photoAccess(_that.message);case AuthFailure() when auth != null:
return auth(_that.code,_that.message);case ChallengeFailure() when challenge != null:
return challenge(_that.code,_that.field,_that.userId,_that.challengeId,_that.message);case CheckInFailure() when checkIn != null:
return checkIn(_that.code,_that.mediaId,_that.field,_that.message);case ModerationFailure() when moderation != null:
return moderation(_that.code,_that.field,_that.message);case UnknownFailure() when unknown != null:
return unknown(_that.message);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? message)  network,required TResult Function( String? message)  permission,required TResult Function( String? message)  notFound,required TResult Function( String? message)  validation,required TResult Function( String? message)  conflict,required TResult Function( String? message)  cancelled,required TResult Function( String? message)  photoAccess,required TResult Function( AuthErrorCode code,  String? message)  auth,required TResult Function( ChallengeErrorCode code,  String? field,  String? userId,  String? challengeId,  String? message)  challenge,required TResult Function( CheckInErrorCode code,  String? mediaId,  String? field,  String? message)  checkIn,required TResult Function( ModerationErrorCode code,  String? field,  String? message)  moderation,required TResult Function( String? message)  unknown,}) {final _that = this;
switch (_that) {
case NetworkFailure():
return network(_that.message);case PermissionFailure():
return permission(_that.message);case NotFoundFailure():
return notFound(_that.message);case ValidationFailure():
return validation(_that.message);case ConflictFailure():
return conflict(_that.message);case CancelledFailure():
return cancelled(_that.message);case PhotoAccessFailure():
return photoAccess(_that.message);case AuthFailure():
return auth(_that.code,_that.message);case ChallengeFailure():
return challenge(_that.code,_that.field,_that.userId,_that.challengeId,_that.message);case CheckInFailure():
return checkIn(_that.code,_that.mediaId,_that.field,_that.message);case ModerationFailure():
return moderation(_that.code,_that.field,_that.message);case UnknownFailure():
return unknown(_that.message);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? message)?  network,TResult? Function( String? message)?  permission,TResult? Function( String? message)?  notFound,TResult? Function( String? message)?  validation,TResult? Function( String? message)?  conflict,TResult? Function( String? message)?  cancelled,TResult? Function( String? message)?  photoAccess,TResult? Function( AuthErrorCode code,  String? message)?  auth,TResult? Function( ChallengeErrorCode code,  String? field,  String? userId,  String? challengeId,  String? message)?  challenge,TResult? Function( CheckInErrorCode code,  String? mediaId,  String? field,  String? message)?  checkIn,TResult? Function( ModerationErrorCode code,  String? field,  String? message)?  moderation,TResult? Function( String? message)?  unknown,}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that.message);case PermissionFailure() when permission != null:
return permission(_that.message);case NotFoundFailure() when notFound != null:
return notFound(_that.message);case ValidationFailure() when validation != null:
return validation(_that.message);case ConflictFailure() when conflict != null:
return conflict(_that.message);case CancelledFailure() when cancelled != null:
return cancelled(_that.message);case PhotoAccessFailure() when photoAccess != null:
return photoAccess(_that.message);case AuthFailure() when auth != null:
return auth(_that.code,_that.message);case ChallengeFailure() when challenge != null:
return challenge(_that.code,_that.field,_that.userId,_that.challengeId,_that.message);case CheckInFailure() when checkIn != null:
return checkIn(_that.code,_that.mediaId,_that.field,_that.message);case ModerationFailure() when moderation != null:
return moderation(_that.code,_that.field,_that.message);case UnknownFailure() when unknown != null:
return unknown(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class NetworkFailure implements Failure {
  const NetworkFailure({this.message});
  

@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NetworkFailureCopyWith<NetworkFailure> get copyWith => _$NetworkFailureCopyWithImpl<NetworkFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.network(message: $message)';
}


}

/// @nodoc
abstract mixin class $NetworkFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $NetworkFailureCopyWith(NetworkFailure value, $Res Function(NetworkFailure) _then) = _$NetworkFailureCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$NetworkFailureCopyWithImpl<$Res>
    implements $NetworkFailureCopyWith<$Res> {
  _$NetworkFailureCopyWithImpl(this._self, this._then);

  final NetworkFailure _self;
  final $Res Function(NetworkFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(NetworkFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PermissionFailure implements Failure {
  const PermissionFailure({this.message});
  

@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PermissionFailureCopyWith<PermissionFailure> get copyWith => _$PermissionFailureCopyWithImpl<PermissionFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PermissionFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.permission(message: $message)';
}


}

/// @nodoc
abstract mixin class $PermissionFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $PermissionFailureCopyWith(PermissionFailure value, $Res Function(PermissionFailure) _then) = _$PermissionFailureCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$PermissionFailureCopyWithImpl<$Res>
    implements $PermissionFailureCopyWith<$Res> {
  _$PermissionFailureCopyWithImpl(this._self, this._then);

  final PermissionFailure _self;
  final $Res Function(PermissionFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(PermissionFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class NotFoundFailure implements Failure {
  const NotFoundFailure({this.message});
  

@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotFoundFailureCopyWith<NotFoundFailure> get copyWith => _$NotFoundFailureCopyWithImpl<NotFoundFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotFoundFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.notFound(message: $message)';
}


}

/// @nodoc
abstract mixin class $NotFoundFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $NotFoundFailureCopyWith(NotFoundFailure value, $Res Function(NotFoundFailure) _then) = _$NotFoundFailureCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$NotFoundFailureCopyWithImpl<$Res>
    implements $NotFoundFailureCopyWith<$Res> {
  _$NotFoundFailureCopyWithImpl(this._self, this._then);

  final NotFoundFailure _self;
  final $Res Function(NotFoundFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(NotFoundFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ValidationFailure implements Failure {
  const ValidationFailure({this.message});
  

@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ValidationFailureCopyWith<ValidationFailure> get copyWith => _$ValidationFailureCopyWithImpl<ValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ValidationFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.validation(message: $message)';
}


}

/// @nodoc
abstract mixin class $ValidationFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ValidationFailureCopyWith(ValidationFailure value, $Res Function(ValidationFailure) _then) = _$ValidationFailureCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$ValidationFailureCopyWithImpl<$Res>
    implements $ValidationFailureCopyWith<$Res> {
  _$ValidationFailureCopyWithImpl(this._self, this._then);

  final ValidationFailure _self;
  final $Res Function(ValidationFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(ValidationFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ConflictFailure implements Failure {
  const ConflictFailure({this.message});
  

@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConflictFailureCopyWith<ConflictFailure> get copyWith => _$ConflictFailureCopyWithImpl<ConflictFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConflictFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.conflict(message: $message)';
}


}

/// @nodoc
abstract mixin class $ConflictFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ConflictFailureCopyWith(ConflictFailure value, $Res Function(ConflictFailure) _then) = _$ConflictFailureCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$ConflictFailureCopyWithImpl<$Res>
    implements $ConflictFailureCopyWith<$Res> {
  _$ConflictFailureCopyWithImpl(this._self, this._then);

  final ConflictFailure _self;
  final $Res Function(ConflictFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(ConflictFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class CancelledFailure implements Failure {
  const CancelledFailure({this.message});
  

@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelledFailureCopyWith<CancelledFailure> get copyWith => _$CancelledFailureCopyWithImpl<CancelledFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelledFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.cancelled(message: $message)';
}


}

/// @nodoc
abstract mixin class $CancelledFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $CancelledFailureCopyWith(CancelledFailure value, $Res Function(CancelledFailure) _then) = _$CancelledFailureCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$CancelledFailureCopyWithImpl<$Res>
    implements $CancelledFailureCopyWith<$Res> {
  _$CancelledFailureCopyWithImpl(this._self, this._then);

  final CancelledFailure _self;
  final $Res Function(CancelledFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(CancelledFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PhotoAccessFailure implements Failure {
  const PhotoAccessFailure({this.message});
  

@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoAccessFailureCopyWith<PhotoAccessFailure> get copyWith => _$PhotoAccessFailureCopyWithImpl<PhotoAccessFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoAccessFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.photoAccess(message: $message)';
}


}

/// @nodoc
abstract mixin class $PhotoAccessFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $PhotoAccessFailureCopyWith(PhotoAccessFailure value, $Res Function(PhotoAccessFailure) _then) = _$PhotoAccessFailureCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$PhotoAccessFailureCopyWithImpl<$Res>
    implements $PhotoAccessFailureCopyWith<$Res> {
  _$PhotoAccessFailureCopyWithImpl(this._self, this._then);

  final PhotoAccessFailure _self;
  final $Res Function(PhotoAccessFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(PhotoAccessFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class AuthFailure implements Failure {
  const AuthFailure(this.code, {this.message});
  

 final  AuthErrorCode code;
@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthFailureCopyWith<AuthFailure> get copyWith => _$AuthFailureCopyWithImpl<AuthFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,message);
}

@override
String toString() {
    return 'Failure.auth(code: $code, message: $message)';
}


}

/// @nodoc
abstract mixin class $AuthFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $AuthFailureCopyWith(AuthFailure value, $Res Function(AuthFailure) _then) = _$AuthFailureCopyWithImpl;
@override @useResult
$Res call({
 AuthErrorCode code, String? message
});




}
/// @nodoc
class _$AuthFailureCopyWithImpl<$Res>
    implements $AuthFailureCopyWith<$Res> {
  _$AuthFailureCopyWithImpl(this._self, this._then);

  final AuthFailure _self;
  final $Res Function(AuthFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = freezed,}) {
  return _then(AuthFailure(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as AuthErrorCode,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ChallengeFailure implements Failure {
  const ChallengeFailure(this.code, {this.field, this.userId, this.challengeId, this.message});
  

 final  ChallengeErrorCode code;
 final  String? field;
 final  String? userId;
 final  String? challengeId;
@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeFailureCopyWith<ChallengeFailure> get copyWith => _$ChallengeFailureCopyWithImpl<ChallengeFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.field, field) || other.field == field)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,field,userId,challengeId,message);
}

@override
String toString() {
    return 'Failure.challenge(code: $code, field: $field, userId: $userId, challengeId: $challengeId, message: $message)';
}


}

/// @nodoc
abstract mixin class $ChallengeFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ChallengeFailureCopyWith(ChallengeFailure value, $Res Function(ChallengeFailure) _then) = _$ChallengeFailureCopyWithImpl;
@override @useResult
$Res call({
 ChallengeErrorCode code, String? field, String? userId, String? challengeId, String? message
});




}
/// @nodoc
class _$ChallengeFailureCopyWithImpl<$Res>
    implements $ChallengeFailureCopyWith<$Res> {
  _$ChallengeFailureCopyWithImpl(this._self, this._then);

  final ChallengeFailure _self;
  final $Res Function(ChallengeFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? field = freezed,Object? userId = freezed,Object? challengeId = freezed,Object? message = freezed,}) {
  return _then(ChallengeFailure(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as ChallengeErrorCode,field: freezed == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String?,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,challengeId: freezed == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class CheckInFailure implements Failure {
  const CheckInFailure(this.code, {this.mediaId, this.field, this.message});
  

 final  CheckInErrorCode code;
 final  String? mediaId;
 final  String? field;
@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInFailureCopyWith<CheckInFailure> get copyWith => _$CheckInFailureCopyWithImpl<CheckInFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.mediaId, mediaId) || other.mediaId == mediaId)&&(identical(other.field, field) || other.field == field)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,mediaId,field,message);
}

@override
String toString() {
    return 'Failure.checkIn(code: $code, mediaId: $mediaId, field: $field, message: $message)';
}


}

/// @nodoc
abstract mixin class $CheckInFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $CheckInFailureCopyWith(CheckInFailure value, $Res Function(CheckInFailure) _then) = _$CheckInFailureCopyWithImpl;
@override @useResult
$Res call({
 CheckInErrorCode code, String? mediaId, String? field, String? message
});




}
/// @nodoc
class _$CheckInFailureCopyWithImpl<$Res>
    implements $CheckInFailureCopyWith<$Res> {
  _$CheckInFailureCopyWithImpl(this._self, this._then);

  final CheckInFailure _self;
  final $Res Function(CheckInFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? mediaId = freezed,Object? field = freezed,Object? message = freezed,}) {
  return _then(CheckInFailure(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as CheckInErrorCode,mediaId: freezed == mediaId ? _self.mediaId : mediaId // ignore: cast_nullable_to_non_nullable
as String?,field: freezed == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ModerationFailure implements Failure {
  const ModerationFailure(this.code, {this.field, this.message});
  

 final  ModerationErrorCode code;
 final  String? field;
@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModerationFailureCopyWith<ModerationFailure> get copyWith => _$ModerationFailureCopyWithImpl<ModerationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.field, field) || other.field == field)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,field,message);
}

@override
String toString() {
    return 'Failure.moderation(code: $code, field: $field, message: $message)';
}


}

/// @nodoc
abstract mixin class $ModerationFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ModerationFailureCopyWith(ModerationFailure value, $Res Function(ModerationFailure) _then) = _$ModerationFailureCopyWithImpl;
@override @useResult
$Res call({
 ModerationErrorCode code, String? field, String? message
});




}
/// @nodoc
class _$ModerationFailureCopyWithImpl<$Res>
    implements $ModerationFailureCopyWith<$Res> {
  _$ModerationFailureCopyWithImpl(this._self, this._then);

  final ModerationFailure _self;
  final $Res Function(ModerationFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? field = freezed,Object? message = freezed,}) {
  return _then(ModerationFailure(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as ModerationErrorCode,field: freezed == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class UnknownFailure implements Failure {
  const UnknownFailure({this.message});
  

@override final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnknownFailureCopyWith<UnknownFailure> get copyWith => _$UnknownFailureCopyWithImpl<UnknownFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.unknown(message: $message)';
}


}

/// @nodoc
abstract mixin class $UnknownFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnknownFailureCopyWith(UnknownFailure value, $Res Function(UnknownFailure) _then) = _$UnknownFailureCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$UnknownFailureCopyWithImpl<$Res>
    implements $UnknownFailureCopyWith<$Res> {
  _$UnknownFailureCopyWithImpl(this._self, this._then);

  final UnknownFailure _self;
  final $Res Function(UnknownFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(UnknownFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
