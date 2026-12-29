// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppUser {

 String get uid; String? get username; String get displayName; UserStatus get status; GlobalRole get globalRole; String get timezone; String get locale; String? get photoUrl; String? get bio; NotificationPrefs get notificationPrefs; UserStats get stats;/// When a suspension ends; it may take some minutes longer (modules/admin
/// BR-17). `null` unless suspended.
 DateTime? get suspendedUntil;
/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUserCopyWith<AppUser> get copyWith => _$AppUserCopyWithImpl<AppUser>(this as AppUser, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUser&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.globalRole, _this.globalRole) || other.globalRole == _this.globalRole)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.notificationPrefs, _this.notificationPrefs) || other.notificationPrefs == _this.notificationPrefs)&&(identical(other.stats, _this.stats) || other.stats == _this.stats)&&(identical(other.suspendedUntil, _this.suspendedUntil) || other.suspendedUntil == _this.suspendedUntil));
}


@override
int get hashCode {
  final _this = this as AppUser;
  return Object.hash(runtimeType,_this.uid,_this.username,_this.displayName,_this.status,_this.globalRole,_this.timezone,_this.locale,_this.photoUrl,_this.bio,_this.notificationPrefs,_this.stats,_this.suspendedUntil);
}

@override
String toString() {
  final _this = this as AppUser;
  return 'AppUser(uid: ${_this.uid}, username: ${_this.username}, displayName: ${_this.displayName}, status: ${_this.status}, globalRole: ${_this.globalRole}, timezone: ${_this.timezone}, locale: ${_this.locale}, photoUrl: ${_this.photoUrl}, bio: ${_this.bio}, notificationPrefs: ${_this.notificationPrefs}, stats: ${_this.stats}, suspendedUntil: ${_this.suspendedUntil})';
}


}

/// @nodoc
abstract mixin class $AppUserCopyWith<$Res>  {
  factory $AppUserCopyWith(AppUser value, $Res Function(AppUser) _then) = _$AppUserCopyWithImpl;
@useResult
$Res call({
 String uid, String? username, String displayName, UserStatus status, GlobalRole globalRole, String timezone, String locale, String? photoUrl, String? bio, NotificationPrefs notificationPrefs, UserStats stats, DateTime? suspendedUntil
});


$NotificationPrefsCopyWith<$Res> get notificationPrefs;$UserStatsCopyWith<$Res> get stats;

}
/// @nodoc
class _$AppUserCopyWithImpl<$Res>
    implements $AppUserCopyWith<$Res> {
  _$AppUserCopyWithImpl(this._self, this._then);

  final AppUser _self;
  final $Res Function(AppUser) _then;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? username = freezed,Object? displayName = null,Object? status = null,Object? globalRole = null,Object? timezone = null,Object? locale = null,Object? photoUrl = freezed,Object? bio = freezed,Object? notificationPrefs = null,Object? stats = null,Object? suspendedUntil = freezed,}) {
  return _then(AppUser(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserStatus,globalRole: null == globalRole ? _self.globalRole : globalRole // ignore: cast_nullable_to_non_nullable
as GlobalRole,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,notificationPrefs: null == notificationPrefs ? _self.notificationPrefs : notificationPrefs // ignore: cast_nullable_to_non_nullable
as NotificationPrefs,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as UserStats,suspendedUntil: freezed == suspendedUntil ? _self.suspendedUntil : suspendedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationPrefsCopyWith<$Res> get notificationPrefs {
  
  return $NotificationPrefsCopyWith<$Res>(_self.notificationPrefs, (value) {
    return _then(_self.copyWith(notificationPrefs: value));
  });
}/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserStatsCopyWith<$Res> get stats {
  
  return $UserStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppUser].
extension AppUserPatterns on AppUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppUser value)  $default,){
final _that = this;
switch (_that) {
case _AppUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppUser value)?  $default,){
final _that = this;
switch (_that) {
case _AppUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String? username,  String displayName,  UserStatus status,  GlobalRole globalRole,  String timezone,  String locale,  String? photoUrl,  String? bio,  NotificationPrefs notificationPrefs,  UserStats stats,  DateTime? suspendedUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppUser() when $default != null:
return $default(_that.uid,_that.username,_that.displayName,_that.status,_that.globalRole,_that.timezone,_that.locale,_that.photoUrl,_that.bio,_that.notificationPrefs,_that.stats,_that.suspendedUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String? username,  String displayName,  UserStatus status,  GlobalRole globalRole,  String timezone,  String locale,  String? photoUrl,  String? bio,  NotificationPrefs notificationPrefs,  UserStats stats,  DateTime? suspendedUntil)  $default,) {final _that = this;
switch (_that) {
case _AppUser():
return $default(_that.uid,_that.username,_that.displayName,_that.status,_that.globalRole,_that.timezone,_that.locale,_that.photoUrl,_that.bio,_that.notificationPrefs,_that.stats,_that.suspendedUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String? username,  String displayName,  UserStatus status,  GlobalRole globalRole,  String timezone,  String locale,  String? photoUrl,  String? bio,  NotificationPrefs notificationPrefs,  UserStats stats,  DateTime? suspendedUntil)?  $default,) {final _that = this;
switch (_that) {
case _AppUser() when $default != null:
return $default(_that.uid,_that.username,_that.displayName,_that.status,_that.globalRole,_that.timezone,_that.locale,_that.photoUrl,_that.bio,_that.notificationPrefs,_that.stats,_that.suspendedUntil);case _:
  return null;

}
}

}

/// @nodoc


class _AppUser extends AppUser {
  const _AppUser({required this.uid, required this.username, required this.displayName, required this.status, required this.globalRole, required this.timezone, required this.locale, this.photoUrl, this.bio, this.notificationPrefs = const NotificationPrefs(), this.stats = const UserStats(), this.suspendedUntil}): super._();
  

@override final  String uid;
@override final  String? username;
@override final  String displayName;
@override final  UserStatus status;
@override final  GlobalRole globalRole;
@override final  String timezone;
@override final  String locale;
@override final  String? photoUrl;
@override final  String? bio;
@override@JsonKey() final  NotificationPrefs notificationPrefs;
@override@JsonKey() final  UserStats stats;
/// When a suspension ends; it may take some minutes longer (modules/admin
/// BR-17). `null` unless suspended.
@override final  DateTime? suspendedUntil;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUserCopyWith<_AppUser> get copyWith => __$AppUserCopyWithImpl<_AppUser>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUser&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.status, status) || other.status == status)&&(identical(other.globalRole, globalRole) || other.globalRole == globalRole)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.notificationPrefs, notificationPrefs) || other.notificationPrefs == notificationPrefs)&&(identical(other.stats, stats) || other.stats == stats)&&(identical(other.suspendedUntil, suspendedUntil) || other.suspendedUntil == suspendedUntil));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uid,username,displayName,status,globalRole,timezone,locale,photoUrl,bio,notificationPrefs,stats,suspendedUntil);
}

@override
String toString() {
    return 'AppUser(uid: $uid, username: $username, displayName: $displayName, status: $status, globalRole: $globalRole, timezone: $timezone, locale: $locale, photoUrl: $photoUrl, bio: $bio, notificationPrefs: $notificationPrefs, stats: $stats, suspendedUntil: $suspendedUntil)';
}


}

/// @nodoc
abstract mixin class _$AppUserCopyWith<$Res> implements $AppUserCopyWith<$Res> {
  factory _$AppUserCopyWith(_AppUser value, $Res Function(_AppUser) _then) = __$AppUserCopyWithImpl;
@override @useResult
$Res call({
 String uid, String? username, String displayName, UserStatus status, GlobalRole globalRole, String timezone, String locale, String? photoUrl, String? bio, NotificationPrefs notificationPrefs, UserStats stats, DateTime? suspendedUntil
});


@override $NotificationPrefsCopyWith<$Res> get notificationPrefs;@override $UserStatsCopyWith<$Res> get stats;

}
/// @nodoc
class __$AppUserCopyWithImpl<$Res>
    implements _$AppUserCopyWith<$Res> {
  __$AppUserCopyWithImpl(this._self, this._then);

  final _AppUser _self;
  final $Res Function(_AppUser) _then;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? username = freezed,Object? displayName = null,Object? status = null,Object? globalRole = null,Object? timezone = null,Object? locale = null,Object? photoUrl = freezed,Object? bio = freezed,Object? notificationPrefs = null,Object? stats = null,Object? suspendedUntil = freezed,}) {
  return _then(_AppUser(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserStatus,globalRole: null == globalRole ? _self.globalRole : globalRole // ignore: cast_nullable_to_non_nullable
as GlobalRole,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,notificationPrefs: null == notificationPrefs ? _self.notificationPrefs : notificationPrefs // ignore: cast_nullable_to_non_nullable
as NotificationPrefs,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as UserStats,suspendedUntil: freezed == suspendedUntil ? _self.suspendedUntil : suspendedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationPrefsCopyWith<$Res> get notificationPrefs {
  
  return $NotificationPrefsCopyWith<$Res>(_self.notificationPrefs, (value) {
    return _then(_self.copyWith(notificationPrefs: value));
  });
}/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserStatsCopyWith<$Res> get stats {
  
  return $UserStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}

// dart format on
