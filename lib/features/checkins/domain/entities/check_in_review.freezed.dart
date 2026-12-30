// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'check_in_review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CheckInReview {

 String get id;/// The player for an appeal, `system` for an automatic result, `admin` for
/// a removal: nobody learns which one it was.
 String get reviewerId; ReviewDecision get decision; String? get reason; DateTime? get createdAt;
/// Create a copy of CheckInReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInReviewCopyWith<CheckInReview> get copyWith => _$CheckInReviewCopyWithImpl<CheckInReview>(this as CheckInReview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckInReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.reviewerId, _this.reviewerId) || other.reviewerId == _this.reviewerId)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as CheckInReview;
  return Object.hash(runtimeType,_this.id,_this.reviewerId,_this.decision,_this.reason,_this.createdAt);
}

@override
String toString() {
  final _this = this as CheckInReview;
  return 'CheckInReview(id: ${_this.id}, reviewerId: ${_this.reviewerId}, decision: ${_this.decision}, reason: ${_this.reason}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CheckInReviewCopyWith<$Res>  {
  factory $CheckInReviewCopyWith(CheckInReview value, $Res Function(CheckInReview) _then) = _$CheckInReviewCopyWithImpl;
@useResult
$Res call({
 String id, String reviewerId, ReviewDecision decision, String? reason, DateTime? createdAt
});




}
/// @nodoc
class _$CheckInReviewCopyWithImpl<$Res>
    implements $CheckInReviewCopyWith<$Res> {
  _$CheckInReviewCopyWithImpl(this._self, this._then);

  final CheckInReview _self;
  final $Res Function(CheckInReview) _then;

/// Create a copy of CheckInReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reviewerId = null,Object? decision = null,Object? reason = freezed,Object? createdAt = freezed,}) {
  return _then(CheckInReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reviewerId: null == reviewerId ? _self.reviewerId : reviewerId // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as ReviewDecision,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckInReview].
extension CheckInReviewPatterns on CheckInReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckInReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckInReview() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckInReview value)  $default,){
final _that = this;
switch (_that) {
case _CheckInReview():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckInReview value)?  $default,){
final _that = this;
switch (_that) {
case _CheckInReview() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String reviewerId,  ReviewDecision decision,  String? reason,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckInReview() when $default != null:
return $default(_that.id,_that.reviewerId,_that.decision,_that.reason,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String reviewerId,  ReviewDecision decision,  String? reason,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _CheckInReview():
return $default(_that.id,_that.reviewerId,_that.decision,_that.reason,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String reviewerId,  ReviewDecision decision,  String? reason,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CheckInReview() when $default != null:
return $default(_that.id,_that.reviewerId,_that.decision,_that.reason,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _CheckInReview implements CheckInReview {
  const _CheckInReview({required this.id, required this.reviewerId, required this.decision, this.reason, this.createdAt});
  

@override final  String id;
/// The player for an appeal, `system` for an automatic result, `admin` for
/// a removal: nobody learns which one it was.
@override final  String reviewerId;
@override final  ReviewDecision decision;
@override final  String? reason;
@override final  DateTime? createdAt;

/// Create a copy of CheckInReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInReviewCopyWith<_CheckInReview> get copyWith => __$CheckInReviewCopyWithImpl<_CheckInReview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckInReview&&(identical(other.id, id) || other.id == id)&&(identical(other.reviewerId, reviewerId) || other.reviewerId == reviewerId)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,reviewerId,decision,reason,createdAt);
}

@override
String toString() {
    return 'CheckInReview(id: $id, reviewerId: $reviewerId, decision: $decision, reason: $reason, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CheckInReviewCopyWith<$Res> implements $CheckInReviewCopyWith<$Res> {
  factory _$CheckInReviewCopyWith(_CheckInReview value, $Res Function(_CheckInReview) _then) = __$CheckInReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String reviewerId, ReviewDecision decision, String? reason, DateTime? createdAt
});




}
/// @nodoc
class __$CheckInReviewCopyWithImpl<$Res>
    implements _$CheckInReviewCopyWith<$Res> {
  __$CheckInReviewCopyWithImpl(this._self, this._then);

  final _CheckInReview _self;
  final $Res Function(_CheckInReview) _then;

/// Create a copy of CheckInReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? reviewerId = null,Object? decision = null,Object? reason = freezed,Object? createdAt = freezed,}) {
  return _then(_CheckInReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reviewerId: null == reviewerId ? _self.reviewerId : reviewerId // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as ReviewDecision,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
