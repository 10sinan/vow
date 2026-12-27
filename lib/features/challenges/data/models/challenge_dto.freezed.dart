// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'challenge_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChallengeDto {

 String get id; String get ownerId; String get status; String get title;@TimestampConverter() DateTime? get startDate;@TimestampConverter() DateTime? get endDate; String get timezone; String? get description; String get categoryId; Json get categorySnapshot; String get rules; String get moderatorId; bool get moderatorAccepted; bool get allowModeratorAsPlayer; Json get frequency; Json get checkInWindow; Json get proofRequirements; Json get penaltyRule; int get maxParticipants; int get participantCount; List<String> get memberIds; String? get inviteCode; int get termsVersion;@TimestampConverter() DateTime? get startedAt; String? get cancelReason; List<String> get winnerIds;@TimestampConverter() DateTime? get updatedAt;
/// Create a copy of ChallengeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeDtoCopyWith<ChallengeDto> get copyWith => _$ChallengeDtoCopyWithImpl<ChallengeDto>(this as ChallengeDto, _$identity);

  /// Serializes this ChallengeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChallengeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&const DeepCollectionEquality().equals(other.categorySnapshot, _this.categorySnapshot)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.moderatorId, _this.moderatorId) || other.moderatorId == _this.moderatorId)&&(identical(other.moderatorAccepted, _this.moderatorAccepted) || other.moderatorAccepted == _this.moderatorAccepted)&&(identical(other.allowModeratorAsPlayer, _this.allowModeratorAsPlayer) || other.allowModeratorAsPlayer == _this.allowModeratorAsPlayer)&&const DeepCollectionEquality().equals(other.frequency, _this.frequency)&&const DeepCollectionEquality().equals(other.checkInWindow, _this.checkInWindow)&&const DeepCollectionEquality().equals(other.proofRequirements, _this.proofRequirements)&&const DeepCollectionEquality().equals(other.penaltyRule, _this.penaltyRule)&&(identical(other.maxParticipants, _this.maxParticipants) || other.maxParticipants == _this.maxParticipants)&&(identical(other.participantCount, _this.participantCount) || other.participantCount == _this.participantCount)&&const DeepCollectionEquality().equals(other.memberIds, _this.memberIds)&&(identical(other.inviteCode, _this.inviteCode) || other.inviteCode == _this.inviteCode)&&(identical(other.termsVersion, _this.termsVersion) || other.termsVersion == _this.termsVersion)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&const DeepCollectionEquality().equals(other.winnerIds, _this.winnerIds)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChallengeDto;
  return Object.hashAll([runtimeType,_this.id,_this.ownerId,_this.status,_this.title,_this.startDate,_this.endDate,_this.timezone,_this.description,_this.categoryId,const DeepCollectionEquality().hash(_this.categorySnapshot),_this.rules,_this.moderatorId,_this.moderatorAccepted,_this.allowModeratorAsPlayer,const DeepCollectionEquality().hash(_this.frequency),const DeepCollectionEquality().hash(_this.checkInWindow),const DeepCollectionEquality().hash(_this.proofRequirements),const DeepCollectionEquality().hash(_this.penaltyRule),_this.maxParticipants,_this.participantCount,const DeepCollectionEquality().hash(_this.memberIds),_this.inviteCode,_this.termsVersion,_this.startedAt,_this.cancelReason,const DeepCollectionEquality().hash(_this.winnerIds),_this.updatedAt]);
}

@override
String toString() {
  final _this = this as ChallengeDto;
  return 'ChallengeDto(id: ${_this.id}, ownerId: ${_this.ownerId}, status: ${_this.status}, title: ${_this.title}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, timezone: ${_this.timezone}, description: ${_this.description}, categoryId: ${_this.categoryId}, categorySnapshot: ${_this.categorySnapshot}, rules: ${_this.rules}, moderatorId: ${_this.moderatorId}, moderatorAccepted: ${_this.moderatorAccepted}, allowModeratorAsPlayer: ${_this.allowModeratorAsPlayer}, frequency: ${_this.frequency}, checkInWindow: ${_this.checkInWindow}, proofRequirements: ${_this.proofRequirements}, penaltyRule: ${_this.penaltyRule}, maxParticipants: ${_this.maxParticipants}, participantCount: ${_this.participantCount}, memberIds: ${_this.memberIds}, inviteCode: ${_this.inviteCode}, termsVersion: ${_this.termsVersion}, startedAt: ${_this.startedAt}, cancelReason: ${_this.cancelReason}, winnerIds: ${_this.winnerIds}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ChallengeDtoCopyWith<$Res>  {
  factory $ChallengeDtoCopyWith(ChallengeDto value, $Res Function(ChallengeDto) _then) = _$ChallengeDtoCopyWithImpl;
@useResult
$Res call({
 String id, String ownerId, String status, String title,@TimestampConverter() DateTime? startDate,@TimestampConverter() DateTime? endDate, String timezone, String? description, String categoryId, Json categorySnapshot, String rules, String moderatorId, bool moderatorAccepted, bool allowModeratorAsPlayer, Json frequency, Json checkInWindow, Json proofRequirements, Json penaltyRule, int maxParticipants, int participantCount, List<String> memberIds, String? inviteCode, int termsVersion,@TimestampConverter() DateTime? startedAt, String? cancelReason, List<String> winnerIds,@TimestampConverter() DateTime? updatedAt
});




}
/// @nodoc
class _$ChallengeDtoCopyWithImpl<$Res>
    implements $ChallengeDtoCopyWith<$Res> {
  _$ChallengeDtoCopyWithImpl(this._self, this._then);

  final ChallengeDto _self;
  final $Res Function(ChallengeDto) _then;

/// Create a copy of ChallengeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? status = null,Object? title = null,Object? startDate = freezed,Object? endDate = freezed,Object? timezone = null,Object? description = freezed,Object? categoryId = null,Object? categorySnapshot = null,Object? rules = null,Object? moderatorId = null,Object? moderatorAccepted = null,Object? allowModeratorAsPlayer = null,Object? frequency = null,Object? checkInWindow = null,Object? proofRequirements = null,Object? penaltyRule = null,Object? maxParticipants = null,Object? participantCount = null,Object? memberIds = null,Object? inviteCode = freezed,Object? termsVersion = null,Object? startedAt = freezed,Object? cancelReason = freezed,Object? winnerIds = null,Object? updatedAt = freezed,}) {
  return _then(ChallengeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,categorySnapshot: null == categorySnapshot ? _self.categorySnapshot : categorySnapshot // ignore: cast_nullable_to_non_nullable
as Json,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as String,moderatorId: null == moderatorId ? _self.moderatorId : moderatorId // ignore: cast_nullable_to_non_nullable
as String,moderatorAccepted: null == moderatorAccepted ? _self.moderatorAccepted : moderatorAccepted // ignore: cast_nullable_to_non_nullable
as bool,allowModeratorAsPlayer: null == allowModeratorAsPlayer ? _self.allowModeratorAsPlayer : allowModeratorAsPlayer // ignore: cast_nullable_to_non_nullable
as bool,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as Json,checkInWindow: null == checkInWindow ? _self.checkInWindow : checkInWindow // ignore: cast_nullable_to_non_nullable
as Json,proofRequirements: null == proofRequirements ? _self.proofRequirements : proofRequirements // ignore: cast_nullable_to_non_nullable
as Json,penaltyRule: null == penaltyRule ? _self.penaltyRule : penaltyRule // ignore: cast_nullable_to_non_nullable
as Json,maxParticipants: null == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,memberIds: null == memberIds ? _self.memberIds : memberIds // ignore: cast_nullable_to_non_nullable
as List<String>,inviteCode: freezed == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String?,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as int,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,winnerIds: null == winnerIds ? _self.winnerIds : winnerIds // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChallengeDto].
extension ChallengeDtoPatterns on ChallengeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengeDto value)  $default,){
final _that = this;
switch (_that) {
case _ChallengeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengeDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ownerId,  String status,  String title, @TimestampConverter()  DateTime? startDate, @TimestampConverter()  DateTime? endDate,  String timezone,  String? description,  String categoryId,  Json categorySnapshot,  String rules,  String moderatorId,  bool moderatorAccepted,  bool allowModeratorAsPlayer,  Json frequency,  Json checkInWindow,  Json proofRequirements,  Json penaltyRule,  int maxParticipants,  int participantCount,  List<String> memberIds,  String? inviteCode,  int termsVersion, @TimestampConverter()  DateTime? startedAt,  String? cancelReason,  List<String> winnerIds, @TimestampConverter()  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengeDto() when $default != null:
return $default(_that.id,_that.ownerId,_that.status,_that.title,_that.startDate,_that.endDate,_that.timezone,_that.description,_that.categoryId,_that.categorySnapshot,_that.rules,_that.moderatorId,_that.moderatorAccepted,_that.allowModeratorAsPlayer,_that.frequency,_that.checkInWindow,_that.proofRequirements,_that.penaltyRule,_that.maxParticipants,_that.participantCount,_that.memberIds,_that.inviteCode,_that.termsVersion,_that.startedAt,_that.cancelReason,_that.winnerIds,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ownerId,  String status,  String title, @TimestampConverter()  DateTime? startDate, @TimestampConverter()  DateTime? endDate,  String timezone,  String? description,  String categoryId,  Json categorySnapshot,  String rules,  String moderatorId,  bool moderatorAccepted,  bool allowModeratorAsPlayer,  Json frequency,  Json checkInWindow,  Json proofRequirements,  Json penaltyRule,  int maxParticipants,  int participantCount,  List<String> memberIds,  String? inviteCode,  int termsVersion, @TimestampConverter()  DateTime? startedAt,  String? cancelReason,  List<String> winnerIds, @TimestampConverter()  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _ChallengeDto():
return $default(_that.id,_that.ownerId,_that.status,_that.title,_that.startDate,_that.endDate,_that.timezone,_that.description,_that.categoryId,_that.categorySnapshot,_that.rules,_that.moderatorId,_that.moderatorAccepted,_that.allowModeratorAsPlayer,_that.frequency,_that.checkInWindow,_that.proofRequirements,_that.penaltyRule,_that.maxParticipants,_that.participantCount,_that.memberIds,_that.inviteCode,_that.termsVersion,_that.startedAt,_that.cancelReason,_that.winnerIds,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ownerId,  String status,  String title, @TimestampConverter()  DateTime? startDate, @TimestampConverter()  DateTime? endDate,  String timezone,  String? description,  String categoryId,  Json categorySnapshot,  String rules,  String moderatorId,  bool moderatorAccepted,  bool allowModeratorAsPlayer,  Json frequency,  Json checkInWindow,  Json proofRequirements,  Json penaltyRule,  int maxParticipants,  int participantCount,  List<String> memberIds,  String? inviteCode,  int termsVersion, @TimestampConverter()  DateTime? startedAt,  String? cancelReason,  List<String> winnerIds, @TimestampConverter()  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ChallengeDto() when $default != null:
return $default(_that.id,_that.ownerId,_that.status,_that.title,_that.startDate,_that.endDate,_that.timezone,_that.description,_that.categoryId,_that.categorySnapshot,_that.rules,_that.moderatorId,_that.moderatorAccepted,_that.allowModeratorAsPlayer,_that.frequency,_that.checkInWindow,_that.proofRequirements,_that.penaltyRule,_that.maxParticipants,_that.participantCount,_that.memberIds,_that.inviteCode,_that.termsVersion,_that.startedAt,_that.cancelReason,_that.winnerIds,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChallengeDto extends ChallengeDto {
  const _ChallengeDto({required this.id, required this.ownerId, required this.status, required this.title, @TimestampConverter() required this.startDate, @TimestampConverter() required this.endDate, required this.timezone, this.description, this.categoryId = '',  Json categorySnapshot = const <String, dynamic>{}, this.rules = '', this.moderatorId = '', this.moderatorAccepted = false, this.allowModeratorAsPlayer = false,  Json frequency = const <String, dynamic>{},  Json checkInWindow = const <String, dynamic>{},  Json proofRequirements = const <String, dynamic>{},  Json penaltyRule = const <String, dynamic>{}, this.maxParticipants = 10, this.participantCount = 0,  List<String> memberIds = const <String>[], this.inviteCode, this.termsVersion = 1, @TimestampConverter() this.startedAt, this.cancelReason,  List<String> winnerIds = const <String>[], @TimestampConverter() this.updatedAt}): _categorySnapshot = categorySnapshot,_frequency = frequency,_checkInWindow = checkInWindow,_proofRequirements = proofRequirements,_penaltyRule = penaltyRule,_memberIds = memberIds,_winnerIds = winnerIds,super._();
  factory _ChallengeDto.fromJson(Map<String, dynamic> json) => _$ChallengeDtoFromJson(json);

@override final  String id;
@override final  String ownerId;
@override final  String status;
@override final  String title;
@override@TimestampConverter() final  DateTime? startDate;
@override@TimestampConverter() final  DateTime? endDate;
@override final  String timezone;
@override final  String? description;
@override@JsonKey() final  String categoryId;
 final  Json _categorySnapshot;
@override@JsonKey() Json get categorySnapshot {
  if (_categorySnapshot is EqualUnmodifiableMapView) return _categorySnapshot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_categorySnapshot);
}

@override@JsonKey() final  String rules;
@override@JsonKey() final  String moderatorId;
@override@JsonKey() final  bool moderatorAccepted;
@override@JsonKey() final  bool allowModeratorAsPlayer;
 final  Json _frequency;
@override@JsonKey() Json get frequency {
  if (_frequency is EqualUnmodifiableMapView) return _frequency;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_frequency);
}

 final  Json _checkInWindow;
@override@JsonKey() Json get checkInWindow {
  if (_checkInWindow is EqualUnmodifiableMapView) return _checkInWindow;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_checkInWindow);
}

 final  Json _proofRequirements;
@override@JsonKey() Json get proofRequirements {
  if (_proofRequirements is EqualUnmodifiableMapView) return _proofRequirements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_proofRequirements);
}

 final  Json _penaltyRule;
@override@JsonKey() Json get penaltyRule {
  if (_penaltyRule is EqualUnmodifiableMapView) return _penaltyRule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_penaltyRule);
}

@override@JsonKey() final  int maxParticipants;
@override@JsonKey() final  int participantCount;
 final  List<String> _memberIds;
@override@JsonKey() List<String> get memberIds {
  if (_memberIds is EqualUnmodifiableListView) return _memberIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_memberIds);
}

@override final  String? inviteCode;
@override@JsonKey() final  int termsVersion;
@override@TimestampConverter() final  DateTime? startedAt;
@override final  String? cancelReason;
 final  List<String> _winnerIds;
@override@JsonKey() List<String> get winnerIds {
  if (_winnerIds is EqualUnmodifiableListView) return _winnerIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_winnerIds);
}

@override@TimestampConverter() final  DateTime? updatedAt;

/// Create a copy of ChallengeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengeDtoCopyWith<_ChallengeDto> get copyWith => __$ChallengeDtoCopyWithImpl<_ChallengeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChallengeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengeDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.status, status) || other.status == status)&&(identical(other.title, title) || other.title == title)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.description, description) || other.description == description)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&const DeepCollectionEquality().equals(other.categorySnapshot, _categorySnapshot)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.moderatorId, moderatorId) || other.moderatorId == moderatorId)&&(identical(other.moderatorAccepted, moderatorAccepted) || other.moderatorAccepted == moderatorAccepted)&&(identical(other.allowModeratorAsPlayer, allowModeratorAsPlayer) || other.allowModeratorAsPlayer == allowModeratorAsPlayer)&&const DeepCollectionEquality().equals(other.frequency, _frequency)&&const DeepCollectionEquality().equals(other.checkInWindow, _checkInWindow)&&const DeepCollectionEquality().equals(other.proofRequirements, _proofRequirements)&&const DeepCollectionEquality().equals(other.penaltyRule, _penaltyRule)&&(identical(other.maxParticipants, maxParticipants) || other.maxParticipants == maxParticipants)&&(identical(other.participantCount, participantCount) || other.participantCount == participantCount)&&const DeepCollectionEquality().equals(other.memberIds, _memberIds)&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&(identical(other.termsVersion, termsVersion) || other.termsVersion == termsVersion)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&const DeepCollectionEquality().equals(other.winnerIds, _winnerIds)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,ownerId,status,title,startDate,endDate,timezone,description,categoryId,const DeepCollectionEquality().hash(_categorySnapshot),rules,moderatorId,moderatorAccepted,allowModeratorAsPlayer,const DeepCollectionEquality().hash(_frequency),const DeepCollectionEquality().hash(_checkInWindow),const DeepCollectionEquality().hash(_proofRequirements),const DeepCollectionEquality().hash(_penaltyRule),maxParticipants,participantCount,const DeepCollectionEquality().hash(_memberIds),inviteCode,termsVersion,startedAt,cancelReason,const DeepCollectionEquality().hash(_winnerIds),updatedAt]);
}

@override
String toString() {
    return 'ChallengeDto(id: $id, ownerId: $ownerId, status: $status, title: $title, startDate: $startDate, endDate: $endDate, timezone: $timezone, description: $description, categoryId: $categoryId, categorySnapshot: $categorySnapshot, rules: $rules, moderatorId: $moderatorId, moderatorAccepted: $moderatorAccepted, allowModeratorAsPlayer: $allowModeratorAsPlayer, frequency: $frequency, checkInWindow: $checkInWindow, proofRequirements: $proofRequirements, penaltyRule: $penaltyRule, maxParticipants: $maxParticipants, participantCount: $participantCount, memberIds: $memberIds, inviteCode: $inviteCode, termsVersion: $termsVersion, startedAt: $startedAt, cancelReason: $cancelReason, winnerIds: $winnerIds, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ChallengeDtoCopyWith<$Res> implements $ChallengeDtoCopyWith<$Res> {
  factory _$ChallengeDtoCopyWith(_ChallengeDto value, $Res Function(_ChallengeDto) _then) = __$ChallengeDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String ownerId, String status, String title,@TimestampConverter() DateTime? startDate,@TimestampConverter() DateTime? endDate, String timezone, String? description, String categoryId, Json categorySnapshot, String rules, String moderatorId, bool moderatorAccepted, bool allowModeratorAsPlayer, Json frequency, Json checkInWindow, Json proofRequirements, Json penaltyRule, int maxParticipants, int participantCount, List<String> memberIds, String? inviteCode, int termsVersion,@TimestampConverter() DateTime? startedAt, String? cancelReason, List<String> winnerIds,@TimestampConverter() DateTime? updatedAt
});




}
/// @nodoc
class __$ChallengeDtoCopyWithImpl<$Res>
    implements _$ChallengeDtoCopyWith<$Res> {
  __$ChallengeDtoCopyWithImpl(this._self, this._then);

  final _ChallengeDto _self;
  final $Res Function(_ChallengeDto) _then;

/// Create a copy of ChallengeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? status = null,Object? title = null,Object? startDate = freezed,Object? endDate = freezed,Object? timezone = null,Object? description = freezed,Object? categoryId = null,Object? categorySnapshot = null,Object? rules = null,Object? moderatorId = null,Object? moderatorAccepted = null,Object? allowModeratorAsPlayer = null,Object? frequency = null,Object? checkInWindow = null,Object? proofRequirements = null,Object? penaltyRule = null,Object? maxParticipants = null,Object? participantCount = null,Object? memberIds = null,Object? inviteCode = freezed,Object? termsVersion = null,Object? startedAt = freezed,Object? cancelReason = freezed,Object? winnerIds = null,Object? updatedAt = freezed,}) {
  return _then(_ChallengeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,categorySnapshot: null == categorySnapshot ? _self._categorySnapshot : categorySnapshot // ignore: cast_nullable_to_non_nullable
as Json,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as String,moderatorId: null == moderatorId ? _self.moderatorId : moderatorId // ignore: cast_nullable_to_non_nullable
as String,moderatorAccepted: null == moderatorAccepted ? _self.moderatorAccepted : moderatorAccepted // ignore: cast_nullable_to_non_nullable
as bool,allowModeratorAsPlayer: null == allowModeratorAsPlayer ? _self.allowModeratorAsPlayer : allowModeratorAsPlayer // ignore: cast_nullable_to_non_nullable
as bool,frequency: null == frequency ? _self._frequency : frequency // ignore: cast_nullable_to_non_nullable
as Json,checkInWindow: null == checkInWindow ? _self._checkInWindow : checkInWindow // ignore: cast_nullable_to_non_nullable
as Json,proofRequirements: null == proofRequirements ? _self._proofRequirements : proofRequirements // ignore: cast_nullable_to_non_nullable
as Json,penaltyRule: null == penaltyRule ? _self._penaltyRule : penaltyRule // ignore: cast_nullable_to_non_nullable
as Json,maxParticipants: null == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,memberIds: null == memberIds ? _self._memberIds : memberIds // ignore: cast_nullable_to_non_nullable
as List<String>,inviteCode: freezed == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String?,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as int,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,winnerIds: null == winnerIds ? _self._winnerIds : winnerIds // ignore: cast_nullable_to_non_nullable
as List<String>,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
