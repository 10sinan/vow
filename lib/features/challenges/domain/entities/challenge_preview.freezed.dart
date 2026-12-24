// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'challenge_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChallengePreview {

 String get challengeId;/// Without category and moderator ID, which the server keeps to itself.
 ChallengeSettings get settings; DateTime get startDate; DateTime get endDate; CategorySnapshot get category; int get participantCount; bool get moderatorAccepted;/// Goes back with the answer, so that nobody agrees to terms they have not
/// seen (BR-15).
 int get termsVersion; PersonSnapshot get owner; PersonSnapshot get moderator; bool get isMember;/// The caller's open invite.
 ChallengeRole? get inviteRole;
/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengePreviewCopyWith<ChallengePreview> get copyWith => _$ChallengePreviewCopyWithImpl<ChallengePreview>(this as ChallengePreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChallengePreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengePreview&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.participantCount, _this.participantCount) || other.participantCount == _this.participantCount)&&(identical(other.moderatorAccepted, _this.moderatorAccepted) || other.moderatorAccepted == _this.moderatorAccepted)&&(identical(other.termsVersion, _this.termsVersion) || other.termsVersion == _this.termsVersion)&&(identical(other.owner, _this.owner) || other.owner == _this.owner)&&(identical(other.moderator, _this.moderator) || other.moderator == _this.moderator)&&(identical(other.isMember, _this.isMember) || other.isMember == _this.isMember)&&(identical(other.inviteRole, _this.inviteRole) || other.inviteRole == _this.inviteRole));
}


@override
int get hashCode {
  final _this = this as ChallengePreview;
  return Object.hash(runtimeType,_this.challengeId,_this.settings,_this.startDate,_this.endDate,_this.category,_this.participantCount,_this.moderatorAccepted,_this.termsVersion,_this.owner,_this.moderator,_this.isMember,_this.inviteRole);
}

@override
String toString() {
  final _this = this as ChallengePreview;
  return 'ChallengePreview(challengeId: ${_this.challengeId}, settings: ${_this.settings}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, category: ${_this.category}, participantCount: ${_this.participantCount}, moderatorAccepted: ${_this.moderatorAccepted}, termsVersion: ${_this.termsVersion}, owner: ${_this.owner}, moderator: ${_this.moderator}, isMember: ${_this.isMember}, inviteRole: ${_this.inviteRole})';
}


}

/// @nodoc
abstract mixin class $ChallengePreviewCopyWith<$Res>  {
  factory $ChallengePreviewCopyWith(ChallengePreview value, $Res Function(ChallengePreview) _then) = _$ChallengePreviewCopyWithImpl;
@useResult
$Res call({
 String challengeId, ChallengeSettings settings, DateTime startDate, DateTime endDate, CategorySnapshot category, int participantCount, bool moderatorAccepted, int termsVersion, PersonSnapshot owner, PersonSnapshot moderator, bool isMember, ChallengeRole? inviteRole
});


$ChallengeSettingsCopyWith<$Res> get settings;$CategorySnapshotCopyWith<$Res> get category;$PersonSnapshotCopyWith<$Res> get owner;$PersonSnapshotCopyWith<$Res> get moderator;

}
/// @nodoc
class _$ChallengePreviewCopyWithImpl<$Res>
    implements $ChallengePreviewCopyWith<$Res> {
  _$ChallengePreviewCopyWithImpl(this._self, this._then);

  final ChallengePreview _self;
  final $Res Function(ChallengePreview) _then;

/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? challengeId = null,Object? settings = null,Object? startDate = null,Object? endDate = null,Object? category = null,Object? participantCount = null,Object? moderatorAccepted = null,Object? termsVersion = null,Object? owner = null,Object? moderator = null,Object? isMember = null,Object? inviteRole = freezed,}) {
  return _then(ChallengePreview(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ChallengeSettings,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategorySnapshot,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,moderatorAccepted: null == moderatorAccepted ? _self.moderatorAccepted : moderatorAccepted // ignore: cast_nullable_to_non_nullable
as bool,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as int,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as PersonSnapshot,moderator: null == moderator ? _self.moderator : moderator // ignore: cast_nullable_to_non_nullable
as PersonSnapshot,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,inviteRole: freezed == inviteRole ? _self.inviteRole : inviteRole // ignore: cast_nullable_to_non_nullable
as ChallengeRole?,
  ));
}
/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChallengeSettingsCopyWith<$Res> get settings {
  
  return $ChallengeSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategorySnapshotCopyWith<$Res> get category {
  
  return $CategorySnapshotCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonSnapshotCopyWith<$Res> get owner {
  
  return $PersonSnapshotCopyWith<$Res>(_self.owner, (value) {
    return _then(_self.copyWith(owner: value));
  });
}/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonSnapshotCopyWith<$Res> get moderator {
  
  return $PersonSnapshotCopyWith<$Res>(_self.moderator, (value) {
    return _then(_self.copyWith(moderator: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChallengePreview].
extension ChallengePreviewPatterns on ChallengePreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengePreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengePreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengePreview value)  $default,){
final _that = this;
switch (_that) {
case _ChallengePreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengePreview value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengePreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String challengeId,  ChallengeSettings settings,  DateTime startDate,  DateTime endDate,  CategorySnapshot category,  int participantCount,  bool moderatorAccepted,  int termsVersion,  PersonSnapshot owner,  PersonSnapshot moderator,  bool isMember,  ChallengeRole? inviteRole)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengePreview() when $default != null:
return $default(_that.challengeId,_that.settings,_that.startDate,_that.endDate,_that.category,_that.participantCount,_that.moderatorAccepted,_that.termsVersion,_that.owner,_that.moderator,_that.isMember,_that.inviteRole);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String challengeId,  ChallengeSettings settings,  DateTime startDate,  DateTime endDate,  CategorySnapshot category,  int participantCount,  bool moderatorAccepted,  int termsVersion,  PersonSnapshot owner,  PersonSnapshot moderator,  bool isMember,  ChallengeRole? inviteRole)  $default,) {final _that = this;
switch (_that) {
case _ChallengePreview():
return $default(_that.challengeId,_that.settings,_that.startDate,_that.endDate,_that.category,_that.participantCount,_that.moderatorAccepted,_that.termsVersion,_that.owner,_that.moderator,_that.isMember,_that.inviteRole);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String challengeId,  ChallengeSettings settings,  DateTime startDate,  DateTime endDate,  CategorySnapshot category,  int participantCount,  bool moderatorAccepted,  int termsVersion,  PersonSnapshot owner,  PersonSnapshot moderator,  bool isMember,  ChallengeRole? inviteRole)?  $default,) {final _that = this;
switch (_that) {
case _ChallengePreview() when $default != null:
return $default(_that.challengeId,_that.settings,_that.startDate,_that.endDate,_that.category,_that.participantCount,_that.moderatorAccepted,_that.termsVersion,_that.owner,_that.moderator,_that.isMember,_that.inviteRole);case _:
  return null;

}
}

}

/// @nodoc


class _ChallengePreview implements ChallengePreview {
  const _ChallengePreview({required this.challengeId, required this.settings, required this.startDate, required this.endDate, required this.category, required this.participantCount, required this.moderatorAccepted, required this.termsVersion, required this.owner, required this.moderator, required this.isMember, this.inviteRole});
  

@override final  String challengeId;
/// Without category and moderator ID, which the server keeps to itself.
@override final  ChallengeSettings settings;
@override final  DateTime startDate;
@override final  DateTime endDate;
@override final  CategorySnapshot category;
@override final  int participantCount;
@override final  bool moderatorAccepted;
/// Goes back with the answer, so that nobody agrees to terms they have not
/// seen (BR-15).
@override final  int termsVersion;
@override final  PersonSnapshot owner;
@override final  PersonSnapshot moderator;
@override final  bool isMember;
/// The caller's open invite.
@override final  ChallengeRole? inviteRole;

/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengePreviewCopyWith<_ChallengePreview> get copyWith => __$ChallengePreviewCopyWithImpl<_ChallengePreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengePreview&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.category, category) || other.category == category)&&(identical(other.participantCount, participantCount) || other.participantCount == participantCount)&&(identical(other.moderatorAccepted, moderatorAccepted) || other.moderatorAccepted == moderatorAccepted)&&(identical(other.termsVersion, termsVersion) || other.termsVersion == termsVersion)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.moderator, moderator) || other.moderator == moderator)&&(identical(other.isMember, isMember) || other.isMember == isMember)&&(identical(other.inviteRole, inviteRole) || other.inviteRole == inviteRole));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,settings,startDate,endDate,category,participantCount,moderatorAccepted,termsVersion,owner,moderator,isMember,inviteRole);
}

@override
String toString() {
    return 'ChallengePreview(challengeId: $challengeId, settings: $settings, startDate: $startDate, endDate: $endDate, category: $category, participantCount: $participantCount, moderatorAccepted: $moderatorAccepted, termsVersion: $termsVersion, owner: $owner, moderator: $moderator, isMember: $isMember, inviteRole: $inviteRole)';
}


}

/// @nodoc
abstract mixin class _$ChallengePreviewCopyWith<$Res> implements $ChallengePreviewCopyWith<$Res> {
  factory _$ChallengePreviewCopyWith(_ChallengePreview value, $Res Function(_ChallengePreview) _then) = __$ChallengePreviewCopyWithImpl;
@override @useResult
$Res call({
 String challengeId, ChallengeSettings settings, DateTime startDate, DateTime endDate, CategorySnapshot category, int participantCount, bool moderatorAccepted, int termsVersion, PersonSnapshot owner, PersonSnapshot moderator, bool isMember, ChallengeRole? inviteRole
});


@override $ChallengeSettingsCopyWith<$Res> get settings;@override $CategorySnapshotCopyWith<$Res> get category;@override $PersonSnapshotCopyWith<$Res> get owner;@override $PersonSnapshotCopyWith<$Res> get moderator;

}
/// @nodoc
class __$ChallengePreviewCopyWithImpl<$Res>
    implements _$ChallengePreviewCopyWith<$Res> {
  __$ChallengePreviewCopyWithImpl(this._self, this._then);

  final _ChallengePreview _self;
  final $Res Function(_ChallengePreview) _then;

/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? settings = null,Object? startDate = null,Object? endDate = null,Object? category = null,Object? participantCount = null,Object? moderatorAccepted = null,Object? termsVersion = null,Object? owner = null,Object? moderator = null,Object? isMember = null,Object? inviteRole = freezed,}) {
  return _then(_ChallengePreview(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ChallengeSettings,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategorySnapshot,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,moderatorAccepted: null == moderatorAccepted ? _self.moderatorAccepted : moderatorAccepted // ignore: cast_nullable_to_non_nullable
as bool,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as int,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as PersonSnapshot,moderator: null == moderator ? _self.moderator : moderator // ignore: cast_nullable_to_non_nullable
as PersonSnapshot,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,inviteRole: freezed == inviteRole ? _self.inviteRole : inviteRole // ignore: cast_nullable_to_non_nullable
as ChallengeRole?,
  ));
}

/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChallengeSettingsCopyWith<$Res> get settings {
  
  return $ChallengeSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategorySnapshotCopyWith<$Res> get category {
  
  return $CategorySnapshotCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonSnapshotCopyWith<$Res> get owner {
  
  return $PersonSnapshotCopyWith<$Res>(_self.owner, (value) {
    return _then(_self.copyWith(owner: value));
  });
}/// Create a copy of ChallengePreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonSnapshotCopyWith<$Res> get moderator {
  
  return $PersonSnapshotCopyWith<$Res>(_self.moderator, (value) {
    return _then(_self.copyWith(moderator: value));
  });
}
}

// dart format on
