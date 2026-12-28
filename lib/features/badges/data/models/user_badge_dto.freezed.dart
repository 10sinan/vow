// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_badge_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserBadgeDto {

 String get badgeId; String? get challengeId;@TimestampConverter() DateTime? get awardedAt; BadgeSnapshotDto get badgeSnapshot;
/// Create a copy of UserBadgeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserBadgeDtoCopyWith<UserBadgeDto> get copyWith => _$UserBadgeDtoCopyWithImpl<UserBadgeDto>(this as UserBadgeDto, _$identity);

  /// Serializes this UserBadgeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserBadgeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserBadgeDto&&(identical(other.badgeId, _this.badgeId) || other.badgeId == _this.badgeId)&&(identical(other.challengeId, _this.challengeId) || other.challengeId == _this.challengeId)&&(identical(other.awardedAt, _this.awardedAt) || other.awardedAt == _this.awardedAt)&&(identical(other.badgeSnapshot, _this.badgeSnapshot) || other.badgeSnapshot == _this.badgeSnapshot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserBadgeDto;
  return Object.hash(runtimeType,_this.badgeId,_this.challengeId,_this.awardedAt,_this.badgeSnapshot);
}

@override
String toString() {
  final _this = this as UserBadgeDto;
  return 'UserBadgeDto(badgeId: ${_this.badgeId}, challengeId: ${_this.challengeId}, awardedAt: ${_this.awardedAt}, badgeSnapshot: ${_this.badgeSnapshot})';
}


}

/// @nodoc
abstract mixin class $UserBadgeDtoCopyWith<$Res>  {
  factory $UserBadgeDtoCopyWith(UserBadgeDto value, $Res Function(UserBadgeDto) _then) = _$UserBadgeDtoCopyWithImpl;
@useResult
$Res call({
 String badgeId, String? challengeId,@TimestampConverter() DateTime? awardedAt, BadgeSnapshotDto badgeSnapshot
});


$BadgeSnapshotDtoCopyWith<$Res> get badgeSnapshot;

}
/// @nodoc
class _$UserBadgeDtoCopyWithImpl<$Res>
    implements $UserBadgeDtoCopyWith<$Res> {
  _$UserBadgeDtoCopyWithImpl(this._self, this._then);

  final UserBadgeDto _self;
  final $Res Function(UserBadgeDto) _then;

/// Create a copy of UserBadgeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? badgeId = null,Object? challengeId = freezed,Object? awardedAt = freezed,Object? badgeSnapshot = null,}) {
  return _then(UserBadgeDto(
badgeId: null == badgeId ? _self.badgeId : badgeId // ignore: cast_nullable_to_non_nullable
as String,challengeId: freezed == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String?,awardedAt: freezed == awardedAt ? _self.awardedAt : awardedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,badgeSnapshot: null == badgeSnapshot ? _self.badgeSnapshot : badgeSnapshot // ignore: cast_nullable_to_non_nullable
as BadgeSnapshotDto,
  ));
}
/// Create a copy of UserBadgeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BadgeSnapshotDtoCopyWith<$Res> get badgeSnapshot {
  
  return $BadgeSnapshotDtoCopyWith<$Res>(_self.badgeSnapshot, (value) {
    return _then(_self.copyWith(badgeSnapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [UserBadgeDto].
extension UserBadgeDtoPatterns on UserBadgeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserBadgeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserBadgeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserBadgeDto value)  $default,){
final _that = this;
switch (_that) {
case _UserBadgeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserBadgeDto value)?  $default,){
final _that = this;
switch (_that) {
case _UserBadgeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String badgeId,  String? challengeId, @TimestampConverter()  DateTime? awardedAt,  BadgeSnapshotDto badgeSnapshot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserBadgeDto() when $default != null:
return $default(_that.badgeId,_that.challengeId,_that.awardedAt,_that.badgeSnapshot);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String badgeId,  String? challengeId, @TimestampConverter()  DateTime? awardedAt,  BadgeSnapshotDto badgeSnapshot)  $default,) {final _that = this;
switch (_that) {
case _UserBadgeDto():
return $default(_that.badgeId,_that.challengeId,_that.awardedAt,_that.badgeSnapshot);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String badgeId,  String? challengeId, @TimestampConverter()  DateTime? awardedAt,  BadgeSnapshotDto badgeSnapshot)?  $default,) {final _that = this;
switch (_that) {
case _UserBadgeDto() when $default != null:
return $default(_that.badgeId,_that.challengeId,_that.awardedAt,_that.badgeSnapshot);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserBadgeDto extends UserBadgeDto {
  const _UserBadgeDto({required this.badgeId, this.challengeId, @TimestampConverter() this.awardedAt, this.badgeSnapshot = const BadgeSnapshotDto()}): super._();
  factory _UserBadgeDto.fromJson(Map<String, dynamic> json) => _$UserBadgeDtoFromJson(json);

@override final  String badgeId;
@override final  String? challengeId;
@override@TimestampConverter() final  DateTime? awardedAt;
@override@JsonKey() final  BadgeSnapshotDto badgeSnapshot;

/// Create a copy of UserBadgeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserBadgeDtoCopyWith<_UserBadgeDto> get copyWith => __$UserBadgeDtoCopyWithImpl<_UserBadgeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserBadgeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserBadgeDto&&(identical(other.badgeId, badgeId) || other.badgeId == badgeId)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.awardedAt, awardedAt) || other.awardedAt == awardedAt)&&(identical(other.badgeSnapshot, badgeSnapshot) || other.badgeSnapshot == badgeSnapshot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,badgeId,challengeId,awardedAt,badgeSnapshot);
}

@override
String toString() {
    return 'UserBadgeDto(badgeId: $badgeId, challengeId: $challengeId, awardedAt: $awardedAt, badgeSnapshot: $badgeSnapshot)';
}


}

/// @nodoc
abstract mixin class _$UserBadgeDtoCopyWith<$Res> implements $UserBadgeDtoCopyWith<$Res> {
  factory _$UserBadgeDtoCopyWith(_UserBadgeDto value, $Res Function(_UserBadgeDto) _then) = __$UserBadgeDtoCopyWithImpl;
@override @useResult
$Res call({
 String badgeId, String? challengeId,@TimestampConverter() DateTime? awardedAt, BadgeSnapshotDto badgeSnapshot
});


@override $BadgeSnapshotDtoCopyWith<$Res> get badgeSnapshot;

}
/// @nodoc
class __$UserBadgeDtoCopyWithImpl<$Res>
    implements _$UserBadgeDtoCopyWith<$Res> {
  __$UserBadgeDtoCopyWithImpl(this._self, this._then);

  final _UserBadgeDto _self;
  final $Res Function(_UserBadgeDto) _then;

/// Create a copy of UserBadgeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? badgeId = null,Object? challengeId = freezed,Object? awardedAt = freezed,Object? badgeSnapshot = null,}) {
  return _then(_UserBadgeDto(
badgeId: null == badgeId ? _self.badgeId : badgeId // ignore: cast_nullable_to_non_nullable
as String,challengeId: freezed == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String?,awardedAt: freezed == awardedAt ? _self.awardedAt : awardedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,badgeSnapshot: null == badgeSnapshot ? _self.badgeSnapshot : badgeSnapshot // ignore: cast_nullable_to_non_nullable
as BadgeSnapshotDto,
  ));
}

/// Create a copy of UserBadgeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BadgeSnapshotDtoCopyWith<$Res> get badgeSnapshot {
  
  return $BadgeSnapshotDtoCopyWith<$Res>(_self.badgeSnapshot, (value) {
    return _then(_self.copyWith(badgeSnapshot: value));
  });
}
}


/// @nodoc
mixin _$BadgeSnapshotDto {

 LocalizedTextDto get name; String get icon; String? get tier;
/// Create a copy of BadgeSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BadgeSnapshotDtoCopyWith<BadgeSnapshotDto> get copyWith => _$BadgeSnapshotDtoCopyWithImpl<BadgeSnapshotDto>(this as BadgeSnapshotDto, _$identity);

  /// Serializes this BadgeSnapshotDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BadgeSnapshotDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BadgeSnapshotDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.tier, _this.tier) || other.tier == _this.tier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BadgeSnapshotDto;
  return Object.hash(runtimeType,_this.name,_this.icon,_this.tier);
}

@override
String toString() {
  final _this = this as BadgeSnapshotDto;
  return 'BadgeSnapshotDto(name: ${_this.name}, icon: ${_this.icon}, tier: ${_this.tier})';
}


}

/// @nodoc
abstract mixin class $BadgeSnapshotDtoCopyWith<$Res>  {
  factory $BadgeSnapshotDtoCopyWith(BadgeSnapshotDto value, $Res Function(BadgeSnapshotDto) _then) = _$BadgeSnapshotDtoCopyWithImpl;
@useResult
$Res call({
 LocalizedTextDto name, String icon, String? tier
});


$LocalizedTextDtoCopyWith<$Res> get name;

}
/// @nodoc
class _$BadgeSnapshotDtoCopyWithImpl<$Res>
    implements $BadgeSnapshotDtoCopyWith<$Res> {
  _$BadgeSnapshotDtoCopyWithImpl(this._self, this._then);

  final BadgeSnapshotDto _self;
  final $Res Function(BadgeSnapshotDto) _then;

/// Create a copy of BadgeSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? icon = null,Object? tier = freezed,}) {
  return _then(BadgeSnapshotDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of BadgeSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get name {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}


/// Adds pattern-matching-related methods to [BadgeSnapshotDto].
extension BadgeSnapshotDtoPatterns on BadgeSnapshotDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BadgeSnapshotDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BadgeSnapshotDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BadgeSnapshotDto value)  $default,){
final _that = this;
switch (_that) {
case _BadgeSnapshotDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BadgeSnapshotDto value)?  $default,){
final _that = this;
switch (_that) {
case _BadgeSnapshotDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LocalizedTextDto name,  String icon,  String? tier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BadgeSnapshotDto() when $default != null:
return $default(_that.name,_that.icon,_that.tier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LocalizedTextDto name,  String icon,  String? tier)  $default,) {final _that = this;
switch (_that) {
case _BadgeSnapshotDto():
return $default(_that.name,_that.icon,_that.tier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LocalizedTextDto name,  String icon,  String? tier)?  $default,) {final _that = this;
switch (_that) {
case _BadgeSnapshotDto() when $default != null:
return $default(_that.name,_that.icon,_that.tier);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BadgeSnapshotDto implements BadgeSnapshotDto {
  const _BadgeSnapshotDto({this.name = const LocalizedTextDto(), this.icon = '', this.tier});
  factory _BadgeSnapshotDto.fromJson(Map<String, dynamic> json) => _$BadgeSnapshotDtoFromJson(json);

@override@JsonKey() final  LocalizedTextDto name;
@override@JsonKey() final  String icon;
@override final  String? tier;

/// Create a copy of BadgeSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BadgeSnapshotDtoCopyWith<_BadgeSnapshotDto> get copyWith => __$BadgeSnapshotDtoCopyWithImpl<_BadgeSnapshotDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BadgeSnapshotDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BadgeSnapshotDto&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.tier, tier) || other.tier == tier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,icon,tier);
}

@override
String toString() {
    return 'BadgeSnapshotDto(name: $name, icon: $icon, tier: $tier)';
}


}

/// @nodoc
abstract mixin class _$BadgeSnapshotDtoCopyWith<$Res> implements $BadgeSnapshotDtoCopyWith<$Res> {
  factory _$BadgeSnapshotDtoCopyWith(_BadgeSnapshotDto value, $Res Function(_BadgeSnapshotDto) _then) = __$BadgeSnapshotDtoCopyWithImpl;
@override @useResult
$Res call({
 LocalizedTextDto name, String icon, String? tier
});


@override $LocalizedTextDtoCopyWith<$Res> get name;

}
/// @nodoc
class __$BadgeSnapshotDtoCopyWithImpl<$Res>
    implements _$BadgeSnapshotDtoCopyWith<$Res> {
  __$BadgeSnapshotDtoCopyWithImpl(this._self, this._then);

  final _BadgeSnapshotDto _self;
  final $Res Function(_BadgeSnapshotDto) _then;

/// Create a copy of BadgeSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? icon = null,Object? tier = freezed,}) {
  return _then(_BadgeSnapshotDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of BadgeSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get name {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}

// dart format on
