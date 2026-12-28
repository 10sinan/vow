// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'check_in.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CheckIn {

 String get id; String get challengeId; String get userId; CalendarDay get day; CheckInStatus get status;/// Changes with the content, so a decision applies to what was seen
/// (BR-11).
 String get revision; String? get note; List<String> get mediaIds;/// When the current step ends; `null` once the result is final (BR-13).
 DateTime? get deadline; bool get extraProofUsed; bool get appealUsed; String? get appealReason; String? get lastReviewId; DateTime? get submittedAt;/// What the result was worth; `null` until it is final.
 int? get pointsAwarded;/// By user, one each (modules/badges-comments BR-10).
 Map<String, Reaction> get reactions;/// How many comments can be seen below it.
 int get commentCount;
/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInCopyWith<CheckIn> get copyWith => _$CheckInCopyWithImpl<CheckIn>(this as CheckIn, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckIn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckIn&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.revision, _this.revision) || other.revision == _this.revision)&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds)&&(identical(other.deadline, _this.deadline) || other.deadline == _this.deadline)&&(identical(other.extraProofUsed, _this.extraProofUsed) || other.extraProofUsed == _this.extraProofUsed)&&(identical(other.appealUsed, _this.appealUsed) || other.appealUsed == _this.appealUsed)&&(identical(other.appealReason, _this.appealReason) || other.appealReason == _this.appealReason)&&(identical(other.lastReviewId, _this.lastReviewId) || other.lastReviewId == _this.lastReviewId)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.pointsAwarded, _this.pointsAwarded) || other.pointsAwarded == _this.pointsAwarded)&&const DeepCollectionEquality().equals(other.reactions, _this.reactions)&&(identical(other.commentCount, _this.commentCount) || other.commentCount == _this.commentCount));
}


@override
int get hashCode {
  final _this = this as CheckIn;
  return Object.hash(runtimeType,_this.id,_this.challengeId,_this.userId,_this.day,_this.status,_this.revision,_this.note,const DeepCollectionEquality().hash(_this.mediaIds),_this.deadline,_this.extraProofUsed,_this.appealUsed,_this.appealReason,_this.lastReviewId,_this.submittedAt,_this.pointsAwarded,const DeepCollectionEquality().hash(_this.reactions),_this.commentCount);
}

@override
String toString() {
  final _this = this as CheckIn;
  return 'CheckIn(id: ${_this.id}, challengeId: ${_this.challengeId}, userId: ${_this.userId}, day: ${_this.day}, status: ${_this.status}, revision: ${_this.revision}, note: ${_this.note}, mediaIds: ${_this.mediaIds}, deadline: ${_this.deadline}, extraProofUsed: ${_this.extraProofUsed}, appealUsed: ${_this.appealUsed}, appealReason: ${_this.appealReason}, lastReviewId: ${_this.lastReviewId}, submittedAt: ${_this.submittedAt}, pointsAwarded: ${_this.pointsAwarded}, reactions: ${_this.reactions}, commentCount: ${_this.commentCount})';
}


}

/// @nodoc
abstract mixin class $CheckInCopyWith<$Res>  {
  factory $CheckInCopyWith(CheckIn value, $Res Function(CheckIn) _then) = _$CheckInCopyWithImpl;
@useResult
$Res call({
 String id, String challengeId, String userId, CalendarDay day, CheckInStatus status, String revision, String? note, List<String> mediaIds, DateTime? deadline, bool extraProofUsed, bool appealUsed, String? appealReason, String? lastReviewId, DateTime? submittedAt, int? pointsAwarded, Map<String, Reaction> reactions, int commentCount
});




}
/// @nodoc
class _$CheckInCopyWithImpl<$Res>
    implements $CheckInCopyWith<$Res> {
  _$CheckInCopyWithImpl(this._self, this._then);

  final CheckIn _self;
  final $Res Function(CheckIn) _then;

/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? challengeId = null,Object? userId = null,Object? day = null,Object? status = null,Object? revision = null,Object? note = freezed,Object? mediaIds = null,Object? deadline = freezed,Object? extraProofUsed = null,Object? appealUsed = null,Object? appealReason = freezed,Object? lastReviewId = freezed,Object? submittedAt = freezed,Object? pointsAwarded = freezed,Object? reactions = null,Object? commentCount = null,}) {
  return _then(CheckIn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as CalendarDay,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CheckInStatus,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,mediaIds: null == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<String>,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,extraProofUsed: null == extraProofUsed ? _self.extraProofUsed : extraProofUsed // ignore: cast_nullable_to_non_nullable
as bool,appealUsed: null == appealUsed ? _self.appealUsed : appealUsed // ignore: cast_nullable_to_non_nullable
as bool,appealReason: freezed == appealReason ? _self.appealReason : appealReason // ignore: cast_nullable_to_non_nullable
as String?,lastReviewId: freezed == lastReviewId ? _self.lastReviewId : lastReviewId // ignore: cast_nullable_to_non_nullable
as String?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pointsAwarded: freezed == pointsAwarded ? _self.pointsAwarded : pointsAwarded // ignore: cast_nullable_to_non_nullable
as int?,reactions: null == reactions ? _self.reactions : reactions // ignore: cast_nullable_to_non_nullable
as Map<String, Reaction>,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckIn].
extension CheckInPatterns on CheckIn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckIn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckIn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckIn value)  $default,){
final _that = this;
switch (_that) {
case _CheckIn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckIn value)?  $default,){
final _that = this;
switch (_that) {
case _CheckIn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String challengeId,  String userId,  CalendarDay day,  CheckInStatus status,  String revision,  String? note,  List<String> mediaIds,  DateTime? deadline,  bool extraProofUsed,  bool appealUsed,  String? appealReason,  String? lastReviewId,  DateTime? submittedAt,  int? pointsAwarded,  Map<String, Reaction> reactions,  int commentCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckIn() when $default != null:
return $default(_that.id,_that.challengeId,_that.userId,_that.day,_that.status,_that.revision,_that.note,_that.mediaIds,_that.deadline,_that.extraProofUsed,_that.appealUsed,_that.appealReason,_that.lastReviewId,_that.submittedAt,_that.pointsAwarded,_that.reactions,_that.commentCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String challengeId,  String userId,  CalendarDay day,  CheckInStatus status,  String revision,  String? note,  List<String> mediaIds,  DateTime? deadline,  bool extraProofUsed,  bool appealUsed,  String? appealReason,  String? lastReviewId,  DateTime? submittedAt,  int? pointsAwarded,  Map<String, Reaction> reactions,  int commentCount)  $default,) {final _that = this;
switch (_that) {
case _CheckIn():
return $default(_that.id,_that.challengeId,_that.userId,_that.day,_that.status,_that.revision,_that.note,_that.mediaIds,_that.deadline,_that.extraProofUsed,_that.appealUsed,_that.appealReason,_that.lastReviewId,_that.submittedAt,_that.pointsAwarded,_that.reactions,_that.commentCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String challengeId,  String userId,  CalendarDay day,  CheckInStatus status,  String revision,  String? note,  List<String> mediaIds,  DateTime? deadline,  bool extraProofUsed,  bool appealUsed,  String? appealReason,  String? lastReviewId,  DateTime? submittedAt,  int? pointsAwarded,  Map<String, Reaction> reactions,  int commentCount)?  $default,) {final _that = this;
switch (_that) {
case _CheckIn() when $default != null:
return $default(_that.id,_that.challengeId,_that.userId,_that.day,_that.status,_that.revision,_that.note,_that.mediaIds,_that.deadline,_that.extraProofUsed,_that.appealUsed,_that.appealReason,_that.lastReviewId,_that.submittedAt,_that.pointsAwarded,_that.reactions,_that.commentCount);case _:
  return null;

}
}

}

/// @nodoc


class _CheckIn extends CheckIn {
  const _CheckIn({required this.id, required this.challengeId, required this.userId, required this.day, required this.status, required this.revision, this.note,  List<String> mediaIds = const <String>[], this.deadline, this.extraProofUsed = false, this.appealUsed = false, this.appealReason, this.lastReviewId, this.submittedAt, this.pointsAwarded,  Map<String, Reaction> reactions = const <String, Reaction>{}, this.commentCount = 0}): _mediaIds = mediaIds,_reactions = reactions,super._();
  

@override final  String id;
@override final  String challengeId;
@override final  String userId;
@override final  CalendarDay day;
@override final  CheckInStatus status;
/// Changes with the content, so a decision applies to what was seen
/// (BR-11).
@override final  String revision;
@override final  String? note;
 final  List<String> _mediaIds;
@override@JsonKey() List<String> get mediaIds {
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mediaIds);
}

/// When the current step ends; `null` once the result is final (BR-13).
@override final  DateTime? deadline;
@override@JsonKey() final  bool extraProofUsed;
@override@JsonKey() final  bool appealUsed;
@override final  String? appealReason;
@override final  String? lastReviewId;
@override final  DateTime? submittedAt;
/// What the result was worth; `null` until it is final.
@override final  int? pointsAwarded;
/// By user, one each (modules/badges-comments BR-10).
 final  Map<String, Reaction> _reactions;
/// By user, one each (modules/badges-comments BR-10).
@override@JsonKey() Map<String, Reaction> get reactions {
  if (_reactions is EqualUnmodifiableMapView) return _reactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_reactions);
}

/// How many comments can be seen below it.
@override@JsonKey() final  int commentCount;

/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInCopyWith<_CheckIn> get copyWith => __$CheckInCopyWithImpl<_CheckIn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckIn&&(identical(other.id, id) || other.id == id)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.day, day) || other.day == day)&&(identical(other.status, status) || other.status == status)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.extraProofUsed, extraProofUsed) || other.extraProofUsed == extraProofUsed)&&(identical(other.appealUsed, appealUsed) || other.appealUsed == appealUsed)&&(identical(other.appealReason, appealReason) || other.appealReason == appealReason)&&(identical(other.lastReviewId, lastReviewId) || other.lastReviewId == lastReviewId)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.pointsAwarded, pointsAwarded) || other.pointsAwarded == pointsAwarded)&&const DeepCollectionEquality().equals(other.reactions, _reactions)&&(identical(other.commentCount, commentCount) || other.commentCount == commentCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,challengeId,userId,day,status,revision,note,const DeepCollectionEquality().hash(_mediaIds),deadline,extraProofUsed,appealUsed,appealReason,lastReviewId,submittedAt,pointsAwarded,const DeepCollectionEquality().hash(_reactions),commentCount);
}

@override
String toString() {
    return 'CheckIn(id: $id, challengeId: $challengeId, userId: $userId, day: $day, status: $status, revision: $revision, note: $note, mediaIds: $mediaIds, deadline: $deadline, extraProofUsed: $extraProofUsed, appealUsed: $appealUsed, appealReason: $appealReason, lastReviewId: $lastReviewId, submittedAt: $submittedAt, pointsAwarded: $pointsAwarded, reactions: $reactions, commentCount: $commentCount)';
}


}

/// @nodoc
abstract mixin class _$CheckInCopyWith<$Res> implements $CheckInCopyWith<$Res> {
  factory _$CheckInCopyWith(_CheckIn value, $Res Function(_CheckIn) _then) = __$CheckInCopyWithImpl;
@override @useResult
$Res call({
 String id, String challengeId, String userId, CalendarDay day, CheckInStatus status, String revision, String? note, List<String> mediaIds, DateTime? deadline, bool extraProofUsed, bool appealUsed, String? appealReason, String? lastReviewId, DateTime? submittedAt, int? pointsAwarded, Map<String, Reaction> reactions, int commentCount
});




}
/// @nodoc
class __$CheckInCopyWithImpl<$Res>
    implements _$CheckInCopyWith<$Res> {
  __$CheckInCopyWithImpl(this._self, this._then);

  final _CheckIn _self;
  final $Res Function(_CheckIn) _then;

/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? challengeId = null,Object? userId = null,Object? day = null,Object? status = null,Object? revision = null,Object? note = freezed,Object? mediaIds = null,Object? deadline = freezed,Object? extraProofUsed = null,Object? appealUsed = null,Object? appealReason = freezed,Object? lastReviewId = freezed,Object? submittedAt = freezed,Object? pointsAwarded = freezed,Object? reactions = null,Object? commentCount = null,}) {
  return _then(_CheckIn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as CalendarDay,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CheckInStatus,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,mediaIds: null == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<String>,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,extraProofUsed: null == extraProofUsed ? _self.extraProofUsed : extraProofUsed // ignore: cast_nullable_to_non_nullable
as bool,appealUsed: null == appealUsed ? _self.appealUsed : appealUsed // ignore: cast_nullable_to_non_nullable
as bool,appealReason: freezed == appealReason ? _self.appealReason : appealReason // ignore: cast_nullable_to_non_nullable
as String?,lastReviewId: freezed == lastReviewId ? _self.lastReviewId : lastReviewId // ignore: cast_nullable_to_non_nullable
as String?,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pointsAwarded: freezed == pointsAwarded ? _self.pointsAwarded : pointsAwarded // ignore: cast_nullable_to_non_nullable
as int?,reactions: null == reactions ? _self._reactions : reactions // ignore: cast_nullable_to_non_nullable
as Map<String, Reaction>,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
