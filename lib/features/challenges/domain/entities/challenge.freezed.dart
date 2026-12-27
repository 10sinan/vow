// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'challenge.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Challenge {

 String get id; String get ownerId; ChallengeStatus get status; ChallengeSettings get settings; DateTime get startDate; DateTime get endDate; CategorySnapshot get category; bool get moderatorAccepted;/// Players only (BR-08).
 int get participantCount;/// Players and the moderator who accepted. Drafts have none.
 List<String> get memberIds; String? get inviteCode; int get termsVersion; DateTime? get startedAt; CancelReason? get cancelReason;/// Set when the challenge is completed; empty means nobody won.
 List<String> get winnerIds;
/// Create a copy of Challenge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeCopyWith<Challenge> get copyWith => _$ChallengeCopyWithImpl<Challenge>(this as Challenge, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Challenge;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Challenge&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.moderatorAccepted, _this.moderatorAccepted) || other.moderatorAccepted == _this.moderatorAccepted)&&(identical(other.participantCount, _this.participantCount) || other.participantCount == _this.participantCount)&&const DeepCollectionEquality().equals(other.memberIds, _this.memberIds)&&(identical(other.inviteCode, _this.inviteCode) || other.inviteCode == _this.inviteCode)&&(identical(other.termsVersion, _this.termsVersion) || other.termsVersion == _this.termsVersion)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&const DeepCollectionEquality().equals(other.winnerIds, _this.winnerIds));
}


@override
int get hashCode {
  final _this = this as Challenge;
  return Object.hash(runtimeType,_this.id,_this.ownerId,_this.status,_this.settings,_this.startDate,_this.endDate,_this.category,_this.moderatorAccepted,_this.participantCount,const DeepCollectionEquality().hash(_this.memberIds),_this.inviteCode,_this.termsVersion,_this.startedAt,_this.cancelReason,const DeepCollectionEquality().hash(_this.winnerIds));
}

@override
String toString() {
  final _this = this as Challenge;
  return 'Challenge(id: ${_this.id}, ownerId: ${_this.ownerId}, status: ${_this.status}, settings: ${_this.settings}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, category: ${_this.category}, moderatorAccepted: ${_this.moderatorAccepted}, participantCount: ${_this.participantCount}, memberIds: ${_this.memberIds}, inviteCode: ${_this.inviteCode}, termsVersion: ${_this.termsVersion}, startedAt: ${_this.startedAt}, cancelReason: ${_this.cancelReason}, winnerIds: ${_this.winnerIds})';
}


}

/// @nodoc
abstract mixin class $ChallengeCopyWith<$Res>  {
  factory $ChallengeCopyWith(Challenge value, $Res Function(Challenge) _then) = _$ChallengeCopyWithImpl;
@useResult
$Res call({
 String id, String ownerId, ChallengeStatus status, ChallengeSettings settings, DateTime startDate, DateTime endDate, CategorySnapshot category, bool moderatorAccepted, int participantCount, List<String> memberIds, String? inviteCode, int termsVersion, DateTime? startedAt, CancelReason? cancelReason, List<String> winnerIds
});


$ChallengeSettingsCopyWith<$Res> get settings;$CategorySnapshotCopyWith<$Res> get category;

}
/// @nodoc
class _$ChallengeCopyWithImpl<$Res>
    implements $ChallengeCopyWith<$Res> {
  _$ChallengeCopyWithImpl(this._self, this._then);

  final Challenge _self;
  final $Res Function(Challenge) _then;

/// Create a copy of Challenge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? status = null,Object? settings = null,Object? startDate = null,Object? endDate = null,Object? category = null,Object? moderatorAccepted = null,Object? participantCount = null,Object? memberIds = null,Object? inviteCode = freezed,Object? termsVersion = null,Object? startedAt = freezed,Object? cancelReason = freezed,Object? winnerIds = null,}) {
  return _then(Challenge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChallengeStatus,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ChallengeSettings,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategorySnapshot,moderatorAccepted: null == moderatorAccepted ? _self.moderatorAccepted : moderatorAccepted // ignore: cast_nullable_to_non_nullable
as bool,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,memberIds: null == memberIds ? _self.memberIds : memberIds // ignore: cast_nullable_to_non_nullable
as List<String>,inviteCode: freezed == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String?,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as int,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as CancelReason?,winnerIds: null == winnerIds ? _self.winnerIds : winnerIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of Challenge
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChallengeSettingsCopyWith<$Res> get settings {
  
  return $ChallengeSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of Challenge
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategorySnapshotCopyWith<$Res> get category {
  
  return $CategorySnapshotCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [Challenge].
extension ChallengePatterns on Challenge {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Challenge value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Challenge() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Challenge value)  $default,){
final _that = this;
switch (_that) {
case _Challenge():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Challenge value)?  $default,){
final _that = this;
switch (_that) {
case _Challenge() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ownerId,  ChallengeStatus status,  ChallengeSettings settings,  DateTime startDate,  DateTime endDate,  CategorySnapshot category,  bool moderatorAccepted,  int participantCount,  List<String> memberIds,  String? inviteCode,  int termsVersion,  DateTime? startedAt,  CancelReason? cancelReason,  List<String> winnerIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Challenge() when $default != null:
return $default(_that.id,_that.ownerId,_that.status,_that.settings,_that.startDate,_that.endDate,_that.category,_that.moderatorAccepted,_that.participantCount,_that.memberIds,_that.inviteCode,_that.termsVersion,_that.startedAt,_that.cancelReason,_that.winnerIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ownerId,  ChallengeStatus status,  ChallengeSettings settings,  DateTime startDate,  DateTime endDate,  CategorySnapshot category,  bool moderatorAccepted,  int participantCount,  List<String> memberIds,  String? inviteCode,  int termsVersion,  DateTime? startedAt,  CancelReason? cancelReason,  List<String> winnerIds)  $default,) {final _that = this;
switch (_that) {
case _Challenge():
return $default(_that.id,_that.ownerId,_that.status,_that.settings,_that.startDate,_that.endDate,_that.category,_that.moderatorAccepted,_that.participantCount,_that.memberIds,_that.inviteCode,_that.termsVersion,_that.startedAt,_that.cancelReason,_that.winnerIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ownerId,  ChallengeStatus status,  ChallengeSettings settings,  DateTime startDate,  DateTime endDate,  CategorySnapshot category,  bool moderatorAccepted,  int participantCount,  List<String> memberIds,  String? inviteCode,  int termsVersion,  DateTime? startedAt,  CancelReason? cancelReason,  List<String> winnerIds)?  $default,) {final _that = this;
switch (_that) {
case _Challenge() when $default != null:
return $default(_that.id,_that.ownerId,_that.status,_that.settings,_that.startDate,_that.endDate,_that.category,_that.moderatorAccepted,_that.participantCount,_that.memberIds,_that.inviteCode,_that.termsVersion,_that.startedAt,_that.cancelReason,_that.winnerIds);case _:
  return null;

}
}

}

/// @nodoc


class _Challenge extends Challenge {
  const _Challenge({required this.id, required this.ownerId, required this.status, required this.settings, required this.startDate, required this.endDate, this.category = const CategorySnapshot(), this.moderatorAccepted = false, this.participantCount = 0,  List<String> memberIds = const <String>[], this.inviteCode, this.termsVersion = 1, this.startedAt, this.cancelReason,  List<String> winnerIds = const <String>[]}): _memberIds = memberIds,_winnerIds = winnerIds,super._();
  

@override final  String id;
@override final  String ownerId;
@override final  ChallengeStatus status;
@override final  ChallengeSettings settings;
@override final  DateTime startDate;
@override final  DateTime endDate;
@override@JsonKey() final  CategorySnapshot category;
@override@JsonKey() final  bool moderatorAccepted;
/// Players only (BR-08).
@override@JsonKey() final  int participantCount;
/// Players and the moderator who accepted. Drafts have none.
 final  List<String> _memberIds;
/// Players and the moderator who accepted. Drafts have none.
@override@JsonKey() List<String> get memberIds {
  if (_memberIds is EqualUnmodifiableListView) return _memberIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_memberIds);
}

@override final  String? inviteCode;
@override@JsonKey() final  int termsVersion;
@override final  DateTime? startedAt;
@override final  CancelReason? cancelReason;
/// Set when the challenge is completed; empty means nobody won.
 final  List<String> _winnerIds;
/// Set when the challenge is completed; empty means nobody won.
@override@JsonKey() List<String> get winnerIds {
  if (_winnerIds is EqualUnmodifiableListView) return _winnerIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_winnerIds);
}


/// Create a copy of Challenge
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengeCopyWith<_Challenge> get copyWith => __$ChallengeCopyWithImpl<_Challenge>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Challenge&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.status, status) || other.status == status)&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.category, category) || other.category == category)&&(identical(other.moderatorAccepted, moderatorAccepted) || other.moderatorAccepted == moderatorAccepted)&&(identical(other.participantCount, participantCount) || other.participantCount == participantCount)&&const DeepCollectionEquality().equals(other.memberIds, _memberIds)&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&(identical(other.termsVersion, termsVersion) || other.termsVersion == termsVersion)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&const DeepCollectionEquality().equals(other.winnerIds, _winnerIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,ownerId,status,settings,startDate,endDate,category,moderatorAccepted,participantCount,const DeepCollectionEquality().hash(_memberIds),inviteCode,termsVersion,startedAt,cancelReason,const DeepCollectionEquality().hash(_winnerIds));
}

@override
String toString() {
    return 'Challenge(id: $id, ownerId: $ownerId, status: $status, settings: $settings, startDate: $startDate, endDate: $endDate, category: $category, moderatorAccepted: $moderatorAccepted, participantCount: $participantCount, memberIds: $memberIds, inviteCode: $inviteCode, termsVersion: $termsVersion, startedAt: $startedAt, cancelReason: $cancelReason, winnerIds: $winnerIds)';
}


}

/// @nodoc
abstract mixin class _$ChallengeCopyWith<$Res> implements $ChallengeCopyWith<$Res> {
  factory _$ChallengeCopyWith(_Challenge value, $Res Function(_Challenge) _then) = __$ChallengeCopyWithImpl;
@override @useResult
$Res call({
 String id, String ownerId, ChallengeStatus status, ChallengeSettings settings, DateTime startDate, DateTime endDate, CategorySnapshot category, bool moderatorAccepted, int participantCount, List<String> memberIds, String? inviteCode, int termsVersion, DateTime? startedAt, CancelReason? cancelReason, List<String> winnerIds
});


@override $ChallengeSettingsCopyWith<$Res> get settings;@override $CategorySnapshotCopyWith<$Res> get category;

}
/// @nodoc
class __$ChallengeCopyWithImpl<$Res>
    implements _$ChallengeCopyWith<$Res> {
  __$ChallengeCopyWithImpl(this._self, this._then);

  final _Challenge _self;
  final $Res Function(_Challenge) _then;

/// Create a copy of Challenge
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? status = null,Object? settings = null,Object? startDate = null,Object? endDate = null,Object? category = null,Object? moderatorAccepted = null,Object? participantCount = null,Object? memberIds = null,Object? inviteCode = freezed,Object? termsVersion = null,Object? startedAt = freezed,Object? cancelReason = freezed,Object? winnerIds = null,}) {
  return _then(_Challenge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChallengeStatus,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ChallengeSettings,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategorySnapshot,moderatorAccepted: null == moderatorAccepted ? _self.moderatorAccepted : moderatorAccepted // ignore: cast_nullable_to_non_nullable
as bool,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,memberIds: null == memberIds ? _self._memberIds : memberIds // ignore: cast_nullable_to_non_nullable
as List<String>,inviteCode: freezed == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String?,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as int,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as CancelReason?,winnerIds: null == winnerIds ? _self._winnerIds : winnerIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of Challenge
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChallengeSettingsCopyWith<$Res> get settings {
  
  return $ChallengeSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of Challenge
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
