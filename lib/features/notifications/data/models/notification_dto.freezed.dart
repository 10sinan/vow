// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationDto {

 String get id; String get type; String? get actorId; String? get challengeId; String? get checkInId; NotificationParamsDto get params; bool get isRead;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationDtoCopyWith<NotificationDto> get copyWith => _$NotificationDtoCopyWithImpl<NotificationDto>(this as NotificationDto, _$identity);

  /// Serializes this NotificationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.actorId, _this.actorId) || other.actorId == _this.actorId)&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.checkInId, _this.checkInId) || other.checkInId == _this.checkInId)&&(identical(other.params, _this.params) || other.params == _this.params)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationDto;
  return Object.hash(runtimeType,_this.id,_this.type,_this.actorId,_this.challengeId,_this.checkInId,_this.params,_this.isRead,_this.createdAt);
}

@override
String toString() {
  final _this = this as NotificationDto;
  return 'NotificationDto(id: ${_this.id}, type: ${_this.type}, actorId: ${_this.actorId}, challengeId: ${_this.challengeId}, checkInId: ${_this.checkInId}, params: ${_this.params}, isRead: ${_this.isRead}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $NotificationDtoCopyWith<$Res>  {
  factory $NotificationDtoCopyWith(NotificationDto value, $Res Function(NotificationDto) _then) = _$NotificationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String type, String? actorId, String? challengeId, String? checkInId, NotificationParamsDto params, bool isRead,@TimestampConverter() DateTime? createdAt
});


$NotificationParamsDtoCopyWith<$Res> get params;

}
/// @nodoc
class _$NotificationDtoCopyWithImpl<$Res>
    implements $NotificationDtoCopyWith<$Res> {
  _$NotificationDtoCopyWithImpl(this._self, this._then);

  final NotificationDto _self;
  final $Res Function(NotificationDto) _then;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? actorId = freezed,Object? challengeId = freezed,Object? checkInId = freezed,Object? params = null,Object? isRead = null,Object? createdAt = freezed,}) {
  return _then(NotificationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,challengeId: freezed == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String?,checkInId: freezed == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String?,params: null == params ? _self.params : params // ignore: cast_nullable_to_non_nullable
as NotificationParamsDto,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationParamsDtoCopyWith<$Res> get params {
  
  return $NotificationParamsDtoCopyWith<$Res>(_self.params, (value) {
    return _then(_self.copyWith(params: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationDto].
extension NotificationDtoPatterns on NotificationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationDto value)  $default,){
final _that = this;
switch (_that) {
case _NotificationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationDto value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String? actorId,  String? challengeId,  String? checkInId,  NotificationParamsDto params,  bool isRead, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
return $default(_that.id,_that.type,_that.actorId,_that.challengeId,_that.checkInId,_that.params,_that.isRead,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String? actorId,  String? challengeId,  String? checkInId,  NotificationParamsDto params,  bool isRead, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _NotificationDto():
return $default(_that.id,_that.type,_that.actorId,_that.challengeId,_that.checkInId,_that.params,_that.isRead,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String? actorId,  String? challengeId,  String? checkInId,  NotificationParamsDto params,  bool isRead, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
return $default(_that.id,_that.type,_that.actorId,_that.challengeId,_that.checkInId,_that.params,_that.isRead,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationDto extends NotificationDto {
  const _NotificationDto({required this.id, required this.type, this.actorId, this.challengeId, this.checkInId, this.params = const NotificationParamsDto(), this.isRead = false, @TimestampConverter() this.createdAt}): super._();
  factory _NotificationDto.fromJson(Map<String, dynamic> json) => _$NotificationDtoFromJson(json);

@override final  String id;
@override final  String type;
@override final  String? actorId;
@override final  String? challengeId;
@override final  String? checkInId;
@override@JsonKey() final  NotificationParamsDto params;
@override@JsonKey() final  bool isRead;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationDtoCopyWith<_NotificationDto> get copyWith => __$NotificationDtoCopyWithImpl<_NotificationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.checkInId, checkInId) || other.checkInId == checkInId)&&(identical(other.params, params) || other.params == params)&&(identical(other.isRead, isRead) || other.isRead == isRead)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,actorId,challengeId,checkInId,params,isRead,createdAt);
}

@override
String toString() {
    return 'NotificationDto(id: $id, type: $type, actorId: $actorId, challengeId: $challengeId, checkInId: $checkInId, params: $params, isRead: $isRead, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$NotificationDtoCopyWith<$Res> implements $NotificationDtoCopyWith<$Res> {
  factory _$NotificationDtoCopyWith(_NotificationDto value, $Res Function(_NotificationDto) _then) = __$NotificationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String? actorId, String? challengeId, String? checkInId, NotificationParamsDto params, bool isRead,@TimestampConverter() DateTime? createdAt
});


@override $NotificationParamsDtoCopyWith<$Res> get params;

}
/// @nodoc
class __$NotificationDtoCopyWithImpl<$Res>
    implements _$NotificationDtoCopyWith<$Res> {
  __$NotificationDtoCopyWithImpl(this._self, this._then);

  final _NotificationDto _self;
  final $Res Function(_NotificationDto) _then;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? actorId = freezed,Object? challengeId = freezed,Object? checkInId = freezed,Object? params = null,Object? isRead = null,Object? createdAt = freezed,}) {
  return _then(_NotificationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,challengeId: freezed == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String?,checkInId: freezed == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String?,params: null == params ? _self.params : params // ignore: cast_nullable_to_non_nullable
as NotificationParamsDto,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationParamsDtoCopyWith<$Res> get params {
  
  return $NotificationParamsDtoCopyWith<$Res>(_self.params, (value) {
    return _then(_self.copyWith(params: value));
  });
}
}


/// @nodoc
mixin _$NotificationParamsDto {

 String? get challengeTitle; String? get cancelReason; int? get count; String? get dayKey; String? get decision; int? get points; bool? get hasTask; LocalizedTextDto? get badgeName; String? get icon; String? get reason;
/// Create a copy of NotificationParamsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationParamsDtoCopyWith<NotificationParamsDto> get copyWith => _$NotificationParamsDtoCopyWithImpl<NotificationParamsDto>(this as NotificationParamsDto, _$identity);

  /// Serializes this NotificationParamsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationParamsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationParamsDto&&(identical(other.challengeTitle, _this.challengeTitle) || other.challengeTitle == _this.challengeTitle)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.dayKey, _this.dayKey) || other.dayKey == _this.dayKey)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.hasTask, _this.hasTask) || other.hasTask == _this.hasTask)&&(identical(other.badgeName, _this.badgeName) || other.badgeName == _this.badgeName)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationParamsDto;
  return Object.hash(runtimeType,_this.challengeTitle,_this.cancelReason,_this.count,_this.dayKey,_this.decision,_this.points,_this.hasTask,_this.badgeName,_this.icon,_this.reason);
}

@override
String toString() {
  final _this = this as NotificationParamsDto;
  return 'NotificationParamsDto(challengeTitle: ${_this.challengeTitle}, cancelReason: ${_this.cancelReason}, count: ${_this.count}, dayKey: ${_this.dayKey}, decision: ${_this.decision}, points: ${_this.points}, hasTask: ${_this.hasTask}, badgeName: ${_this.badgeName}, icon: ${_this.icon}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $NotificationParamsDtoCopyWith<$Res>  {
  factory $NotificationParamsDtoCopyWith(NotificationParamsDto value, $Res Function(NotificationParamsDto) _then) = _$NotificationParamsDtoCopyWithImpl;
@useResult
$Res call({
 String? challengeTitle, String? cancelReason, int? count, String? dayKey, String? decision, int? points, bool? hasTask, LocalizedTextDto? badgeName, String? icon, String? reason
});


$LocalizedTextDtoCopyWith<$Res>? get badgeName;

}
/// @nodoc
class _$NotificationParamsDtoCopyWithImpl<$Res>
    implements $NotificationParamsDtoCopyWith<$Res> {
  _$NotificationParamsDtoCopyWithImpl(this._self, this._then);

  final NotificationParamsDto _self;
  final $Res Function(NotificationParamsDto) _then;

/// Create a copy of NotificationParamsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? challengeTitle = freezed,Object? cancelReason = freezed,Object? count = freezed,Object? dayKey = freezed,Object? decision = freezed,Object? points = freezed,Object? hasTask = freezed,Object? badgeName = freezed,Object? icon = freezed,Object? reason = freezed,}) {
  return _then(NotificationParamsDto(
challengeTitle: freezed == challengeTitle ? _self.challengeTitle : challengeTitle // ignore: cast_nullable_to_non_nullable
as String?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,dayKey: freezed == dayKey ? _self.dayKey : dayKey // ignore: cast_nullable_to_non_nullable
as String?,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as String?,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,hasTask: freezed == hasTask ? _self.hasTask : hasTask // ignore: cast_nullable_to_non_nullable
as bool?,badgeName: freezed == badgeName ? _self.badgeName : badgeName // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of NotificationParamsDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res>? get badgeName {
    if (_self.badgeName == null) {
    return null;
  }

  return $LocalizedTextDtoCopyWith<$Res>(_self.badgeName!, (value) {
    return _then(_self.copyWith(badgeName: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationParamsDto].
extension NotificationParamsDtoPatterns on NotificationParamsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationParamsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationParamsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationParamsDto value)  $default,){
final _that = this;
switch (_that) {
case _NotificationParamsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationParamsDto value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationParamsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? challengeTitle,  String? cancelReason,  int? count,  String? dayKey,  String? decision,  int? points,  bool? hasTask,  LocalizedTextDto? badgeName,  String? icon,  String? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationParamsDto() when $default != null:
return $default(_that.challengeTitle,_that.cancelReason,_that.count,_that.dayKey,_that.decision,_that.points,_that.hasTask,_that.badgeName,_that.icon,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? challengeTitle,  String? cancelReason,  int? count,  String? dayKey,  String? decision,  int? points,  bool? hasTask,  LocalizedTextDto? badgeName,  String? icon,  String? reason)  $default,) {final _that = this;
switch (_that) {
case _NotificationParamsDto():
return $default(_that.challengeTitle,_that.cancelReason,_that.count,_that.dayKey,_that.decision,_that.points,_that.hasTask,_that.badgeName,_that.icon,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? challengeTitle,  String? cancelReason,  int? count,  String? dayKey,  String? decision,  int? points,  bool? hasTask,  LocalizedTextDto? badgeName,  String? icon,  String? reason)?  $default,) {final _that = this;
switch (_that) {
case _NotificationParamsDto() when $default != null:
return $default(_that.challengeTitle,_that.cancelReason,_that.count,_that.dayKey,_that.decision,_that.points,_that.hasTask,_that.badgeName,_that.icon,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationParamsDto implements NotificationParamsDto {
  const _NotificationParamsDto({this.challengeTitle, this.cancelReason, this.count, this.dayKey, this.decision, this.points, this.hasTask, this.badgeName, this.icon, this.reason});
  factory _NotificationParamsDto.fromJson(Map<String, dynamic> json) => _$NotificationParamsDtoFromJson(json);

@override final  String? challengeTitle;
@override final  String? cancelReason;
@override final  int? count;
@override final  String? dayKey;
@override final  String? decision;
@override final  int? points;
@override final  bool? hasTask;
@override final  LocalizedTextDto? badgeName;
@override final  String? icon;
@override final  String? reason;

/// Create a copy of NotificationParamsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationParamsDtoCopyWith<_NotificationParamsDto> get copyWith => __$NotificationParamsDtoCopyWithImpl<_NotificationParamsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationParamsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationParamsDto&&(identical(other.challengeTitle, challengeTitle) || other.challengeTitle == challengeTitle)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.count, count) || other.count == count)&&(identical(other.dayKey, dayKey) || other.dayKey == dayKey)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.points, points) || other.points == points)&&(identical(other.hasTask, hasTask) || other.hasTask == hasTask)&&(identical(other.badgeName, badgeName) || other.badgeName == badgeName)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,challengeTitle,cancelReason,count,dayKey,decision,points,hasTask,badgeName,icon,reason);
}

@override
String toString() {
    return 'NotificationParamsDto(challengeTitle: $challengeTitle, cancelReason: $cancelReason, count: $count, dayKey: $dayKey, decision: $decision, points: $points, hasTask: $hasTask, badgeName: $badgeName, icon: $icon, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$NotificationParamsDtoCopyWith<$Res> implements $NotificationParamsDtoCopyWith<$Res> {
  factory _$NotificationParamsDtoCopyWith(_NotificationParamsDto value, $Res Function(_NotificationParamsDto) _then) = __$NotificationParamsDtoCopyWithImpl;
@override @useResult
$Res call({
 String? challengeTitle, String? cancelReason, int? count, String? dayKey, String? decision, int? points, bool? hasTask, LocalizedTextDto? badgeName, String? icon, String? reason
});


@override $LocalizedTextDtoCopyWith<$Res>? get badgeName;

}
/// @nodoc
class __$NotificationParamsDtoCopyWithImpl<$Res>
    implements _$NotificationParamsDtoCopyWith<$Res> {
  __$NotificationParamsDtoCopyWithImpl(this._self, this._then);

  final _NotificationParamsDto _self;
  final $Res Function(_NotificationParamsDto) _then;

/// Create a copy of NotificationParamsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? challengeTitle = freezed,Object? cancelReason = freezed,Object? count = freezed,Object? dayKey = freezed,Object? decision = freezed,Object? points = freezed,Object? hasTask = freezed,Object? badgeName = freezed,Object? icon = freezed,Object? reason = freezed,}) {
  return _then(_NotificationParamsDto(
challengeTitle: freezed == challengeTitle ? _self.challengeTitle : challengeTitle // ignore: cast_nullable_to_non_nullable
as String?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,dayKey: freezed == dayKey ? _self.dayKey : dayKey // ignore: cast_nullable_to_non_nullable
as String?,decision: freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as String?,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,hasTask: freezed == hasTask ? _self.hasTask : hasTask // ignore: cast_nullable_to_non_nullable
as bool?,badgeName: freezed == badgeName ? _self.badgeName : badgeName // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of NotificationParamsDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res>? get badgeName {
    if (_self.badgeName == null) {
    return null;
  }

  return $LocalizedTextDtoCopyWith<$Res>(_self.badgeName!, (value) {
    return _then(_self.copyWith(badgeName: value));
  });
}
}

// dart format on
