// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'friendship_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FriendshipDto {

 String get requesterId; String get addresseeId; String get status; String? get blockedBy;@TimestampConverter() DateTime? get updatedAt;
/// Create a copy of FriendshipDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FriendshipDtoCopyWith<FriendshipDto> get copyWith => _$FriendshipDtoCopyWithImpl<FriendshipDto>(this as FriendshipDto, _$identity);

  /// Serializes this FriendshipDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FriendshipDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FriendshipDto&&(identical(other.requesterId, _this.requesterId) || other.requesterId == _this.requesterId)&&(identical(other.addresseeId, _this.addresseeId) || other.addresseeId == _this.addresseeId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.blockedBy, _this.blockedBy) || other.blockedBy == _this.blockedBy)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FriendshipDto;
  return Object.hash(runtimeType,_this.requesterId,_this.addresseeId,_this.status,_this.blockedBy,_this.updatedAt);
}

@override
String toString() {
  final _this = this as FriendshipDto;
  return 'FriendshipDto(requesterId: ${_this.requesterId}, addresseeId: ${_this.addresseeId}, status: ${_this.status}, blockedBy: ${_this.blockedBy}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $FriendshipDtoCopyWith<$Res>  {
  factory $FriendshipDtoCopyWith(FriendshipDto value, $Res Function(FriendshipDto) _then) = _$FriendshipDtoCopyWithImpl;
@useResult
$Res call({
 String requesterId, String addresseeId, String status, String? blockedBy,@TimestampConverter() DateTime? updatedAt
});




}
/// @nodoc
class _$FriendshipDtoCopyWithImpl<$Res>
    implements $FriendshipDtoCopyWith<$Res> {
  _$FriendshipDtoCopyWithImpl(this._self, this._then);

  final FriendshipDto _self;
  final $Res Function(FriendshipDto) _then;

/// Create a copy of FriendshipDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requesterId = null,Object? addresseeId = null,Object? status = null,Object? blockedBy = freezed,Object? updatedAt = freezed,}) {
  return _then(FriendshipDto(
requesterId: null == requesterId ? _self.requesterId : requesterId // ignore: cast_nullable_to_non_nullable
as String,addresseeId: null == addresseeId ? _self.addresseeId : addresseeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,blockedBy: freezed == blockedBy ? _self.blockedBy : blockedBy // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FriendshipDto].
extension FriendshipDtoPatterns on FriendshipDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FriendshipDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FriendshipDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FriendshipDto value)  $default,){
final _that = this;
switch (_that) {
case _FriendshipDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FriendshipDto value)?  $default,){
final _that = this;
switch (_that) {
case _FriendshipDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String requesterId,  String addresseeId,  String status,  String? blockedBy, @TimestampConverter()  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FriendshipDto() when $default != null:
return $default(_that.requesterId,_that.addresseeId,_that.status,_that.blockedBy,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String requesterId,  String addresseeId,  String status,  String? blockedBy, @TimestampConverter()  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _FriendshipDto():
return $default(_that.requesterId,_that.addresseeId,_that.status,_that.blockedBy,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String requesterId,  String addresseeId,  String status,  String? blockedBy, @TimestampConverter()  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _FriendshipDto() when $default != null:
return $default(_that.requesterId,_that.addresseeId,_that.status,_that.blockedBy,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FriendshipDto extends FriendshipDto {
  const _FriendshipDto({required this.requesterId, required this.addresseeId, required this.status, this.blockedBy, @TimestampConverter() this.updatedAt}): super._();
  factory _FriendshipDto.fromJson(Map<String, dynamic> json) => _$FriendshipDtoFromJson(json);

@override final  String requesterId;
@override final  String addresseeId;
@override final  String status;
@override final  String? blockedBy;
@override@TimestampConverter() final  DateTime? updatedAt;

/// Create a copy of FriendshipDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FriendshipDtoCopyWith<_FriendshipDto> get copyWith => __$FriendshipDtoCopyWithImpl<_FriendshipDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FriendshipDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FriendshipDto&&(identical(other.requesterId, requesterId) || other.requesterId == requesterId)&&(identical(other.addresseeId, addresseeId) || other.addresseeId == addresseeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.blockedBy, blockedBy) || other.blockedBy == blockedBy)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,requesterId,addresseeId,status,blockedBy,updatedAt);
}

@override
String toString() {
    return 'FriendshipDto(requesterId: $requesterId, addresseeId: $addresseeId, status: $status, blockedBy: $blockedBy, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$FriendshipDtoCopyWith<$Res> implements $FriendshipDtoCopyWith<$Res> {
  factory _$FriendshipDtoCopyWith(_FriendshipDto value, $Res Function(_FriendshipDto) _then) = __$FriendshipDtoCopyWithImpl;
@override @useResult
$Res call({
 String requesterId, String addresseeId, String status, String? blockedBy,@TimestampConverter() DateTime? updatedAt
});




}
/// @nodoc
class __$FriendshipDtoCopyWithImpl<$Res>
    implements _$FriendshipDtoCopyWith<$Res> {
  __$FriendshipDtoCopyWithImpl(this._self, this._then);

  final _FriendshipDto _self;
  final $Res Function(_FriendshipDto) _then;

/// Create a copy of FriendshipDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requesterId = null,Object? addresseeId = null,Object? status = null,Object? blockedBy = freezed,Object? updatedAt = freezed,}) {
  return _then(_FriendshipDto(
requesterId: null == requesterId ? _self.requesterId : requesterId // ignore: cast_nullable_to_non_nullable
as String,addresseeId: null == addresseeId ? _self.addresseeId : addresseeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,blockedBy: freezed == blockedBy ? _self.blockedBy : blockedBy // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
