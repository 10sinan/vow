// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'challenge_member_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChallengeParticipantDto {

 String get userId; String get role; String get status; Json get userSnapshot; int get acceptedTermsVersion;@TimestampConverter() DateTime? get joinedAt; int get score; int get currentStreak; int get longestStreak; int get approvedCount; int get rejectedCount; int get missedCount; int get penaltyCount; int? get rank;
/// Create a copy of ChallengeParticipantDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeParticipantDtoCopyWith<ChallengeParticipantDto> get copyWith => _$ChallengeParticipantDtoCopyWithImpl<ChallengeParticipantDto>(this as ChallengeParticipantDto, _$identity);

  /// Serializes this ChallengeParticipantDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChallengeParticipantDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeParticipantDto&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.userSnapshot, _this.userSnapshot)&&(identical(other.acceptedTermsVersion, _this.acceptedTermsVersion) || other.acceptedTermsVersion == _this.acceptedTermsVersion)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.currentStreak, _this.currentStreak) || other.currentStreak == _this.currentStreak)&&(identical(other.longestStreak, _this.longestStreak) || other.longestStreak == _this.longestStreak)&&(identical(other.approvedCount, _this.approvedCount) || other.approvedCount == _this.approvedCount)&&(identical(other.rejectedCount, _this.rejectedCount) || other.rejectedCount == _this.rejectedCount)&&(identical(other.missedCount, _this.missedCount) || other.missedCount == _this.missedCount)&&(identical(other.penaltyCount, _this.penaltyCount) || other.penaltyCount == _this.penaltyCount)&&(identical(other.rank, _this.rank) || other.rank == _this.rank));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChallengeParticipantDto;
  return Object.hash(runtimeType,_this.userId,_this.role,_this.status,const DeepCollectionEquality().hash(_this.userSnapshot),_this.acceptedTermsVersion,_this.joinedAt,_this.score,_this.currentStreak,_this.longestStreak,_this.approvedCount,_this.rejectedCount,_this.missedCount,_this.penaltyCount,_this.rank);
}

@override
String toString() {
  final _this = this as ChallengeParticipantDto;
  return 'ChallengeParticipantDto(userId: ${_this.userId}, role: ${_this.role}, status: ${_this.status}, userSnapshot: ${_this.userSnapshot}, acceptedTermsVersion: ${_this.acceptedTermsVersion}, joinedAt: ${_this.joinedAt}, score: ${_this.score}, currentStreak: ${_this.currentStreak}, longestStreak: ${_this.longestStreak}, approvedCount: ${_this.approvedCount}, rejectedCount: ${_this.rejectedCount}, missedCount: ${_this.missedCount}, penaltyCount: ${_this.penaltyCount}, rank: ${_this.rank})';
}


}

/// @nodoc
abstract mixin class $ChallengeParticipantDtoCopyWith<$Res>  {
  factory $ChallengeParticipantDtoCopyWith(ChallengeParticipantDto value, $Res Function(ChallengeParticipantDto) _then) = _$ChallengeParticipantDtoCopyWithImpl;
@useResult
$Res call({
 String userId, String role, String status, Json userSnapshot, int acceptedTermsVersion,@TimestampConverter() DateTime? joinedAt, int score, int currentStreak, int longestStreak, int approvedCount, int rejectedCount, int missedCount, int penaltyCount, int? rank
});




}
/// @nodoc
class _$ChallengeParticipantDtoCopyWithImpl<$Res>
    implements $ChallengeParticipantDtoCopyWith<$Res> {
  _$ChallengeParticipantDtoCopyWithImpl(this._self, this._then);

  final ChallengeParticipantDto _self;
  final $Res Function(ChallengeParticipantDto) _then;

/// Create a copy of ChallengeParticipantDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? role = null,Object? status = null,Object? userSnapshot = null,Object? acceptedTermsVersion = null,Object? joinedAt = freezed,Object? score = null,Object? currentStreak = null,Object? longestStreak = null,Object? approvedCount = null,Object? rejectedCount = null,Object? missedCount = null,Object? penaltyCount = null,Object? rank = freezed,}) {
  return _then(ChallengeParticipantDto(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,userSnapshot: null == userSnapshot ? _self.userSnapshot : userSnapshot // ignore: cast_nullable_to_non_nullable
as Json,acceptedTermsVersion: null == acceptedTermsVersion ? _self.acceptedTermsVersion : acceptedTermsVersion // ignore: cast_nullable_to_non_nullable
as int,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,approvedCount: null == approvedCount ? _self.approvedCount : approvedCount // ignore: cast_nullable_to_non_nullable
as int,rejectedCount: null == rejectedCount ? _self.rejectedCount : rejectedCount // ignore: cast_nullable_to_non_nullable
as int,missedCount: null == missedCount ? _self.missedCount : missedCount // ignore: cast_nullable_to_non_nullable
as int,penaltyCount: null == penaltyCount ? _self.penaltyCount : penaltyCount // ignore: cast_nullable_to_non_nullable
as int,rank: freezed == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChallengeParticipantDto].
extension ChallengeParticipantDtoPatterns on ChallengeParticipantDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengeParticipantDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengeParticipantDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengeParticipantDto value)  $default,){
final _that = this;
switch (_that) {
case _ChallengeParticipantDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengeParticipantDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengeParticipantDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String role,  String status,  Json userSnapshot,  int acceptedTermsVersion, @TimestampConverter()  DateTime? joinedAt,  int score,  int currentStreak,  int longestStreak,  int approvedCount,  int rejectedCount,  int missedCount,  int penaltyCount,  int? rank)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengeParticipantDto() when $default != null:
return $default(_that.userId,_that.role,_that.status,_that.userSnapshot,_that.acceptedTermsVersion,_that.joinedAt,_that.score,_that.currentStreak,_that.longestStreak,_that.approvedCount,_that.rejectedCount,_that.missedCount,_that.penaltyCount,_that.rank);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String role,  String status,  Json userSnapshot,  int acceptedTermsVersion, @TimestampConverter()  DateTime? joinedAt,  int score,  int currentStreak,  int longestStreak,  int approvedCount,  int rejectedCount,  int missedCount,  int penaltyCount,  int? rank)  $default,) {final _that = this;
switch (_that) {
case _ChallengeParticipantDto():
return $default(_that.userId,_that.role,_that.status,_that.userSnapshot,_that.acceptedTermsVersion,_that.joinedAt,_that.score,_that.currentStreak,_that.longestStreak,_that.approvedCount,_that.rejectedCount,_that.missedCount,_that.penaltyCount,_that.rank);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String role,  String status,  Json userSnapshot,  int acceptedTermsVersion, @TimestampConverter()  DateTime? joinedAt,  int score,  int currentStreak,  int longestStreak,  int approvedCount,  int rejectedCount,  int missedCount,  int penaltyCount,  int? rank)?  $default,) {final _that = this;
switch (_that) {
case _ChallengeParticipantDto() when $default != null:
return $default(_that.userId,_that.role,_that.status,_that.userSnapshot,_that.acceptedTermsVersion,_that.joinedAt,_that.score,_that.currentStreak,_that.longestStreak,_that.approvedCount,_that.rejectedCount,_that.missedCount,_that.penaltyCount,_that.rank);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChallengeParticipantDto extends ChallengeParticipantDto {
  const _ChallengeParticipantDto({required this.userId, required this.role, required this.status,  Json userSnapshot = const <String, dynamic>{}, this.acceptedTermsVersion = 1, @TimestampConverter() this.joinedAt, this.score = 0, this.currentStreak = 0, this.longestStreak = 0, this.approvedCount = 0, this.rejectedCount = 0, this.missedCount = 0, this.penaltyCount = 0, this.rank}): _userSnapshot = userSnapshot,super._();
  factory _ChallengeParticipantDto.fromJson(Map<String, dynamic> json) => _$ChallengeParticipantDtoFromJson(json);

@override final  String userId;
@override final  String role;
@override final  String status;
 final  Json _userSnapshot;
@override@JsonKey() Json get userSnapshot {
  if (_userSnapshot is EqualUnmodifiableMapView) return _userSnapshot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_userSnapshot);
}

@override@JsonKey() final  int acceptedTermsVersion;
@override@TimestampConverter() final  DateTime? joinedAt;
@override@JsonKey() final  int score;
@override@JsonKey() final  int currentStreak;
@override@JsonKey() final  int longestStreak;
@override@JsonKey() final  int approvedCount;
@override@JsonKey() final  int rejectedCount;
@override@JsonKey() final  int missedCount;
@override@JsonKey() final  int penaltyCount;
@override final  int? rank;

/// Create a copy of ChallengeParticipantDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengeParticipantDtoCopyWith<_ChallengeParticipantDto> get copyWith => __$ChallengeParticipantDtoCopyWithImpl<_ChallengeParticipantDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChallengeParticipantDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengeParticipantDto&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.userSnapshot, _userSnapshot)&&(identical(other.acceptedTermsVersion, acceptedTermsVersion) || other.acceptedTermsVersion == acceptedTermsVersion)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.score, score) || other.score == score)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.approvedCount, approvedCount) || other.approvedCount == approvedCount)&&(identical(other.rejectedCount, rejectedCount) || other.rejectedCount == rejectedCount)&&(identical(other.missedCount, missedCount) || other.missedCount == missedCount)&&(identical(other.penaltyCount, penaltyCount) || other.penaltyCount == penaltyCount)&&(identical(other.rank, rank) || other.rank == rank));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,role,status,const DeepCollectionEquality().hash(_userSnapshot),acceptedTermsVersion,joinedAt,score,currentStreak,longestStreak,approvedCount,rejectedCount,missedCount,penaltyCount,rank);
}

@override
String toString() {
    return 'ChallengeParticipantDto(userId: $userId, role: $role, status: $status, userSnapshot: $userSnapshot, acceptedTermsVersion: $acceptedTermsVersion, joinedAt: $joinedAt, score: $score, currentStreak: $currentStreak, longestStreak: $longestStreak, approvedCount: $approvedCount, rejectedCount: $rejectedCount, missedCount: $missedCount, penaltyCount: $penaltyCount, rank: $rank)';
}


}

/// @nodoc
abstract mixin class _$ChallengeParticipantDtoCopyWith<$Res> implements $ChallengeParticipantDtoCopyWith<$Res> {
  factory _$ChallengeParticipantDtoCopyWith(_ChallengeParticipantDto value, $Res Function(_ChallengeParticipantDto) _then) = __$ChallengeParticipantDtoCopyWithImpl;
@override @useResult
$Res call({
 String userId, String role, String status, Json userSnapshot, int acceptedTermsVersion,@TimestampConverter() DateTime? joinedAt, int score, int currentStreak, int longestStreak, int approvedCount, int rejectedCount, int missedCount, int penaltyCount, int? rank
});




}
/// @nodoc
class __$ChallengeParticipantDtoCopyWithImpl<$Res>
    implements _$ChallengeParticipantDtoCopyWith<$Res> {
  __$ChallengeParticipantDtoCopyWithImpl(this._self, this._then);

  final _ChallengeParticipantDto _self;
  final $Res Function(_ChallengeParticipantDto) _then;

/// Create a copy of ChallengeParticipantDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? role = null,Object? status = null,Object? userSnapshot = null,Object? acceptedTermsVersion = null,Object? joinedAt = freezed,Object? score = null,Object? currentStreak = null,Object? longestStreak = null,Object? approvedCount = null,Object? rejectedCount = null,Object? missedCount = null,Object? penaltyCount = null,Object? rank = freezed,}) {
  return _then(_ChallengeParticipantDto(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,userSnapshot: null == userSnapshot ? _self._userSnapshot : userSnapshot // ignore: cast_nullable_to_non_nullable
as Json,acceptedTermsVersion: null == acceptedTermsVersion ? _self.acceptedTermsVersion : acceptedTermsVersion // ignore: cast_nullable_to_non_nullable
as int,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,approvedCount: null == approvedCount ? _self.approvedCount : approvedCount // ignore: cast_nullable_to_non_nullable
as int,rejectedCount: null == rejectedCount ? _self.rejectedCount : rejectedCount // ignore: cast_nullable_to_non_nullable
as int,missedCount: null == missedCount ? _self.missedCount : missedCount // ignore: cast_nullable_to_non_nullable
as int,penaltyCount: null == penaltyCount ? _self.penaltyCount : penaltyCount // ignore: cast_nullable_to_non_nullable
as int,rank: freezed == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ChallengeInviteDto {

 String get challengeId; String get inviterId; String get inviteeId; String get role; String get status; Json get challengeSnapshot; int get sendCount; List<String> get declinedRoles;
/// Create a copy of ChallengeInviteDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeInviteDtoCopyWith<ChallengeInviteDto> get copyWith => _$ChallengeInviteDtoCopyWithImpl<ChallengeInviteDto>(this as ChallengeInviteDto, _$identity);

  /// Serializes this ChallengeInviteDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChallengeInviteDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeInviteDto&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.inviterId, _this.inviterId) || other.inviterId == _this.inviterId)&&(identical(other.inviteeId, _this.inviteeId) || other.inviteeId == _this.inviteeId)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.challengeSnapshot, _this.challengeSnapshot)&&(identical(other.sendCount, _this.sendCount) || other.sendCount == _this.sendCount)&&const DeepCollectionEquality().equals(other.declinedRoles, _this.declinedRoles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChallengeInviteDto;
  return Object.hash(runtimeType,_this.challengeId,_this.inviterId,_this.inviteeId,_this.role,_this.status,const DeepCollectionEquality().hash(_this.challengeSnapshot),_this.sendCount,const DeepCollectionEquality().hash(_this.declinedRoles));
}

@override
String toString() {
  final _this = this as ChallengeInviteDto;
  return 'ChallengeInviteDto(challengeId: ${_this.challengeId}, inviterId: ${_this.inviterId}, inviteeId: ${_this.inviteeId}, role: ${_this.role}, status: ${_this.status}, challengeSnapshot: ${_this.challengeSnapshot}, sendCount: ${_this.sendCount}, declinedRoles: ${_this.declinedRoles})';
}


}

/// @nodoc
abstract mixin class $ChallengeInviteDtoCopyWith<$Res>  {
  factory $ChallengeInviteDtoCopyWith(ChallengeInviteDto value, $Res Function(ChallengeInviteDto) _then) = _$ChallengeInviteDtoCopyWithImpl;
@useResult
$Res call({
 String challengeId, String inviterId, String inviteeId, String role, String status, Json challengeSnapshot, int sendCount, List<String> declinedRoles
});




}
/// @nodoc
class _$ChallengeInviteDtoCopyWithImpl<$Res>
    implements $ChallengeInviteDtoCopyWith<$Res> {
  _$ChallengeInviteDtoCopyWithImpl(this._self, this._then);

  final ChallengeInviteDto _self;
  final $Res Function(ChallengeInviteDto) _then;

/// Create a copy of ChallengeInviteDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? challengeId = null,Object? inviterId = null,Object? inviteeId = null,Object? role = null,Object? status = null,Object? challengeSnapshot = null,Object? sendCount = null,Object? declinedRoles = null,}) {
  return _then(ChallengeInviteDto(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,inviterId: null == inviterId ? _self.inviterId : inviterId // ignore: cast_nullable_to_non_nullable
as String,inviteeId: null == inviteeId ? _self.inviteeId : inviteeId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,challengeSnapshot: null == challengeSnapshot ? _self.challengeSnapshot : challengeSnapshot // ignore: cast_nullable_to_non_nullable
as Json,sendCount: null == sendCount ? _self.sendCount : sendCount // ignore: cast_nullable_to_non_nullable
as int,declinedRoles: null == declinedRoles ? _self.declinedRoles : declinedRoles // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChallengeInviteDto].
extension ChallengeInviteDtoPatterns on ChallengeInviteDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengeInviteDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengeInviteDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengeInviteDto value)  $default,){
final _that = this;
switch (_that) {
case _ChallengeInviteDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengeInviteDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengeInviteDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String challengeId,  String inviterId,  String inviteeId,  String role,  String status,  Json challengeSnapshot,  int sendCount,  List<String> declinedRoles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengeInviteDto() when $default != null:
return $default(_that.challengeId,_that.inviterId,_that.inviteeId,_that.role,_that.status,_that.challengeSnapshot,_that.sendCount,_that.declinedRoles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String challengeId,  String inviterId,  String inviteeId,  String role,  String status,  Json challengeSnapshot,  int sendCount,  List<String> declinedRoles)  $default,) {final _that = this;
switch (_that) {
case _ChallengeInviteDto():
return $default(_that.challengeId,_that.inviterId,_that.inviteeId,_that.role,_that.status,_that.challengeSnapshot,_that.sendCount,_that.declinedRoles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String challengeId,  String inviterId,  String inviteeId,  String role,  String status,  Json challengeSnapshot,  int sendCount,  List<String> declinedRoles)?  $default,) {final _that = this;
switch (_that) {
case _ChallengeInviteDto() when $default != null:
return $default(_that.challengeId,_that.inviterId,_that.inviteeId,_that.role,_that.status,_that.challengeSnapshot,_that.sendCount,_that.declinedRoles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChallengeInviteDto extends ChallengeInviteDto {
  const _ChallengeInviteDto({required this.challengeId, required this.inviterId, required this.inviteeId, required this.role, required this.status,  Json challengeSnapshot = const <String, dynamic>{}, this.sendCount = 1,  List<String> declinedRoles = const <String>[]}): _challengeSnapshot = challengeSnapshot,_declinedRoles = declinedRoles,super._();
  factory _ChallengeInviteDto.fromJson(Map<String, dynamic> json) => _$ChallengeInviteDtoFromJson(json);

@override final  String challengeId;
@override final  String inviterId;
@override final  String inviteeId;
@override final  String role;
@override final  String status;
 final  Json _challengeSnapshot;
@override@JsonKey() Json get challengeSnapshot {
  if (_challengeSnapshot is EqualUnmodifiableMapView) return _challengeSnapshot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_challengeSnapshot);
}

@override@JsonKey() final  int sendCount;
 final  List<String> _declinedRoles;
@override@JsonKey() List<String> get declinedRoles {
  if (_declinedRoles is EqualUnmodifiableListView) return _declinedRoles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_declinedRoles);
}


/// Create a copy of ChallengeInviteDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengeInviteDtoCopyWith<_ChallengeInviteDto> get copyWith => __$ChallengeInviteDtoCopyWithImpl<_ChallengeInviteDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChallengeInviteDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengeInviteDto&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.inviterId, inviterId) || other.inviterId == inviterId)&&(identical(other.inviteeId, inviteeId) || other.inviteeId == inviteeId)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.challengeSnapshot, _challengeSnapshot)&&(identical(other.sendCount, sendCount) || other.sendCount == sendCount)&&const DeepCollectionEquality().equals(other.declinedRoles, _declinedRoles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,inviterId,inviteeId,role,status,const DeepCollectionEquality().hash(_challengeSnapshot),sendCount,const DeepCollectionEquality().hash(_declinedRoles));
}

@override
String toString() {
    return 'ChallengeInviteDto(challengeId: $challengeId, inviterId: $inviterId, inviteeId: $inviteeId, role: $role, status: $status, challengeSnapshot: $challengeSnapshot, sendCount: $sendCount, declinedRoles: $declinedRoles)';
}


}

/// @nodoc
abstract mixin class _$ChallengeInviteDtoCopyWith<$Res> implements $ChallengeInviteDtoCopyWith<$Res> {
  factory _$ChallengeInviteDtoCopyWith(_ChallengeInviteDto value, $Res Function(_ChallengeInviteDto) _then) = __$ChallengeInviteDtoCopyWithImpl;
@override @useResult
$Res call({
 String challengeId, String inviterId, String inviteeId, String role, String status, Json challengeSnapshot, int sendCount, List<String> declinedRoles
});




}
/// @nodoc
class __$ChallengeInviteDtoCopyWithImpl<$Res>
    implements _$ChallengeInviteDtoCopyWith<$Res> {
  __$ChallengeInviteDtoCopyWithImpl(this._self, this._then);

  final _ChallengeInviteDto _self;
  final $Res Function(_ChallengeInviteDto) _then;

/// Create a copy of ChallengeInviteDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? inviterId = null,Object? inviteeId = null,Object? role = null,Object? status = null,Object? challengeSnapshot = null,Object? sendCount = null,Object? declinedRoles = null,}) {
  return _then(_ChallengeInviteDto(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,inviterId: null == inviterId ? _self.inviterId : inviterId // ignore: cast_nullable_to_non_nullable
as String,inviteeId: null == inviteeId ? _self.inviteeId : inviteeId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,challengeSnapshot: null == challengeSnapshot ? _self._challengeSnapshot : challengeSnapshot // ignore: cast_nullable_to_non_nullable
as Json,sendCount: null == sendCount ? _self.sendCount : sendCount // ignore: cast_nullable_to_non_nullable
as int,declinedRoles: null == declinedRoles ? _self._declinedRoles : declinedRoles // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
