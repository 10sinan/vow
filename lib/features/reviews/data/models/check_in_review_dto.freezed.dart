// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'check_in_review_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CheckInReviewDto {

 String get id; String get reviewerId; String get decision; String? get reason;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of CheckInReviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInReviewDtoCopyWith<CheckInReviewDto> get copyWith => _$CheckInReviewDtoCopyWithImpl<CheckInReviewDto>(this as CheckInReviewDto, _$identity);

  /// Serializes this CheckInReviewDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CheckInReviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInReviewDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.reviewerId, _this.reviewerId) || other.reviewerId == _this.reviewerId)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckInReviewDto;
  return Object.hash(runtimeType,_this.id,_this.reviewerId,_this.decision,_this.reason,_this.createdAt);
}

@override
String toString() {
  final _this = this as CheckInReviewDto;
  return 'CheckInReviewDto(id: ${_this.id}, reviewerId: ${_this.reviewerId}, decision: ${_this.decision}, reason: ${_this.reason}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CheckInReviewDtoCopyWith<$Res>  {
  factory $CheckInReviewDtoCopyWith(CheckInReviewDto value, $Res Function(CheckInReviewDto) _then) = _$CheckInReviewDtoCopyWithImpl;
@useResult
$Res call({
 String id, String reviewerId, String decision, String? reason,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class _$CheckInReviewDtoCopyWithImpl<$Res>
    implements $CheckInReviewDtoCopyWith<$Res> {
  _$CheckInReviewDtoCopyWithImpl(this._self, this._then);

  final CheckInReviewDto _self;
  final $Res Function(CheckInReviewDto) _then;

/// Create a copy of CheckInReviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reviewerId = null,Object? decision = null,Object? reason = freezed,Object? createdAt = freezed,}) {
  return _then(CheckInReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reviewerId: null == reviewerId ? _self.reviewerId : reviewerId // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckInReviewDto].
extension CheckInReviewDtoPatterns on CheckInReviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckInReviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckInReviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckInReviewDto value)  $default,){
final _that = this;
switch (_that) {
case _CheckInReviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckInReviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _CheckInReviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String reviewerId,  String decision,  String? reason, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckInReviewDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String reviewerId,  String decision,  String? reason, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _CheckInReviewDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String reviewerId,  String decision,  String? reason, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CheckInReviewDto() when $default != null:
return $default(_that.id,_that.reviewerId,_that.decision,_that.reason,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckInReviewDto extends CheckInReviewDto {
  const _CheckInReviewDto({required this.id, required this.reviewerId, required this.decision, this.reason, @TimestampConverter() this.createdAt}): super._();
  factory _CheckInReviewDto.fromJson(Map<String, dynamic> json) => _$CheckInReviewDtoFromJson(json);

@override final  String id;
@override final  String reviewerId;
@override final  String decision;
@override final  String? reason;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of CheckInReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInReviewDtoCopyWith<_CheckInReviewDto> get copyWith => __$CheckInReviewDtoCopyWithImpl<_CheckInReviewDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckInReviewDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckInReviewDto&&(identical(other.id, id) || other.id == id)&&(identical(other.reviewerId, reviewerId) || other.reviewerId == reviewerId)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,reviewerId,decision,reason,createdAt);
}

@override
String toString() {
    return 'CheckInReviewDto(id: $id, reviewerId: $reviewerId, decision: $decision, reason: $reason, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CheckInReviewDtoCopyWith<$Res> implements $CheckInReviewDtoCopyWith<$Res> {
  factory _$CheckInReviewDtoCopyWith(_CheckInReviewDto value, $Res Function(_CheckInReviewDto) _then) = __$CheckInReviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String reviewerId, String decision, String? reason,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class __$CheckInReviewDtoCopyWithImpl<$Res>
    implements _$CheckInReviewDtoCopyWith<$Res> {
  __$CheckInReviewDtoCopyWithImpl(this._self, this._then);

  final _CheckInReviewDto _self;
  final $Res Function(_CheckInReviewDto) _then;

/// Create a copy of CheckInReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? reviewerId = null,Object? decision = null,Object? reason = freezed,Object? createdAt = freezed,}) {
  return _then(_CheckInReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,reviewerId: null == reviewerId ? _self.reviewerId : reviewerId // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
