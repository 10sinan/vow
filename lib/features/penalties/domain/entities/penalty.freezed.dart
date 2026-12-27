// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'penalty.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Penalty {

 String get id; String get challengeId; String get userId; String get checkInId; PenaltyReason get reason; PenaltyType get type; int get points; PenaltyStatus get status;/// The task, unless it only costs points.
 String? get socialText; List<String> get proofMediaIds; String? get resolvedBy; DateTime? get resolvedAt; String? get waiveReason; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of Penalty
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PenaltyCopyWith<Penalty> get copyWith => _$PenaltyCopyWithImpl<Penalty>(this as Penalty, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Penalty;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Penalty&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.checkInId, _this.checkInId) || other.checkInId == _this.checkInId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.socialText, _this.socialText) || other.socialText == _this.socialText)&&const DeepCollectionEquality().equals(other.proofMediaIds, _this.proofMediaIds)&&(identical(other.resolvedBy, _this.resolvedBy) || other.resolvedBy == _this.resolvedBy)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt)&&(identical(other.waiveReason, _this.waiveReason) || other.waiveReason == _this.waiveReason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Penalty;
  return Object.hash(runtimeType,_this.id,_this.challengeId,_this.userId,_this.checkInId,_this.reason,_this.type,_this.points,_this.status,_this.socialText,const DeepCollectionEquality().hash(_this.proofMediaIds),_this.resolvedBy,_this.resolvedAt,_this.waiveReason,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Penalty;
  return 'Penalty(id: ${_this.id}, challengeId: ${_this.challengeId}, userId: ${_this.userId}, checkInId: ${_this.checkInId}, reason: ${_this.reason}, type: ${_this.type}, points: ${_this.points}, status: ${_this.status}, socialText: ${_this.socialText}, proofMediaIds: ${_this.proofMediaIds}, resolvedBy: ${_this.resolvedBy}, resolvedAt: ${_this.resolvedAt}, waiveReason: ${_this.waiveReason}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PenaltyCopyWith<$Res>  {
  factory $PenaltyCopyWith(Penalty value, $Res Function(Penalty) _then) = _$PenaltyCopyWithImpl;
@useResult
$Res call({
 String id, String challengeId, String userId, String checkInId, PenaltyReason reason, PenaltyType type, int points, PenaltyStatus status, String? socialText, List<String> proofMediaIds, String? resolvedBy, DateTime? resolvedAt, String? waiveReason, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$PenaltyCopyWithImpl<$Res>
    implements $PenaltyCopyWith<$Res> {
  _$PenaltyCopyWithImpl(this._self, this._then);

  final Penalty _self;
  final $Res Function(Penalty) _then;

/// Create a copy of Penalty
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? challengeId = null,Object? userId = null,Object? checkInId = null,Object? reason = null,Object? type = null,Object? points = null,Object? status = null,Object? socialText = freezed,Object? proofMediaIds = null,Object? resolvedBy = freezed,Object? resolvedAt = freezed,Object? waiveReason = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(Penalty(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,checkInId: null == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as PenaltyReason,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PenaltyType,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PenaltyStatus,socialText: freezed == socialText ? _self.socialText : socialText // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [Penalty].
extension PenaltyPatterns on Penalty {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Penalty value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Penalty() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Penalty value)  $default,){
final _that = this;
switch (_that) {
case _Penalty():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Penalty value)?  $default,){
final _that = this;
switch (_that) {
case _Penalty() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String challengeId,  String userId,  String checkInId,  PenaltyReason reason,  PenaltyType type,  int points,  PenaltyStatus status,  String? socialText,  List<String> proofMediaIds,  String? resolvedBy,  DateTime? resolvedAt,  String? waiveReason,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Penalty() when $default != null:
return $default(_that.id,_that.challengeId,_that.userId,_that.checkInId,_that.reason,_that.type,_that.points,_that.status,_that.socialText,_that.proofMediaIds,_that.resolvedBy,_that.resolvedAt,_that.waiveReason,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String challengeId,  String userId,  String checkInId,  PenaltyReason reason,  PenaltyType type,  int points,  PenaltyStatus status,  String? socialText,  List<String> proofMediaIds,  String? resolvedBy,  DateTime? resolvedAt,  String? waiveReason,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Penalty():
return $default(_that.id,_that.challengeId,_that.userId,_that.checkInId,_that.reason,_that.type,_that.points,_that.status,_that.socialText,_that.proofMediaIds,_that.resolvedBy,_that.resolvedAt,_that.waiveReason,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String challengeId,  String userId,  String checkInId,  PenaltyReason reason,  PenaltyType type,  int points,  PenaltyStatus status,  String? socialText,  List<String> proofMediaIds,  String? resolvedBy,  DateTime? resolvedAt,  String? waiveReason,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Penalty() when $default != null:
return $default(_that.id,_that.challengeId,_that.userId,_that.checkInId,_that.reason,_that.type,_that.points,_that.status,_that.socialText,_that.proofMediaIds,_that.resolvedBy,_that.resolvedAt,_that.waiveReason,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Penalty extends Penalty {
  const _Penalty({required this.id, required this.challengeId, required this.userId, required this.checkInId, required this.reason, required this.type, required this.points, required this.status, this.socialText,  List<String> proofMediaIds = const <String>[], this.resolvedBy, this.resolvedAt, this.waiveReason, this.createdAt, this.updatedAt}): _proofMediaIds = proofMediaIds,super._();
  

@override final  String id;
@override final  String challengeId;
@override final  String userId;
@override final  String checkInId;
@override final  PenaltyReason reason;
@override final  PenaltyType type;
@override final  int points;
@override final  PenaltyStatus status;
/// The task, unless it only costs points.
@override final  String? socialText;
 final  List<String> _proofMediaIds;
@override@JsonKey() List<String> get proofMediaIds {
  if (_proofMediaIds is EqualUnmodifiableListView) return _proofMediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proofMediaIds);
}

@override final  String? resolvedBy;
@override final  DateTime? resolvedAt;
@override final  String? waiveReason;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of Penalty
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PenaltyCopyWith<_Penalty> get copyWith => __$PenaltyCopyWithImpl<_Penalty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Penalty&&(identical(other.id, id) || other.id == id)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.checkInId, checkInId) || other.checkInId == checkInId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.type, type) || other.type == type)&&(identical(other.points, points) || other.points == points)&&(identical(other.status, status) || other.status == status)&&(identical(other.socialText, socialText) || other.socialText == socialText)&&const DeepCollectionEquality().equals(other.proofMediaIds, _proofMediaIds)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.waiveReason, waiveReason) || other.waiveReason == waiveReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,challengeId,userId,checkInId,reason,type,points,status,socialText,const DeepCollectionEquality().hash(_proofMediaIds),resolvedBy,resolvedAt,waiveReason,createdAt,updatedAt);
}

@override
String toString() {
    return 'Penalty(id: $id, challengeId: $challengeId, userId: $userId, checkInId: $checkInId, reason: $reason, type: $type, points: $points, status: $status, socialText: $socialText, proofMediaIds: $proofMediaIds, resolvedBy: $resolvedBy, resolvedAt: $resolvedAt, waiveReason: $waiveReason, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PenaltyCopyWith<$Res> implements $PenaltyCopyWith<$Res> {
  factory _$PenaltyCopyWith(_Penalty value, $Res Function(_Penalty) _then) = __$PenaltyCopyWithImpl;
@override @useResult
$Res call({
 String id, String challengeId, String userId, String checkInId, PenaltyReason reason, PenaltyType type, int points, PenaltyStatus status, String? socialText, List<String> proofMediaIds, String? resolvedBy, DateTime? resolvedAt, String? waiveReason, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$PenaltyCopyWithImpl<$Res>
    implements _$PenaltyCopyWith<$Res> {
  __$PenaltyCopyWithImpl(this._self, this._then);

  final _Penalty _self;
  final $Res Function(_Penalty) _then;

/// Create a copy of Penalty
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? challengeId = null,Object? userId = null,Object? checkInId = null,Object? reason = null,Object? type = null,Object? points = null,Object? status = null,Object? socialText = freezed,Object? proofMediaIds = null,Object? resolvedBy = freezed,Object? resolvedAt = freezed,Object? waiveReason = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_Penalty(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,checkInId: null == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as PenaltyReason,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PenaltyType,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PenaltyStatus,socialText: freezed == socialText ? _self.socialText : socialText // ignore: cast_nullable_to_non_nullable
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
