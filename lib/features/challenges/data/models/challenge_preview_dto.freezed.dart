// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'challenge_preview_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChallengePreviewDto {

 String get challengeId; String get title; String get rules; int get startMs; int get endMs; String get timezone; Json get frequency; Json get checkInWindow; Json get proofRequirements; Json get penaltyRule; int get maxParticipants; int get participantCount; int get termsVersion; Json get owner; Json get moderator; bool get isMember; String? get description; Json? get categorySnapshot; bool get allowModeratorAsPlayer; bool get moderatorAccepted; String? get inviteRole;
/// Create a copy of ChallengePreviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengePreviewDtoCopyWith<ChallengePreviewDto> get copyWith => _$ChallengePreviewDtoCopyWithImpl<ChallengePreviewDto>(this as ChallengePreviewDto, _$identity);

  /// Serializes this ChallengePreviewDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChallengePreviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengePreviewDto&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.startMs, _this.startMs) || other.startMs == _this.startMs)&&(identical(other.endMs, _this.endMs) || other.endMs == _this.endMs)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&const DeepCollectionEquality().equals(other.frequency, _this.frequency)&&const DeepCollectionEquality().equals(other.checkInWindow, _this.checkInWindow)&&const DeepCollectionEquality().equals(other.proofRequirements, _this.proofRequirements)&&const DeepCollectionEquality().equals(other.penaltyRule, _this.penaltyRule)&&(identical(other.maxParticipants, _this.maxParticipants) || other.maxParticipants == _this.maxParticipants)&&(identical(other.participantCount, _this.participantCount) || other.participantCount == _this.participantCount)&&(identical(other.termsVersion, _this.termsVersion) || other.termsVersion == _this.termsVersion)&&const DeepCollectionEquality().equals(other.owner, _this.owner)&&const DeepCollectionEquality().equals(other.moderator, _this.moderator)&&(identical(other.isMember, _this.isMember) || other.isMember == _this.isMember)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.categorySnapshot, _this.categorySnapshot)&&(identical(other.allowModeratorAsPlayer, _this.allowModeratorAsPlayer) || other.allowModeratorAsPlayer == _this.allowModeratorAsPlayer)&&(identical(other.moderatorAccepted, _this.moderatorAccepted) || other.moderatorAccepted == _this.moderatorAccepted)&&(identical(other.inviteRole, _this.inviteRole) || other.inviteRole == _this.inviteRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChallengePreviewDto;
  return Object.hashAll([runtimeType,_this.challengeId,_this.title,_this.rules,_this.startMs,_this.endMs,_this.timezone,const DeepCollectionEquality().hash(_this.frequency),const DeepCollectionEquality().hash(_this.checkInWindow),const DeepCollectionEquality().hash(_this.proofRequirements),const DeepCollectionEquality().hash(_this.penaltyRule),_this.maxParticipants,_this.participantCount,_this.termsVersion,const DeepCollectionEquality().hash(_this.owner),const DeepCollectionEquality().hash(_this.moderator),_this.isMember,_this.description,const DeepCollectionEquality().hash(_this.categorySnapshot),_this.allowModeratorAsPlayer,_this.moderatorAccepted,_this.inviteRole]);
}

@override
String toString() {
  final _this = this as ChallengePreviewDto;
  return 'ChallengePreviewDto(challengeId: ${_this.challengeId}, title: ${_this.title}, rules: ${_this.rules}, startMs: ${_this.startMs}, endMs: ${_this.endMs}, timezone: ${_this.timezone}, frequency: ${_this.frequency}, checkInWindow: ${_this.checkInWindow}, proofRequirements: ${_this.proofRequirements}, penaltyRule: ${_this.penaltyRule}, maxParticipants: ${_this.maxParticipants}, participantCount: ${_this.participantCount}, termsVersion: ${_this.termsVersion}, owner: ${_this.owner}, moderator: ${_this.moderator}, isMember: ${_this.isMember}, description: ${_this.description}, categorySnapshot: ${_this.categorySnapshot}, allowModeratorAsPlayer: ${_this.allowModeratorAsPlayer}, moderatorAccepted: ${_this.moderatorAccepted}, inviteRole: ${_this.inviteRole})';
}


}

/// @nodoc
abstract mixin class $ChallengePreviewDtoCopyWith<$Res>  {
  factory $ChallengePreviewDtoCopyWith(ChallengePreviewDto value, $Res Function(ChallengePreviewDto) _then) = _$ChallengePreviewDtoCopyWithImpl;
@useResult
$Res call({
 String challengeId, String title, String rules, int startMs, int endMs, String timezone, Json frequency, Json checkInWindow, Json proofRequirements, Json penaltyRule, int maxParticipants, int participantCount, int termsVersion, Json owner, Json moderator, bool isMember, String? description, Json? categorySnapshot, bool allowModeratorAsPlayer, bool moderatorAccepted, String? inviteRole
});




}
/// @nodoc
class _$ChallengePreviewDtoCopyWithImpl<$Res>
    implements $ChallengePreviewDtoCopyWith<$Res> {
  _$ChallengePreviewDtoCopyWithImpl(this._self, this._then);

  final ChallengePreviewDto _self;
  final $Res Function(ChallengePreviewDto) _then;

/// Create a copy of ChallengePreviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? challengeId = null,Object? title = null,Object? rules = null,Object? startMs = null,Object? endMs = null,Object? timezone = null,Object? frequency = null,Object? checkInWindow = null,Object? proofRequirements = null,Object? penaltyRule = null,Object? maxParticipants = null,Object? participantCount = null,Object? termsVersion = null,Object? owner = null,Object? moderator = null,Object? isMember = null,Object? description = freezed,Object? categorySnapshot = freezed,Object? allowModeratorAsPlayer = null,Object? moderatorAccepted = null,Object? inviteRole = freezed,}) {
  return _then(ChallengePreviewDto(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as String,startMs: null == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int,endMs: null == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as Json,checkInWindow: null == checkInWindow ? _self.checkInWindow : checkInWindow // ignore: cast_nullable_to_non_nullable
as Json,proofRequirements: null == proofRequirements ? _self.proofRequirements : proofRequirements // ignore: cast_nullable_to_non_nullable
as Json,penaltyRule: null == penaltyRule ? _self.penaltyRule : penaltyRule // ignore: cast_nullable_to_non_nullable
as Json,maxParticipants: null == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as int,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as Json,moderator: null == moderator ? _self.moderator : moderator // ignore: cast_nullable_to_non_nullable
as Json,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categorySnapshot: freezed == categorySnapshot ? _self.categorySnapshot : categorySnapshot // ignore: cast_nullable_to_non_nullable
as Json?,allowModeratorAsPlayer: null == allowModeratorAsPlayer ? _self.allowModeratorAsPlayer : allowModeratorAsPlayer // ignore: cast_nullable_to_non_nullable
as bool,moderatorAccepted: null == moderatorAccepted ? _self.moderatorAccepted : moderatorAccepted // ignore: cast_nullable_to_non_nullable
as bool,inviteRole: freezed == inviteRole ? _self.inviteRole : inviteRole // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChallengePreviewDto].
extension ChallengePreviewDtoPatterns on ChallengePreviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengePreviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengePreviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengePreviewDto value)  $default,){
final _that = this;
switch (_that) {
case _ChallengePreviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengePreviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengePreviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String challengeId,  String title,  String rules,  int startMs,  int endMs,  String timezone,  Json frequency,  Json checkInWindow,  Json proofRequirements,  Json penaltyRule,  int maxParticipants,  int participantCount,  int termsVersion,  Json owner,  Json moderator,  bool isMember,  String? description,  Json? categorySnapshot,  bool allowModeratorAsPlayer,  bool moderatorAccepted,  String? inviteRole)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengePreviewDto() when $default != null:
return $default(_that.challengeId,_that.title,_that.rules,_that.startMs,_that.endMs,_that.timezone,_that.frequency,_that.checkInWindow,_that.proofRequirements,_that.penaltyRule,_that.maxParticipants,_that.participantCount,_that.termsVersion,_that.owner,_that.moderator,_that.isMember,_that.description,_that.categorySnapshot,_that.allowModeratorAsPlayer,_that.moderatorAccepted,_that.inviteRole);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String challengeId,  String title,  String rules,  int startMs,  int endMs,  String timezone,  Json frequency,  Json checkInWindow,  Json proofRequirements,  Json penaltyRule,  int maxParticipants,  int participantCount,  int termsVersion,  Json owner,  Json moderator,  bool isMember,  String? description,  Json? categorySnapshot,  bool allowModeratorAsPlayer,  bool moderatorAccepted,  String? inviteRole)  $default,) {final _that = this;
switch (_that) {
case _ChallengePreviewDto():
return $default(_that.challengeId,_that.title,_that.rules,_that.startMs,_that.endMs,_that.timezone,_that.frequency,_that.checkInWindow,_that.proofRequirements,_that.penaltyRule,_that.maxParticipants,_that.participantCount,_that.termsVersion,_that.owner,_that.moderator,_that.isMember,_that.description,_that.categorySnapshot,_that.allowModeratorAsPlayer,_that.moderatorAccepted,_that.inviteRole);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String challengeId,  String title,  String rules,  int startMs,  int endMs,  String timezone,  Json frequency,  Json checkInWindow,  Json proofRequirements,  Json penaltyRule,  int maxParticipants,  int participantCount,  int termsVersion,  Json owner,  Json moderator,  bool isMember,  String? description,  Json? categorySnapshot,  bool allowModeratorAsPlayer,  bool moderatorAccepted,  String? inviteRole)?  $default,) {final _that = this;
switch (_that) {
case _ChallengePreviewDto() when $default != null:
return $default(_that.challengeId,_that.title,_that.rules,_that.startMs,_that.endMs,_that.timezone,_that.frequency,_that.checkInWindow,_that.proofRequirements,_that.penaltyRule,_that.maxParticipants,_that.participantCount,_that.termsVersion,_that.owner,_that.moderator,_that.isMember,_that.description,_that.categorySnapshot,_that.allowModeratorAsPlayer,_that.moderatorAccepted,_that.inviteRole);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChallengePreviewDto extends ChallengePreviewDto {
  const _ChallengePreviewDto({required this.challengeId, required this.title, required this.rules, required this.startMs, required this.endMs, required this.timezone, required  Json frequency, required  Json checkInWindow, required  Json proofRequirements, required  Json penaltyRule, required this.maxParticipants, required this.participantCount, required this.termsVersion, required  Json owner, required  Json moderator, required this.isMember, this.description,  Json? categorySnapshot, this.allowModeratorAsPlayer = false, this.moderatorAccepted = false, this.inviteRole}): _frequency = frequency,_checkInWindow = checkInWindow,_proofRequirements = proofRequirements,_penaltyRule = penaltyRule,_owner = owner,_moderator = moderator,_categorySnapshot = categorySnapshot,super._();
  factory _ChallengePreviewDto.fromJson(Map<String, dynamic> json) => _$ChallengePreviewDtoFromJson(json);

@override final  String challengeId;
@override final  String title;
@override final  String rules;
@override final  int startMs;
@override final  int endMs;
@override final  String timezone;
 final  Json _frequency;
@override Json get frequency {
  if (_frequency is EqualUnmodifiableMapView) return _frequency;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_frequency);
}

 final  Json _checkInWindow;
@override Json get checkInWindow {
  if (_checkInWindow is EqualUnmodifiableMapView) return _checkInWindow;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_checkInWindow);
}

 final  Json _proofRequirements;
@override Json get proofRequirements {
  if (_proofRequirements is EqualUnmodifiableMapView) return _proofRequirements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_proofRequirements);
}

 final  Json _penaltyRule;
@override Json get penaltyRule {
  if (_penaltyRule is EqualUnmodifiableMapView) return _penaltyRule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_penaltyRule);
}

@override final  int maxParticipants;
@override final  int participantCount;
@override final  int termsVersion;
 final  Json _owner;
@override Json get owner {
  if (_owner is EqualUnmodifiableMapView) return _owner;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_owner);
}

 final  Json _moderator;
@override Json get moderator {
  if (_moderator is EqualUnmodifiableMapView) return _moderator;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_moderator);
}

@override final  bool isMember;
@override final  String? description;
 final  Json? _categorySnapshot;
@override Json? get categorySnapshot {
  final value = _categorySnapshot;
  if (value == null) return null;
  if (_categorySnapshot is EqualUnmodifiableMapView) return _categorySnapshot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey() final  bool allowModeratorAsPlayer;
@override@JsonKey() final  bool moderatorAccepted;
@override final  String? inviteRole;

/// Create a copy of ChallengePreviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengePreviewDtoCopyWith<_ChallengePreviewDto> get copyWith => __$ChallengePreviewDtoCopyWithImpl<_ChallengePreviewDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChallengePreviewDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengePreviewDto&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&const DeepCollectionEquality().equals(other.frequency, _frequency)&&const DeepCollectionEquality().equals(other.checkInWindow, _checkInWindow)&&const DeepCollectionEquality().equals(other.proofRequirements, _proofRequirements)&&const DeepCollectionEquality().equals(other.penaltyRule, _penaltyRule)&&(identical(other.maxParticipants, maxParticipants) || other.maxParticipants == maxParticipants)&&(identical(other.participantCount, participantCount) || other.participantCount == participantCount)&&(identical(other.termsVersion, termsVersion) || other.termsVersion == termsVersion)&&const DeepCollectionEquality().equals(other.owner, _owner)&&const DeepCollectionEquality().equals(other.moderator, _moderator)&&(identical(other.isMember, isMember) || other.isMember == isMember)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.categorySnapshot, _categorySnapshot)&&(identical(other.allowModeratorAsPlayer, allowModeratorAsPlayer) || other.allowModeratorAsPlayer == allowModeratorAsPlayer)&&(identical(other.moderatorAccepted, moderatorAccepted) || other.moderatorAccepted == moderatorAccepted)&&(identical(other.inviteRole, inviteRole) || other.inviteRole == inviteRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,challengeId,title,rules,startMs,endMs,timezone,const DeepCollectionEquality().hash(_frequency),const DeepCollectionEquality().hash(_checkInWindow),const DeepCollectionEquality().hash(_proofRequirements),const DeepCollectionEquality().hash(_penaltyRule),maxParticipants,participantCount,termsVersion,const DeepCollectionEquality().hash(_owner),const DeepCollectionEquality().hash(_moderator),isMember,description,const DeepCollectionEquality().hash(_categorySnapshot),allowModeratorAsPlayer,moderatorAccepted,inviteRole]);
}

@override
String toString() {
    return 'ChallengePreviewDto(challengeId: $challengeId, title: $title, rules: $rules, startMs: $startMs, endMs: $endMs, timezone: $timezone, frequency: $frequency, checkInWindow: $checkInWindow, proofRequirements: $proofRequirements, penaltyRule: $penaltyRule, maxParticipants: $maxParticipants, participantCount: $participantCount, termsVersion: $termsVersion, owner: $owner, moderator: $moderator, isMember: $isMember, description: $description, categorySnapshot: $categorySnapshot, allowModeratorAsPlayer: $allowModeratorAsPlayer, moderatorAccepted: $moderatorAccepted, inviteRole: $inviteRole)';
}


}

/// @nodoc
abstract mixin class _$ChallengePreviewDtoCopyWith<$Res> implements $ChallengePreviewDtoCopyWith<$Res> {
  factory _$ChallengePreviewDtoCopyWith(_ChallengePreviewDto value, $Res Function(_ChallengePreviewDto) _then) = __$ChallengePreviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String challengeId, String title, String rules, int startMs, int endMs, String timezone, Json frequency, Json checkInWindow, Json proofRequirements, Json penaltyRule, int maxParticipants, int participantCount, int termsVersion, Json owner, Json moderator, bool isMember, String? description, Json? categorySnapshot, bool allowModeratorAsPlayer, bool moderatorAccepted, String? inviteRole
});




}
/// @nodoc
class __$ChallengePreviewDtoCopyWithImpl<$Res>
    implements _$ChallengePreviewDtoCopyWith<$Res> {
  __$ChallengePreviewDtoCopyWithImpl(this._self, this._then);

  final _ChallengePreviewDto _self;
  final $Res Function(_ChallengePreviewDto) _then;

/// Create a copy of ChallengePreviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? title = null,Object? rules = null,Object? startMs = null,Object? endMs = null,Object? timezone = null,Object? frequency = null,Object? checkInWindow = null,Object? proofRequirements = null,Object? penaltyRule = null,Object? maxParticipants = null,Object? participantCount = null,Object? termsVersion = null,Object? owner = null,Object? moderator = null,Object? isMember = null,Object? description = freezed,Object? categorySnapshot = freezed,Object? allowModeratorAsPlayer = null,Object? moderatorAccepted = null,Object? inviteRole = freezed,}) {
  return _then(_ChallengePreviewDto(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as String,startMs: null == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int,endMs: null == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,frequency: null == frequency ? _self._frequency : frequency // ignore: cast_nullable_to_non_nullable
as Json,checkInWindow: null == checkInWindow ? _self._checkInWindow : checkInWindow // ignore: cast_nullable_to_non_nullable
as Json,proofRequirements: null == proofRequirements ? _self._proofRequirements : proofRequirements // ignore: cast_nullable_to_non_nullable
as Json,penaltyRule: null == penaltyRule ? _self._penaltyRule : penaltyRule // ignore: cast_nullable_to_non_nullable
as Json,maxParticipants: null == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as int,owner: null == owner ? _self._owner : owner // ignore: cast_nullable_to_non_nullable
as Json,moderator: null == moderator ? _self._moderator : moderator // ignore: cast_nullable_to_non_nullable
as Json,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categorySnapshot: freezed == categorySnapshot ? _self._categorySnapshot : categorySnapshot // ignore: cast_nullable_to_non_nullable
as Json?,allowModeratorAsPlayer: null == allowModeratorAsPlayer ? _self.allowModeratorAsPlayer : allowModeratorAsPlayer // ignore: cast_nullable_to_non_nullable
as bool,moderatorAccepted: null == moderatorAccepted ? _self.moderatorAccepted : moderatorAccepted // ignore: cast_nullable_to_non_nullable
as bool,inviteRole: freezed == inviteRole ? _self.inviteRole : inviteRole // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
