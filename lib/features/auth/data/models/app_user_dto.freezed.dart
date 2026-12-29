// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_user_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppUserDto {

 String get uid; String? get username; String get displayName; String get status; String get globalRole; String get timezone; String get locale; String? get photoUrl; String? get bio; Map<String, dynamic> get notificationPrefs; Map<String, dynamic> get stats;@TimestampConverter() DateTime? get createdAt;@TimestampConverter() DateTime? get suspendedUntil;
/// Create a copy of AppUserDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUserDtoCopyWith<AppUserDto> get copyWith => _$AppUserDtoCopyWithImpl<AppUserDto>(this as AppUserDto, _$identity);

  /// Serializes this AppUserDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppUserDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUserDto&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.globalRole, _this.globalRole) || other.globalRole == _this.globalRole)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&const DeepCollectionEquality().equals(other.notificationPrefs, _this.notificationPrefs)&&const DeepCollectionEquality().equals(other.stats, _this.stats)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.suspendedUntil, _this.suspendedUntil) || other.suspendedUntil == _this.suspendedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppUserDto;
  return Object.hash(runtimeType,_this.uid,_this.username,_this.displayName,_this.status,_this.globalRole,_this.timezone,_this.locale,_this.photoUrl,_this.bio,const DeepCollectionEquality().hash(_this.notificationPrefs),const DeepCollectionEquality().hash(_this.stats),_this.createdAt,_this.suspendedUntil);
}

@override
String toString() {
  final _this = this as AppUserDto;
  return 'AppUserDto(uid: ${_this.uid}, username: ${_this.username}, displayName: ${_this.displayName}, status: ${_this.status}, globalRole: ${_this.globalRole}, timezone: ${_this.timezone}, locale: ${_this.locale}, photoUrl: ${_this.photoUrl}, bio: ${_this.bio}, notificationPrefs: ${_this.notificationPrefs}, stats: ${_this.stats}, createdAt: ${_this.createdAt}, suspendedUntil: ${_this.suspendedUntil})';
}


}

/// @nodoc
abstract mixin class $AppUserDtoCopyWith<$Res>  {
  factory $AppUserDtoCopyWith(AppUserDto value, $Res Function(AppUserDto) _then) = _$AppUserDtoCopyWithImpl;
@useResult
$Res call({
 String uid, String? username, String displayName, String status, String globalRole, String timezone, String locale, String? photoUrl, String? bio, Map<String, dynamic> notificationPrefs, Map<String, dynamic> stats,@TimestampConverter() DateTime? createdAt,@TimestampConverter() DateTime? suspendedUntil
});




}
/// @nodoc
class _$AppUserDtoCopyWithImpl<$Res>
    implements $AppUserDtoCopyWith<$Res> {
  _$AppUserDtoCopyWithImpl(this._self, this._then);

  final AppUserDto _self;
  final $Res Function(AppUserDto) _then;

/// Create a copy of AppUserDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? username = freezed,Object? displayName = null,Object? status = null,Object? globalRole = null,Object? timezone = null,Object? locale = null,Object? photoUrl = freezed,Object? bio = freezed,Object? notificationPrefs = null,Object? stats = null,Object? createdAt = freezed,Object? suspendedUntil = freezed,}) {
  return _then(AppUserDto(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,globalRole: null == globalRole ? _self.globalRole : globalRole // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,notificationPrefs: null == notificationPrefs ? _self.notificationPrefs : notificationPrefs // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,suspendedUntil: freezed == suspendedUntil ? _self.suspendedUntil : suspendedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppUserDto].
extension AppUserDtoPatterns on AppUserDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppUserDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppUserDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppUserDto value)  $default,){
final _that = this;
switch (_that) {
case _AppUserDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppUserDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppUserDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String? username,  String displayName,  String status,  String globalRole,  String timezone,  String locale,  String? photoUrl,  String? bio,  Map<String, dynamic> notificationPrefs,  Map<String, dynamic> stats, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? suspendedUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppUserDto() when $default != null:
return $default(_that.uid,_that.username,_that.displayName,_that.status,_that.globalRole,_that.timezone,_that.locale,_that.photoUrl,_that.bio,_that.notificationPrefs,_that.stats,_that.createdAt,_that.suspendedUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String? username,  String displayName,  String status,  String globalRole,  String timezone,  String locale,  String? photoUrl,  String? bio,  Map<String, dynamic> notificationPrefs,  Map<String, dynamic> stats, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? suspendedUntil)  $default,) {final _that = this;
switch (_that) {
case _AppUserDto():
return $default(_that.uid,_that.username,_that.displayName,_that.status,_that.globalRole,_that.timezone,_that.locale,_that.photoUrl,_that.bio,_that.notificationPrefs,_that.stats,_that.createdAt,_that.suspendedUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String? username,  String displayName,  String status,  String globalRole,  String timezone,  String locale,  String? photoUrl,  String? bio,  Map<String, dynamic> notificationPrefs,  Map<String, dynamic> stats, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? suspendedUntil)?  $default,) {final _that = this;
switch (_that) {
case _AppUserDto() when $default != null:
return $default(_that.uid,_that.username,_that.displayName,_that.status,_that.globalRole,_that.timezone,_that.locale,_that.photoUrl,_that.bio,_that.notificationPrefs,_that.stats,_that.createdAt,_that.suspendedUntil);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppUserDto extends AppUserDto {
  const _AppUserDto({required this.uid, this.username, this.displayName = '', this.status = 'active', this.globalRole = 'user', this.timezone = 'Europe/Istanbul', this.locale = 'tr', this.photoUrl, this.bio,  Map<String, dynamic> notificationPrefs = const <String, dynamic>{},  Map<String, dynamic> stats = const <String, dynamic>{}, @TimestampConverter() this.createdAt, @TimestampConverter() this.suspendedUntil}): _notificationPrefs = notificationPrefs,_stats = stats,super._();
  factory _AppUserDto.fromJson(Map<String, dynamic> json) => _$AppUserDtoFromJson(json);

@override final  String uid;
@override final  String? username;
@override@JsonKey() final  String displayName;
@override@JsonKey() final  String status;
@override@JsonKey() final  String globalRole;
@override@JsonKey() final  String timezone;
@override@JsonKey() final  String locale;
@override final  String? photoUrl;
@override final  String? bio;
 final  Map<String, dynamic> _notificationPrefs;
@override@JsonKey() Map<String, dynamic> get notificationPrefs {
  if (_notificationPrefs is EqualUnmodifiableMapView) return _notificationPrefs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_notificationPrefs);
}

 final  Map<String, dynamic> _stats;
@override@JsonKey() Map<String, dynamic> get stats {
  if (_stats is EqualUnmodifiableMapView) return _stats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_stats);
}

@override@TimestampConverter() final  DateTime? createdAt;
@override@TimestampConverter() final  DateTime? suspendedUntil;

/// Create a copy of AppUserDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUserDtoCopyWith<_AppUserDto> get copyWith => __$AppUserDtoCopyWithImpl<_AppUserDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppUserDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUserDto&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.status, status) || other.status == status)&&(identical(other.globalRole, globalRole) || other.globalRole == globalRole)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.bio, bio) || other.bio == bio)&&const DeepCollectionEquality().equals(other.notificationPrefs, _notificationPrefs)&&const DeepCollectionEquality().equals(other.stats, _stats)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.suspendedUntil, suspendedUntil) || other.suspendedUntil == suspendedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,username,displayName,status,globalRole,timezone,locale,photoUrl,bio,const DeepCollectionEquality().hash(_notificationPrefs),const DeepCollectionEquality().hash(_stats),createdAt,suspendedUntil);
}

@override
String toString() {
    return 'AppUserDto(uid: $uid, username: $username, displayName: $displayName, status: $status, globalRole: $globalRole, timezone: $timezone, locale: $locale, photoUrl: $photoUrl, bio: $bio, notificationPrefs: $notificationPrefs, stats: $stats, createdAt: $createdAt, suspendedUntil: $suspendedUntil)';
}


}

/// @nodoc
abstract mixin class _$AppUserDtoCopyWith<$Res> implements $AppUserDtoCopyWith<$Res> {
  factory _$AppUserDtoCopyWith(_AppUserDto value, $Res Function(_AppUserDto) _then) = __$AppUserDtoCopyWithImpl;
@override @useResult
$Res call({
 String uid, String? username, String displayName, String status, String globalRole, String timezone, String locale, String? photoUrl, String? bio, Map<String, dynamic> notificationPrefs, Map<String, dynamic> stats,@TimestampConverter() DateTime? createdAt,@TimestampConverter() DateTime? suspendedUntil
});




}
/// @nodoc
class __$AppUserDtoCopyWithImpl<$Res>
    implements _$AppUserDtoCopyWith<$Res> {
  __$AppUserDtoCopyWithImpl(this._self, this._then);

  final _AppUserDto _self;
  final $Res Function(_AppUserDto) _then;

/// Create a copy of AppUserDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? username = freezed,Object? displayName = null,Object? status = null,Object? globalRole = null,Object? timezone = null,Object? locale = null,Object? photoUrl = freezed,Object? bio = freezed,Object? notificationPrefs = null,Object? stats = null,Object? createdAt = freezed,Object? suspendedUntil = freezed,}) {
  return _then(_AppUserDto(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,globalRole: null == globalRole ? _self.globalRole : globalRole // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,notificationPrefs: null == notificationPrefs ? _self._notificationPrefs : notificationPrefs // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,stats: null == stats ? _self._stats : stats // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,suspendedUntil: freezed == suspendedUntil ? _self.suspendedUntil : suspendedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
