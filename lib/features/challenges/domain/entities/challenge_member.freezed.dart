// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'challenge_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonSnapshot {

 String? get username; String get displayName; String? get photoUrl;
/// Create a copy of PersonSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonSnapshotCopyWith<PersonSnapshot> get copyWith => _$PersonSnapshotCopyWithImpl<PersonSnapshot>(this as PersonSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PersonSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonSnapshot&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl));
}


@override
int get hashCode {
  final _this = this as PersonSnapshot;
  return Object.hash(runtimeType,_this.username,_this.displayName,_this.photoUrl);
}

@override
String toString() {
  final _this = this as PersonSnapshot;
  return 'PersonSnapshot(username: ${_this.username}, displayName: ${_this.displayName}, photoUrl: ${_this.photoUrl})';
}


}

/// @nodoc
abstract mixin class $PersonSnapshotCopyWith<$Res>  {
  factory $PersonSnapshotCopyWith(PersonSnapshot value, $Res Function(PersonSnapshot) _then) = _$PersonSnapshotCopyWithImpl;
@useResult
$Res call({
 String? username, String displayName, String? photoUrl
});




}
/// @nodoc
class _$PersonSnapshotCopyWithImpl<$Res>
    implements $PersonSnapshotCopyWith<$Res> {
  _$PersonSnapshotCopyWithImpl(this._self, this._then);

  final PersonSnapshot _self;
  final $Res Function(PersonSnapshot) _then;

/// Create a copy of PersonSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? username = freezed,Object? displayName = null,Object? photoUrl = freezed,}) {
  return _then(PersonSnapshot(
username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonSnapshot].
extension PersonSnapshotPatterns on PersonSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _PersonSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _PersonSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? username,  String displayName,  String? photoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonSnapshot() when $default != null:
return $default(_that.username,_that.displayName,_that.photoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? username,  String displayName,  String? photoUrl)  $default,) {final _that = this;
switch (_that) {
case _PersonSnapshot():
return $default(_that.username,_that.displayName,_that.photoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? username,  String displayName,  String? photoUrl)?  $default,) {final _that = this;
switch (_that) {
case _PersonSnapshot() when $default != null:
return $default(_that.username,_that.displayName,_that.photoUrl);case _:
  return null;

}
}

}

/// @nodoc


class _PersonSnapshot extends PersonSnapshot {
  const _PersonSnapshot({this.username, this.displayName = '', this.photoUrl}): super._();
  

@override final  String? username;
@override@JsonKey() final  String displayName;
@override final  String? photoUrl;

/// Create a copy of PersonSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonSnapshotCopyWith<_PersonSnapshot> get copyWith => __$PersonSnapshotCopyWithImpl<_PersonSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonSnapshot&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,username,displayName,photoUrl);
}

@override
String toString() {
    return 'PersonSnapshot(username: $username, displayName: $displayName, photoUrl: $photoUrl)';
}


}

/// @nodoc
abstract mixin class _$PersonSnapshotCopyWith<$Res> implements $PersonSnapshotCopyWith<$Res> {
  factory _$PersonSnapshotCopyWith(_PersonSnapshot value, $Res Function(_PersonSnapshot) _then) = __$PersonSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String? username, String displayName, String? photoUrl
});




}
/// @nodoc
class __$PersonSnapshotCopyWithImpl<$Res>
    implements _$PersonSnapshotCopyWith<$Res> {
  __$PersonSnapshotCopyWithImpl(this._self, this._then);

  final _PersonSnapshot _self;
  final $Res Function(_PersonSnapshot) _then;

/// Create a copy of PersonSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? username = freezed,Object? displayName = null,Object? photoUrl = freezed,}) {
  return _then(_PersonSnapshot(
username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ChallengeParticipant {

 String get userId; ChallengeRole get role; ParticipantStatus get status; PersonSnapshot get person; int get acceptedTermsVersion; DateTime? get joinedAt;/// Computed by the server only (modules/leaderboard-penalties BR-01).
 int get score;/// Days, or weeks in a weekly challenge.
 int get currentStreak; int get longestStreak; int get approvedCount; int get rejectedCount; int get missedCount; int get penaltyCount;/// Only once the challenge is completed.
 int? get rank;
/// Create a copy of ChallengeParticipant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeParticipantCopyWith<ChallengeParticipant> get copyWith => _$ChallengeParticipantCopyWithImpl<ChallengeParticipant>(this as ChallengeParticipant, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChallengeParticipant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeParticipant&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.person, _this.person) || other.person == _this.person)&&(identical(other.acceptedTermsVersion, _this.acceptedTermsVersion) || other.acceptedTermsVersion == _this.acceptedTermsVersion)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.currentStreak, _this.currentStreak) || other.currentStreak == _this.currentStreak)&&(identical(other.longestStreak, _this.longestStreak) || other.longestStreak == _this.longestStreak)&&(identical(other.approvedCount, _this.approvedCount) || other.approvedCount == _this.approvedCount)&&(identical(other.rejectedCount, _this.rejectedCount) || other.rejectedCount == _this.rejectedCount)&&(identical(other.missedCount, _this.missedCount) || other.missedCount == _this.missedCount)&&(identical(other.penaltyCount, _this.penaltyCount) || other.penaltyCount == _this.penaltyCount)&&(identical(other.rank, _this.rank) || other.rank == _this.rank));
}


@override
int get hashCode {
  final _this = this as ChallengeParticipant;
  return Object.hash(runtimeType,_this.userId,_this.role,_this.status,_this.person,_this.acceptedTermsVersion,_this.joinedAt,_this.score,_this.currentStreak,_this.longestStreak,_this.approvedCount,_this.rejectedCount,_this.missedCount,_this.penaltyCount,_this.rank);
}

@override
String toString() {
  final _this = this as ChallengeParticipant;
  return 'ChallengeParticipant(userId: ${_this.userId}, role: ${_this.role}, status: ${_this.status}, person: ${_this.person}, acceptedTermsVersion: ${_this.acceptedTermsVersion}, joinedAt: ${_this.joinedAt}, score: ${_this.score}, currentStreak: ${_this.currentStreak}, longestStreak: ${_this.longestStreak}, approvedCount: ${_this.approvedCount}, rejectedCount: ${_this.rejectedCount}, missedCount: ${_this.missedCount}, penaltyCount: ${_this.penaltyCount}, rank: ${_this.rank})';
}


}

/// @nodoc
abstract mixin class $ChallengeParticipantCopyWith<$Res>  {
  factory $ChallengeParticipantCopyWith(ChallengeParticipant value, $Res Function(ChallengeParticipant) _then) = _$ChallengeParticipantCopyWithImpl;
@useResult
$Res call({
 String userId, ChallengeRole role, ParticipantStatus status, PersonSnapshot person, int acceptedTermsVersion, DateTime? joinedAt, int score, int currentStreak, int longestStreak, int approvedCount, int rejectedCount, int missedCount, int penaltyCount, int? rank
});


$PersonSnapshotCopyWith<$Res> get person;

}
/// @nodoc
class _$ChallengeParticipantCopyWithImpl<$Res>
    implements $ChallengeParticipantCopyWith<$Res> {
  _$ChallengeParticipantCopyWithImpl(this._self, this._then);

  final ChallengeParticipant _self;
  final $Res Function(ChallengeParticipant) _then;

/// Create a copy of ChallengeParticipant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? role = null,Object? status = null,Object? person = null,Object? acceptedTermsVersion = null,Object? joinedAt = freezed,Object? score = null,Object? currentStreak = null,Object? longestStreak = null,Object? approvedCount = null,Object? rejectedCount = null,Object? missedCount = null,Object? penaltyCount = null,Object? rank = freezed,}) {
  return _then(ChallengeParticipant(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ChallengeRole,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ParticipantStatus,person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as PersonSnapshot,acceptedTermsVersion: null == acceptedTermsVersion ? _self.acceptedTermsVersion : acceptedTermsVersion // ignore: cast_nullable_to_non_nullable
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
/// Create a copy of ChallengeParticipant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonSnapshotCopyWith<$Res> get person {
  
  return $PersonSnapshotCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChallengeParticipant].
extension ChallengeParticipantPatterns on ChallengeParticipant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengeParticipant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengeParticipant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengeParticipant value)  $default,){
final _that = this;
switch (_that) {
case _ChallengeParticipant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengeParticipant value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengeParticipant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  ChallengeRole role,  ParticipantStatus status,  PersonSnapshot person,  int acceptedTermsVersion,  DateTime? joinedAt,  int score,  int currentStreak,  int longestStreak,  int approvedCount,  int rejectedCount,  int missedCount,  int penaltyCount,  int? rank)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengeParticipant() when $default != null:
return $default(_that.userId,_that.role,_that.status,_that.person,_that.acceptedTermsVersion,_that.joinedAt,_that.score,_that.currentStreak,_that.longestStreak,_that.approvedCount,_that.rejectedCount,_that.missedCount,_that.penaltyCount,_that.rank);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  ChallengeRole role,  ParticipantStatus status,  PersonSnapshot person,  int acceptedTermsVersion,  DateTime? joinedAt,  int score,  int currentStreak,  int longestStreak,  int approvedCount,  int rejectedCount,  int missedCount,  int penaltyCount,  int? rank)  $default,) {final _that = this;
switch (_that) {
case _ChallengeParticipant():
return $default(_that.userId,_that.role,_that.status,_that.person,_that.acceptedTermsVersion,_that.joinedAt,_that.score,_that.currentStreak,_that.longestStreak,_that.approvedCount,_that.rejectedCount,_that.missedCount,_that.penaltyCount,_that.rank);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  ChallengeRole role,  ParticipantStatus status,  PersonSnapshot person,  int acceptedTermsVersion,  DateTime? joinedAt,  int score,  int currentStreak,  int longestStreak,  int approvedCount,  int rejectedCount,  int missedCount,  int penaltyCount,  int? rank)?  $default,) {final _that = this;
switch (_that) {
case _ChallengeParticipant() when $default != null:
return $default(_that.userId,_that.role,_that.status,_that.person,_that.acceptedTermsVersion,_that.joinedAt,_that.score,_that.currentStreak,_that.longestStreak,_that.approvedCount,_that.rejectedCount,_that.missedCount,_that.penaltyCount,_that.rank);case _:
  return null;

}
}

}

/// @nodoc


class _ChallengeParticipant extends ChallengeParticipant {
  const _ChallengeParticipant({required this.userId, required this.role, required this.status, this.person = const PersonSnapshot(), this.acceptedTermsVersion = 1, this.joinedAt, this.score = 0, this.currentStreak = 0, this.longestStreak = 0, this.approvedCount = 0, this.rejectedCount = 0, this.missedCount = 0, this.penaltyCount = 0, this.rank}): super._();
  

@override final  String userId;
@override final  ChallengeRole role;
@override final  ParticipantStatus status;
@override@JsonKey() final  PersonSnapshot person;
@override@JsonKey() final  int acceptedTermsVersion;
@override final  DateTime? joinedAt;
/// Computed by the server only (modules/leaderboard-penalties BR-01).
@override@JsonKey() final  int score;
/// Days, or weeks in a weekly challenge.
@override@JsonKey() final  int currentStreak;
@override@JsonKey() final  int longestStreak;
@override@JsonKey() final  int approvedCount;
@override@JsonKey() final  int rejectedCount;
@override@JsonKey() final  int missedCount;
@override@JsonKey() final  int penaltyCount;
/// Only once the challenge is completed.
@override final  int? rank;

/// Create a copy of ChallengeParticipant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengeParticipantCopyWith<_ChallengeParticipant> get copyWith => __$ChallengeParticipantCopyWithImpl<_ChallengeParticipant>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengeParticipant&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.person, person) || other.person == person)&&(identical(other.acceptedTermsVersion, acceptedTermsVersion) || other.acceptedTermsVersion == acceptedTermsVersion)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.score, score) || other.score == score)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.approvedCount, approvedCount) || other.approvedCount == approvedCount)&&(identical(other.rejectedCount, rejectedCount) || other.rejectedCount == rejectedCount)&&(identical(other.missedCount, missedCount) || other.missedCount == missedCount)&&(identical(other.penaltyCount, penaltyCount) || other.penaltyCount == penaltyCount)&&(identical(other.rank, rank) || other.rank == rank));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,role,status,person,acceptedTermsVersion,joinedAt,score,currentStreak,longestStreak,approvedCount,rejectedCount,missedCount,penaltyCount,rank);
}

@override
String toString() {
    return 'ChallengeParticipant(userId: $userId, role: $role, status: $status, person: $person, acceptedTermsVersion: $acceptedTermsVersion, joinedAt: $joinedAt, score: $score, currentStreak: $currentStreak, longestStreak: $longestStreak, approvedCount: $approvedCount, rejectedCount: $rejectedCount, missedCount: $missedCount, penaltyCount: $penaltyCount, rank: $rank)';
}


}

/// @nodoc
abstract mixin class _$ChallengeParticipantCopyWith<$Res> implements $ChallengeParticipantCopyWith<$Res> {
  factory _$ChallengeParticipantCopyWith(_ChallengeParticipant value, $Res Function(_ChallengeParticipant) _then) = __$ChallengeParticipantCopyWithImpl;
@override @useResult
$Res call({
 String userId, ChallengeRole role, ParticipantStatus status, PersonSnapshot person, int acceptedTermsVersion, DateTime? joinedAt, int score, int currentStreak, int longestStreak, int approvedCount, int rejectedCount, int missedCount, int penaltyCount, int? rank
});


@override $PersonSnapshotCopyWith<$Res> get person;

}
/// @nodoc
class __$ChallengeParticipantCopyWithImpl<$Res>
    implements _$ChallengeParticipantCopyWith<$Res> {
  __$ChallengeParticipantCopyWithImpl(this._self, this._then);

  final _ChallengeParticipant _self;
  final $Res Function(_ChallengeParticipant) _then;

/// Create a copy of ChallengeParticipant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? role = null,Object? status = null,Object? person = null,Object? acceptedTermsVersion = null,Object? joinedAt = freezed,Object? score = null,Object? currentStreak = null,Object? longestStreak = null,Object? approvedCount = null,Object? rejectedCount = null,Object? missedCount = null,Object? penaltyCount = null,Object? rank = freezed,}) {
  return _then(_ChallengeParticipant(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ChallengeRole,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ParticipantStatus,person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as PersonSnapshot,acceptedTermsVersion: null == acceptedTermsVersion ? _self.acceptedTermsVersion : acceptedTermsVersion // ignore: cast_nullable_to_non_nullable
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

/// Create a copy of ChallengeParticipant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonSnapshotCopyWith<$Res> get person {
  
  return $PersonSnapshotCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}

/// @nodoc
mixin _$ChallengeInvite {

 String get challengeId; String get inviterId; String get inviteeId; ChallengeRole get role; InviteStatus get status; String get title; DateTime get startDate; DateTime get endDate; String get timezone; CategorySnapshot get category; int get sendCount;/// Roles this person said no to; they stay refused (BR-11).
 List<ChallengeRole> get declinedRoles;
/// Create a copy of ChallengeInvite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeInviteCopyWith<ChallengeInvite> get copyWith => _$ChallengeInviteCopyWithImpl<ChallengeInvite>(this as ChallengeInvite, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChallengeInvite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeInvite&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.inviterId, _this.inviterId) || other.inviterId == _this.inviterId)&&(identical(other.inviteeId, _this.inviteeId) || other.inviteeId == _this.inviteeId)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.sendCount, _this.sendCount) || other.sendCount == _this.sendCount)&&const DeepCollectionEquality().equals(other.declinedRoles, _this.declinedRoles));
}


@override
int get hashCode {
  final _this = this as ChallengeInvite;
  return Object.hash(runtimeType,_this.challengeId,_this.inviterId,_this.inviteeId,_this.role,_this.status,_this.title,_this.startDate,_this.endDate,_this.timezone,_this.category,_this.sendCount,const DeepCollectionEquality().hash(_this.declinedRoles));
}

@override
String toString() {
  final _this = this as ChallengeInvite;
  return 'ChallengeInvite(challengeId: ${_this.challengeId}, inviterId: ${_this.inviterId}, inviteeId: ${_this.inviteeId}, role: ${_this.role}, status: ${_this.status}, title: ${_this.title}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, timezone: ${_this.timezone}, category: ${_this.category}, sendCount: ${_this.sendCount}, declinedRoles: ${_this.declinedRoles})';
}


}

/// @nodoc
abstract mixin class $ChallengeInviteCopyWith<$Res>  {
  factory $ChallengeInviteCopyWith(ChallengeInvite value, $Res Function(ChallengeInvite) _then) = _$ChallengeInviteCopyWithImpl;
@useResult
$Res call({
 String challengeId, String inviterId, String inviteeId, ChallengeRole role, InviteStatus status, String title, DateTime startDate, DateTime endDate, String timezone, CategorySnapshot category, int sendCount, List<ChallengeRole> declinedRoles
});


$CategorySnapshotCopyWith<$Res> get category;

}
/// @nodoc
class _$ChallengeInviteCopyWithImpl<$Res>
    implements $ChallengeInviteCopyWith<$Res> {
  _$ChallengeInviteCopyWithImpl(this._self, this._then);

  final ChallengeInvite _self;
  final $Res Function(ChallengeInvite) _then;

/// Create a copy of ChallengeInvite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? challengeId = null,Object? inviterId = null,Object? inviteeId = null,Object? role = null,Object? status = null,Object? title = null,Object? startDate = null,Object? endDate = null,Object? timezone = null,Object? category = null,Object? sendCount = null,Object? declinedRoles = null,}) {
  return _then(ChallengeInvite(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,inviterId: null == inviterId ? _self.inviterId : inviterId // ignore: cast_nullable_to_non_nullable
as String,inviteeId: null == inviteeId ? _self.inviteeId : inviteeId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ChallengeRole,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InviteStatus,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategorySnapshot,sendCount: null == sendCount ? _self.sendCount : sendCount // ignore: cast_nullable_to_non_nullable
as int,declinedRoles: null == declinedRoles ? _self.declinedRoles : declinedRoles // ignore: cast_nullable_to_non_nullable
as List<ChallengeRole>,
  ));
}
/// Create a copy of ChallengeInvite
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategorySnapshotCopyWith<$Res> get category {
  
  return $CategorySnapshotCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChallengeInvite].
extension ChallengeInvitePatterns on ChallengeInvite {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengeInvite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengeInvite() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengeInvite value)  $default,){
final _that = this;
switch (_that) {
case _ChallengeInvite():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengeInvite value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengeInvite() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String challengeId,  String inviterId,  String inviteeId,  ChallengeRole role,  InviteStatus status,  String title,  DateTime startDate,  DateTime endDate,  String timezone,  CategorySnapshot category,  int sendCount,  List<ChallengeRole> declinedRoles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengeInvite() when $default != null:
return $default(_that.challengeId,_that.inviterId,_that.inviteeId,_that.role,_that.status,_that.title,_that.startDate,_that.endDate,_that.timezone,_that.category,_that.sendCount,_that.declinedRoles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String challengeId,  String inviterId,  String inviteeId,  ChallengeRole role,  InviteStatus status,  String title,  DateTime startDate,  DateTime endDate,  String timezone,  CategorySnapshot category,  int sendCount,  List<ChallengeRole> declinedRoles)  $default,) {final _that = this;
switch (_that) {
case _ChallengeInvite():
return $default(_that.challengeId,_that.inviterId,_that.inviteeId,_that.role,_that.status,_that.title,_that.startDate,_that.endDate,_that.timezone,_that.category,_that.sendCount,_that.declinedRoles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String challengeId,  String inviterId,  String inviteeId,  ChallengeRole role,  InviteStatus status,  String title,  DateTime startDate,  DateTime endDate,  String timezone,  CategorySnapshot category,  int sendCount,  List<ChallengeRole> declinedRoles)?  $default,) {final _that = this;
switch (_that) {
case _ChallengeInvite() when $default != null:
return $default(_that.challengeId,_that.inviterId,_that.inviteeId,_that.role,_that.status,_that.title,_that.startDate,_that.endDate,_that.timezone,_that.category,_that.sendCount,_that.declinedRoles);case _:
  return null;

}
}

}

/// @nodoc


class _ChallengeInvite extends ChallengeInvite {
  const _ChallengeInvite({required this.challengeId, required this.inviterId, required this.inviteeId, required this.role, required this.status, required this.title, required this.startDate, required this.endDate, required this.timezone, this.category = const CategorySnapshot(), this.sendCount = 1,  List<ChallengeRole> declinedRoles = const <ChallengeRole>[]}): _declinedRoles = declinedRoles,super._();
  

@override final  String challengeId;
@override final  String inviterId;
@override final  String inviteeId;
@override final  ChallengeRole role;
@override final  InviteStatus status;
@override final  String title;
@override final  DateTime startDate;
@override final  DateTime endDate;
@override final  String timezone;
@override@JsonKey() final  CategorySnapshot category;
@override@JsonKey() final  int sendCount;
/// Roles this person said no to; they stay refused (BR-11).
 final  List<ChallengeRole> _declinedRoles;
/// Roles this person said no to; they stay refused (BR-11).
@override@JsonKey() List<ChallengeRole> get declinedRoles {
  if (_declinedRoles is EqualUnmodifiableListView) return _declinedRoles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_declinedRoles);
}


/// Create a copy of ChallengeInvite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengeInviteCopyWith<_ChallengeInvite> get copyWith => __$ChallengeInviteCopyWithImpl<_ChallengeInvite>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengeInvite&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.inviterId, inviterId) || other.inviterId == inviterId)&&(identical(other.inviteeId, inviteeId) || other.inviteeId == inviteeId)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.title, title) || other.title == title)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.category, category) || other.category == category)&&(identical(other.sendCount, sendCount) || other.sendCount == sendCount)&&const DeepCollectionEquality().equals(other.declinedRoles, _declinedRoles));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,inviterId,inviteeId,role,status,title,startDate,endDate,timezone,category,sendCount,const DeepCollectionEquality().hash(_declinedRoles));
}

@override
String toString() {
    return 'ChallengeInvite(challengeId: $challengeId, inviterId: $inviterId, inviteeId: $inviteeId, role: $role, status: $status, title: $title, startDate: $startDate, endDate: $endDate, timezone: $timezone, category: $category, sendCount: $sendCount, declinedRoles: $declinedRoles)';
}


}

/// @nodoc
abstract mixin class _$ChallengeInviteCopyWith<$Res> implements $ChallengeInviteCopyWith<$Res> {
  factory _$ChallengeInviteCopyWith(_ChallengeInvite value, $Res Function(_ChallengeInvite) _then) = __$ChallengeInviteCopyWithImpl;
@override @useResult
$Res call({
 String challengeId, String inviterId, String inviteeId, ChallengeRole role, InviteStatus status, String title, DateTime startDate, DateTime endDate, String timezone, CategorySnapshot category, int sendCount, List<ChallengeRole> declinedRoles
});


@override $CategorySnapshotCopyWith<$Res> get category;

}
/// @nodoc
class __$ChallengeInviteCopyWithImpl<$Res>
    implements _$ChallengeInviteCopyWith<$Res> {
  __$ChallengeInviteCopyWithImpl(this._self, this._then);

  final _ChallengeInvite _self;
  final $Res Function(_ChallengeInvite) _then;

/// Create a copy of ChallengeInvite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? inviterId = null,Object? inviteeId = null,Object? role = null,Object? status = null,Object? title = null,Object? startDate = null,Object? endDate = null,Object? timezone = null,Object? category = null,Object? sendCount = null,Object? declinedRoles = null,}) {
  return _then(_ChallengeInvite(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,inviterId: null == inviterId ? _self.inviterId : inviterId // ignore: cast_nullable_to_non_nullable
as String,inviteeId: null == inviteeId ? _self.inviteeId : inviteeId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ChallengeRole,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InviteStatus,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategorySnapshot,sendCount: null == sendCount ? _self.sendCount : sendCount // ignore: cast_nullable_to_non_nullable
as int,declinedRoles: null == declinedRoles ? _self._declinedRoles : declinedRoles // ignore: cast_nullable_to_non_nullable
as List<ChallengeRole>,
  ));
}

/// Create a copy of ChallengeInvite
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategorySnapshotCopyWith<$Res> get category {
  
  return $CategorySnapshotCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}

// dart format on
