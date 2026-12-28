// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'check_in_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CheckInDto {

 String get id; String get challengeId; String get userId; String get dayKey; String get status; String get revision; String? get note; List<String> get mediaIds;@TimestampConverter() DateTime? get statusDeadline; bool get extraProofUsed; bool get appealUsed; String? get appealReason; String? get lastReviewId;@TimestampConverter() DateTime? get submittedAt; int? get pointsAwarded; Map<String, String> get reactions; int get commentCount;
/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInDtoCopyWith<CheckInDto> get copyWith => _$CheckInDtoCopyWithImpl<CheckInDto>(this as CheckInDto, _$identity);

  /// Serializes this CheckInDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CheckInDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.dayKey, _this.dayKey) || other.dayKey == _this.dayKey)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.revision, _this.revision) || other.revision == _this.revision)&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds)&&(identical(other.statusDeadline, _this.statusDeadline) || other.statusDeadline == _this.statusDeadline)&&(identical(other.extraProofUsed, _this.extraProofUsed) || other.extraProofUsed == _this.extraProofUsed)&&(identical(other.appealUsed, _this.appealUsed) || other.appealUsed == _this.appealUsed)&&(identical(other.appealReason, _this.appealReason) || other.appealReason == _this.appealReason)&&(identical(other.lastReviewId, _this.lastReviewId) || other.lastReviewId == _this.lastReviewId)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.pointsAwarded, _this.pointsAwarded) || other.pointsAwarded == _this.pointsAwarded)&&const DeepCollectionEquality().equals(other.reactions, _this.reactions)&&(identical(other.commentCount, _this.commentCount) || other.commentCount == _this.commentCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckInDto;
  return Object.hash(runtimeType,_this.id,_this.challengeId,_this.userId,_this.dayKey,_this.status,_this.revision,_this.note,const DeepCollectionEquality().hash(_this.mediaIds),_this.statusDeadline,_this.extraProofUsed,_this.appealUsed,_this.appealReason,_this.lastReviewId,_this.submittedAt,_this.pointsAwarded,const DeepCollectionEquality().hash(_this.reactions),_this.commentCount);
}

@override
String toString() {
  final _this = this as CheckInDto;
  return 'CheckInDto(id: ${_this.id}, challengeId: ${_this.challengeId}, userId: ${_this.userId}, dayKey: ${_this.dayKey}, status: ${_this.status}, revision: ${_this.revision}, note: ${_this.note}, mediaIds: ${_this.mediaIds}, statusDeadline: ${_this.statusDeadline}, extraProofUsed: ${_this.extraProofUsed}, appealUsed: ${_this.appealUsed}, appealReason: ${_this.appealReason}, lastReviewId: ${_this.lastReviewId}, submittedAt: ${_this.submittedAt}, pointsAwarded: ${_this.pointsAwarded}, reactions: ${_this.reactions}, commentCount: ${_this.commentCount})';
}


}

/// @nodoc
abstract mixin class $CheckInDtoCopyWith<$Res>  {
  factory $CheckInDtoCopyWith(CheckInDto value, $Res Function(CheckInDto) _then) = _$CheckInDtoCopyWithImpl;
@useResult
$Res call({
 String id, String challengeId, String userId, String dayKey, String status, String revision, String? note, List<String> mediaIds,@TimestampConverter() DateTime? statusDeadline, bool extraProofUsed, bool appealUsed, String? appealReason, String? lastReviewId,@TimestampConverter() DateTime? submittedAt, int? pointsAwarded, Map<String, String> reactions, int commentCount
});




}
/// @nodoc
class _$CheckInDtoCopyWithImpl<$Res>
    implements $CheckInDtoCopyWith<$Res> {
  _$CheckInDtoCopyWithImpl(this._self, this._then);

  final CheckInDto _self;
  final $Res Function(CheckInDto) _then;

/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? challengeId = null,Object? userId = null,Object? dayKey = null,Object? status = null,Object? revision = null,Object? note = freezed,Object? mediaIds = null,Object? statusDeadline = freezed,Object? extraProofUsed = null,Object? appealUsed = null,Object? appealReason = freezed,Object? lastReviewId = freezed,Object? submittedAt = freezed,Object? pointsAwarded = freezed,Object? reactions = null,Object? commentCount = null,}) {
  return _then(CheckInDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,dayKey: null == dayKey ? _self.dayKey : dayKey // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,mediaIds: null == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<String>,statusDeadline: freezed == statusDeadline ? _self.statusDeadline : statusDeadline // ignore: cast_nullable_to_non_nullable
as DateTime?,extraProofUsed: null == extraProofUsed ? _self.extraProofUsed : extraProofUsed // ignore: cast_nullable_to_non_nullable
as bool,appealUsed: null == appealUsed ? _self.appealUsed : appealUsed // ignore: cast_nullable_to_non_nullable
as bool,appealReason: freezed == appealReason ? _self.appealReason : appealReason // ignore: cast_nullable_to_non_nullable
as String?,lastReviewId: freezed == lastReviewId ? _self.lastReviewId : lastReviewId // ignore: cast_nullable_to_non_nullable
as String?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pointsAwarded: freezed == pointsAwarded ? _self.pointsAwarded : pointsAwarded // ignore: cast_nullable_to_non_nullable
as int?,reactions: null == reactions ? _self.reactions : reactions // ignore: cast_nullable_to_non_nullable
as Map<String, String>,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckInDto].
extension CheckInDtoPatterns on CheckInDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckInDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckInDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckInDto value)  $default,){
final _that = this;
switch (_that) {
case _CheckInDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckInDto value)?  $default,){
final _that = this;
switch (_that) {
case _CheckInDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String challengeId,  String userId,  String dayKey,  String status,  String revision,  String? note,  List<String> mediaIds, @TimestampConverter()  DateTime? statusDeadline,  bool extraProofUsed,  bool appealUsed,  String? appealReason,  String? lastReviewId, @TimestampConverter()  DateTime? submittedAt,  int? pointsAwarded,  Map<String, String> reactions,  int commentCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckInDto() when $default != null:
return $default(_that.id,_that.challengeId,_that.userId,_that.dayKey,_that.status,_that.revision,_that.note,_that.mediaIds,_that.statusDeadline,_that.extraProofUsed,_that.appealUsed,_that.appealReason,_that.lastReviewId,_that.submittedAt,_that.pointsAwarded,_that.reactions,_that.commentCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String challengeId,  String userId,  String dayKey,  String status,  String revision,  String? note,  List<String> mediaIds, @TimestampConverter()  DateTime? statusDeadline,  bool extraProofUsed,  bool appealUsed,  String? appealReason,  String? lastReviewId, @TimestampConverter()  DateTime? submittedAt,  int? pointsAwarded,  Map<String, String> reactions,  int commentCount)  $default,) {final _that = this;
switch (_that) {
case _CheckInDto():
return $default(_that.id,_that.challengeId,_that.userId,_that.dayKey,_that.status,_that.revision,_that.note,_that.mediaIds,_that.statusDeadline,_that.extraProofUsed,_that.appealUsed,_that.appealReason,_that.lastReviewId,_that.submittedAt,_that.pointsAwarded,_that.reactions,_that.commentCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String challengeId,  String userId,  String dayKey,  String status,  String revision,  String? note,  List<String> mediaIds, @TimestampConverter()  DateTime? statusDeadline,  bool extraProofUsed,  bool appealUsed,  String? appealReason,  String? lastReviewId, @TimestampConverter()  DateTime? submittedAt,  int? pointsAwarded,  Map<String, String> reactions,  int commentCount)?  $default,) {final _that = this;
switch (_that) {
case _CheckInDto() when $default != null:
return $default(_that.id,_that.challengeId,_that.userId,_that.dayKey,_that.status,_that.revision,_that.note,_that.mediaIds,_that.statusDeadline,_that.extraProofUsed,_that.appealUsed,_that.appealReason,_that.lastReviewId,_that.submittedAt,_that.pointsAwarded,_that.reactions,_that.commentCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckInDto extends CheckInDto {
  const _CheckInDto({required this.id, required this.challengeId, required this.userId, required this.dayKey, required this.status, this.revision = '', this.note,  List<String> mediaIds = const <String>[], @TimestampConverter() this.statusDeadline, this.extraProofUsed = false, this.appealUsed = false, this.appealReason, this.lastReviewId, @TimestampConverter() this.submittedAt, this.pointsAwarded,  Map<String, String> reactions = const <String, String>{}, this.commentCount = 0}): _mediaIds = mediaIds,_reactions = reactions,super._();
  factory _CheckInDto.fromJson(Map<String, dynamic> json) => _$CheckInDtoFromJson(json);

@override final  String id;
@override final  String challengeId;
@override final  String userId;
@override final  String dayKey;
@override final  String status;
@override@JsonKey() final  String revision;
@override final  String? note;
 final  List<String> _mediaIds;
@override@JsonKey() List<String> get mediaIds {
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mediaIds);
}

@override@TimestampConverter() final  DateTime? statusDeadline;
@override@JsonKey() final  bool extraProofUsed;
@override@JsonKey() final  bool appealUsed;
@override final  String? appealReason;
@override final  String? lastReviewId;
@override@TimestampConverter() final  DateTime? submittedAt;
@override final  int? pointsAwarded;
 final  Map<String, String> _reactions;
@override@JsonKey() Map<String, String> get reactions {
  if (_reactions is EqualUnmodifiableMapView) return _reactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_reactions);
}

@override@JsonKey() final  int commentCount;

/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInDtoCopyWith<_CheckInDto> get copyWith => __$CheckInDtoCopyWithImpl<_CheckInDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckInDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckInDto&&(identical(other.id, id) || other.id == id)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.dayKey, dayKey) || other.dayKey == dayKey)&&(identical(other.status, status) || other.status == status)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds)&&(identical(other.statusDeadline, statusDeadline) || other.statusDeadline == statusDeadline)&&(identical(other.extraProofUsed, extraProofUsed) || other.extraProofUsed == extraProofUsed)&&(identical(other.appealUsed, appealUsed) || other.appealUsed == appealUsed)&&(identical(other.appealReason, appealReason) || other.appealReason == appealReason)&&(identical(other.lastReviewId, lastReviewId) || other.lastReviewId == lastReviewId)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.pointsAwarded, pointsAwarded) || other.pointsAwarded == pointsAwarded)&&const DeepCollectionEquality().equals(other.reactions, _reactions)&&(identical(other.commentCount, commentCount) || other.commentCount == commentCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,challengeId,userId,dayKey,status,revision,note,const DeepCollectionEquality().hash(_mediaIds),statusDeadline,extraProofUsed,appealUsed,appealReason,lastReviewId,submittedAt,pointsAwarded,const DeepCollectionEquality().hash(_reactions),commentCount);
}

@override
String toString() {
    return 'CheckInDto(id: $id, challengeId: $challengeId, userId: $userId, dayKey: $dayKey, status: $status, revision: $revision, note: $note, mediaIds: $mediaIds, statusDeadline: $statusDeadline, extraProofUsed: $extraProofUsed, appealUsed: $appealUsed, appealReason: $appealReason, lastReviewId: $lastReviewId, submittedAt: $submittedAt, pointsAwarded: $pointsAwarded, reactions: $reactions, commentCount: $commentCount)';
}


}

/// @nodoc
abstract mixin class _$CheckInDtoCopyWith<$Res> implements $CheckInDtoCopyWith<$Res> {
  factory _$CheckInDtoCopyWith(_CheckInDto value, $Res Function(_CheckInDto) _then) = __$CheckInDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String challengeId, String userId, String dayKey, String status, String revision, String? note, List<String> mediaIds,@TimestampConverter() DateTime? statusDeadline, bool extraProofUsed, bool appealUsed, String? appealReason, String? lastReviewId,@TimestampConverter() DateTime? submittedAt, int? pointsAwarded, Map<String, String> reactions, int commentCount
});




}
/// @nodoc
class __$CheckInDtoCopyWithImpl<$Res>
    implements _$CheckInDtoCopyWith<$Res> {
  __$CheckInDtoCopyWithImpl(this._self, this._then);

  final _CheckInDto _self;
  final $Res Function(_CheckInDto) _then;

/// Create a copy of CheckInDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? challengeId = null,Object? userId = null,Object? dayKey = null,Object? status = null,Object? revision = null,Object? note = freezed,Object? mediaIds = null,Object? statusDeadline = freezed,Object? extraProofUsed = null,Object? appealUsed = null,Object? appealReason = freezed,Object? lastReviewId = freezed,Object? submittedAt = freezed,Object? pointsAwarded = freezed,Object? reactions = null,Object? commentCount = null,}) {
  return _then(_CheckInDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,dayKey: null == dayKey ? _self.dayKey : dayKey // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,mediaIds: null == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<String>,statusDeadline: freezed == statusDeadline ? _self.statusDeadline : statusDeadline // ignore: cast_nullable_to_non_nullable
as DateTime?,extraProofUsed: null == extraProofUsed ? _self.extraProofUsed : extraProofUsed // ignore: cast_nullable_to_non_nullable
as bool,appealUsed: null == appealUsed ? _self.appealUsed : appealUsed // ignore: cast_nullable_to_non_nullable
as bool,appealReason: freezed == appealReason ? _self.appealReason : appealReason // ignore: cast_nullable_to_non_nullable
as String?,lastReviewId: freezed == lastReviewId ? _self.lastReviewId : lastReviewId // ignore: cast_nullable_to_non_nullable
as String?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pointsAwarded: freezed == pointsAwarded ? _self.pointsAwarded : pointsAwarded // ignore: cast_nullable_to_non_nullable
as int?,reactions: null == reactions ? _self._reactions : reactions // ignore: cast_nullable_to_non_nullable
as Map<String, String>,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
