// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'penalty_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PenaltyDto {

 String get id; String get challengeId; String get userId; String get checkInId; String get reason; String get type; String get status; int get points; String? get socialText; List<String> get proofMediaIds; String? get resolvedBy;@TimestampConverter() DateTime? get resolvedAt; String? get waiveReason;@TimestampConverter() DateTime? get createdAt;@TimestampConverter() DateTime? get updatedAt;
/// Create a copy of PenaltyDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PenaltyDtoCopyWith<PenaltyDto> get copyWith => _$PenaltyDtoCopyWithImpl<PenaltyDto>(this as PenaltyDto, _$identity);

  /// Serializes this PenaltyDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PenaltyDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PenaltyDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.checkInId, _this.checkInId) || other.checkInId == _this.checkInId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.socialText, _this.socialText) || other.socialText == _this.socialText)&&const DeepCollectionEquality().equals(other.proofMediaIds, _this.proofMediaIds)&&(identical(other.resolvedBy, _this.resolvedBy) || other.resolvedBy == _this.resolvedBy)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt)&&(identical(other.waiveReason, _this.waiveReason) || other.waiveReason == _this.waiveReason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PenaltyDto;
  return Object.hash(runtimeType,_this.id,_this.challengeId,_this.userId,_this.checkInId,_this.reason,_this.type,_this.status,_this.points,_this.socialText,const DeepCollectionEquality().hash(_this.proofMediaIds),_this.resolvedBy,_this.resolvedAt,_this.waiveReason,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as PenaltyDto;
  return 'PenaltyDto(id: ${_this.id}, challengeId: ${_this.challengeId}, userId: ${_this.userId}, checkInId: ${_this.checkInId}, reason: ${_this.reason}, type: ${_this.type}, status: ${_this.status}, points: ${_this.points}, socialText: ${_this.socialText}, proofMediaIds: ${_this.proofMediaIds}, resolvedBy: ${_this.resolvedBy}, resolvedAt: ${_this.resolvedAt}, waiveReason: ${_this.waiveReason}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PenaltyDtoCopyWith<$Res>  {
  factory $PenaltyDtoCopyWith(PenaltyDto value, $Res Function(PenaltyDto) _then) = _$PenaltyDtoCopyWithImpl;
@useResult
$Res call({
 String id, String challengeId, String userId, String checkInId, String reason, String type, String status, int points, String? socialText, List<String> proofMediaIds, String? resolvedBy,@TimestampConverter() DateTime? resolvedAt, String? waiveReason,@TimestampConverter() DateTime? createdAt,@TimestampConverter() DateTime? updatedAt
});




}
/// @nodoc
class _$PenaltyDtoCopyWithImpl<$Res>
    implements $PenaltyDtoCopyWith<$Res> {
  _$PenaltyDtoCopyWithImpl(this._self, this._then);

  final PenaltyDto _self;
  final $Res Function(PenaltyDto) _then;

/// Create a copy of PenaltyDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? challengeId = null,Object? userId = null,Object? checkInId = null,Object? reason = null,Object? type = null,Object? status = null,Object? points = null,Object? socialText = freezed,Object? proofMediaIds = null,Object? resolvedBy = freezed,Object? resolvedAt = freezed,Object? waiveReason = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(PenaltyDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,checkInId: null == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,socialText: freezed == socialText ? _self.socialText : socialText // ignore: cast_nullable_to_non_nullable
as String?,proofMediaIds: null == proofMediaIds ? _self.proofMediaIds : proofMediaIds // ignore: cast_nullable_to_non_nullable
as List<String>,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,waiveReason: freezed == waiveReason ? _self.waiveReason : waiveReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PenaltyDto].
extension PenaltyDtoPatterns on PenaltyDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PenaltyDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PenaltyDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PenaltyDto value)  $default,){
final _that = this;
switch (_that) {
case _PenaltyDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PenaltyDto value)?  $default,){
final _that = this;
switch (_that) {
case _PenaltyDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String challengeId,  String userId,  String checkInId,  String reason,  String type,  String status,  int points,  String? socialText,  List<String> proofMediaIds,  String? resolvedBy, @TimestampConverter()  DateTime? resolvedAt,  String? waiveReason, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PenaltyDto() when $default != null:
return $default(_that.id,_that.challengeId,_that.userId,_that.checkInId,_that.reason,_that.type,_that.status,_that.points,_that.socialText,_that.proofMediaIds,_that.resolvedBy,_that.resolvedAt,_that.waiveReason,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String challengeId,  String userId,  String checkInId,  String reason,  String type,  String status,  int points,  String? socialText,  List<String> proofMediaIds,  String? resolvedBy, @TimestampConverter()  DateTime? resolvedAt,  String? waiveReason, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PenaltyDto():
return $default(_that.id,_that.challengeId,_that.userId,_that.checkInId,_that.reason,_that.type,_that.status,_that.points,_that.socialText,_that.proofMediaIds,_that.resolvedBy,_that.resolvedAt,_that.waiveReason,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String challengeId,  String userId,  String checkInId,  String reason,  String type,  String status,  int points,  String? socialText,  List<String> proofMediaIds,  String? resolvedBy, @TimestampConverter()  DateTime? resolvedAt,  String? waiveReason, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PenaltyDto() when $default != null:
return $default(_that.id,_that.challengeId,_that.userId,_that.checkInId,_that.reason,_that.type,_that.status,_that.points,_that.socialText,_that.proofMediaIds,_that.resolvedBy,_that.resolvedAt,_that.waiveReason,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PenaltyDto extends PenaltyDto {
  const _PenaltyDto({required this.id, required this.challengeId, required this.userId, required this.checkInId, required this.reason, required this.type, required this.status, this.points = 0, this.socialText,  List<String> proofMediaIds = const <String>[], this.resolvedBy, @TimestampConverter() this.resolvedAt, this.waiveReason, @TimestampConverter() this.createdAt, @TimestampConverter() this.updatedAt}): _proofMediaIds = proofMediaIds,super._();
  factory _PenaltyDto.fromJson(Map<String, dynamic> json) => _$PenaltyDtoFromJson(json);

@override final  String id;
@override final  String challengeId;
@override final  String userId;
@override final  String checkInId;
@override final  String reason;
@override final  String type;
@override final  String status;
@override@JsonKey() final  int points;
@override final  String? socialText;
 final  List<String> _proofMediaIds;
@override@JsonKey() List<String> get proofMediaIds {
  if (_proofMediaIds is EqualUnmodifiableListView) return _proofMediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proofMediaIds);
}

@override final  String? resolvedBy;
@override@TimestampConverter() final  DateTime? resolvedAt;
@override final  String? waiveReason;
@override@TimestampConverter() final  DateTime? createdAt;
@override@TimestampConverter() final  DateTime? updatedAt;

/// Create a copy of PenaltyDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PenaltyDtoCopyWith<_PenaltyDto> get copyWith => __$PenaltyDtoCopyWithImpl<_PenaltyDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PenaltyDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PenaltyDto&&(identical(other.id, id) || other.id == id)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.checkInId, checkInId) || other.checkInId == checkInId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.points, points) || other.points == points)&&(identical(other.socialText, socialText) || other.socialText == socialText)&&const DeepCollectionEquality().equals(other.proofMediaIds, _proofMediaIds)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.waiveReason, waiveReason) || other.waiveReason == waiveReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,challengeId,userId,checkInId,reason,type,status,points,socialText,const DeepCollectionEquality().hash(_proofMediaIds),resolvedBy,resolvedAt,waiveReason,createdAt,updatedAt);
}

@override
String toString() {
    return 'PenaltyDto(id: $id, challengeId: $challengeId, userId: $userId, checkInId: $checkInId, reason: $reason, type: $type, status: $status, points: $points, socialText: $socialText, proofMediaIds: $proofMediaIds, resolvedBy: $resolvedBy, resolvedAt: $resolvedAt, waiveReason: $waiveReason, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PenaltyDtoCopyWith<$Res> implements $PenaltyDtoCopyWith<$Res> {
  factory _$PenaltyDtoCopyWith(_PenaltyDto value, $Res Function(_PenaltyDto) _then) = __$PenaltyDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String challengeId, String userId, String checkInId, String reason, String type, String status, int points, String? socialText, List<String> proofMediaIds, String? resolvedBy,@TimestampConverter() DateTime? resolvedAt, String? waiveReason,@TimestampConverter() DateTime? createdAt,@TimestampConverter() DateTime? updatedAt
});




}
/// @nodoc
class __$PenaltyDtoCopyWithImpl<$Res>
    implements _$PenaltyDtoCopyWith<$Res> {
  __$PenaltyDtoCopyWithImpl(this._self, this._then);

  final _PenaltyDto _self;
  final $Res Function(_PenaltyDto) _then;

/// Create a copy of PenaltyDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? challengeId = null,Object? userId = null,Object? checkInId = null,Object? reason = null,Object? type = null,Object? status = null,Object? points = null,Object? socialText = freezed,Object? proofMediaIds = null,Object? resolvedBy = freezed,Object? resolvedAt = freezed,Object? waiveReason = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_PenaltyDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,checkInId: null == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,socialText: freezed == socialText ? _self.socialText : socialText // ignore: cast_nullable_to_non_nullable
as String?,proofMediaIds: null == proofMediaIds ? _self._proofMediaIds : proofMediaIds // ignore: cast_nullable_to_non_nullable
as List<String>,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,waiveReason: freezed == waiveReason ? _self.waiveReason : waiveReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
