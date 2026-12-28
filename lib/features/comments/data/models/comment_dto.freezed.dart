// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'comment_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CommentDto {

 String get id; String get authorId; String get text; CommentAuthorDto get authorSnapshot;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of CommentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommentDtoCopyWith<CommentDto> get copyWith => _$CommentDtoCopyWithImpl<CommentDto>(this as CommentDto, _$identity);

  /// Serializes this CommentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommentDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.authorSnapshot, _this.authorSnapshot) || other.authorSnapshot == _this.authorSnapshot)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommentDto;
  return Object.hash(runtimeType,_this.id,_this.authorId,_this.text,_this.authorSnapshot,_this.createdAt);
}

@override
String toString() {
  final _this = this as CommentDto;
  return 'CommentDto(id: ${_this.id}, authorId: ${_this.authorId}, text: ${_this.text}, authorSnapshot: ${_this.authorSnapshot}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CommentDtoCopyWith<$Res>  {
  factory $CommentDtoCopyWith(CommentDto value, $Res Function(CommentDto) _then) = _$CommentDtoCopyWithImpl;
@useResult
$Res call({
 String id, String authorId, String text, CommentAuthorDto authorSnapshot,@TimestampConverter() DateTime? createdAt
});


$CommentAuthorDtoCopyWith<$Res> get authorSnapshot;

}
/// @nodoc
class _$CommentDtoCopyWithImpl<$Res>
    implements $CommentDtoCopyWith<$Res> {
  _$CommentDtoCopyWithImpl(this._self, this._then);

  final CommentDto _self;
  final $Res Function(CommentDto) _then;

/// Create a copy of CommentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorId = null,Object? text = null,Object? authorSnapshot = null,Object? createdAt = freezed,}) {
  return _then(CommentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,authorSnapshot: null == authorSnapshot ? _self.authorSnapshot : authorSnapshot // ignore: cast_nullable_to_non_nullable
as CommentAuthorDto,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of CommentDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommentAuthorDtoCopyWith<$Res> get authorSnapshot {
  
  return $CommentAuthorDtoCopyWith<$Res>(_self.authorSnapshot, (value) {
    return _then(_self.copyWith(authorSnapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [CommentDto].
extension CommentDtoPatterns on CommentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommentDto value)  $default,){
final _that = this;
switch (_that) {
case _CommentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommentDto value)?  $default,){
final _that = this;
switch (_that) {
case _CommentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorId,  String text,  CommentAuthorDto authorSnapshot, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommentDto() when $default != null:
return $default(_that.id,_that.authorId,_that.text,_that.authorSnapshot,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorId,  String text,  CommentAuthorDto authorSnapshot, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _CommentDto():
return $default(_that.id,_that.authorId,_that.text,_that.authorSnapshot,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorId,  String text,  CommentAuthorDto authorSnapshot, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CommentDto() when $default != null:
return $default(_that.id,_that.authorId,_that.text,_that.authorSnapshot,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommentDto extends CommentDto {
  const _CommentDto({required this.id, required this.authorId, required this.text, this.authorSnapshot = const CommentAuthorDto(), @TimestampConverter() this.createdAt}): super._();
  factory _CommentDto.fromJson(Map<String, dynamic> json) => _$CommentDtoFromJson(json);

@override final  String id;
@override final  String authorId;
@override final  String text;
@override@JsonKey() final  CommentAuthorDto authorSnapshot;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of CommentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommentDtoCopyWith<_CommentDto> get copyWith => __$CommentDtoCopyWithImpl<_CommentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.text, text) || other.text == text)&&(identical(other.authorSnapshot, authorSnapshot) || other.authorSnapshot == authorSnapshot)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,authorId,text,authorSnapshot,createdAt);
}

@override
String toString() {
    return 'CommentDto(id: $id, authorId: $authorId, text: $text, authorSnapshot: $authorSnapshot, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CommentDtoCopyWith<$Res> implements $CommentDtoCopyWith<$Res> {
  factory _$CommentDtoCopyWith(_CommentDto value, $Res Function(_CommentDto) _then) = __$CommentDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorId, String text, CommentAuthorDto authorSnapshot,@TimestampConverter() DateTime? createdAt
});


@override $CommentAuthorDtoCopyWith<$Res> get authorSnapshot;

}
/// @nodoc
class __$CommentDtoCopyWithImpl<$Res>
    implements _$CommentDtoCopyWith<$Res> {
  __$CommentDtoCopyWithImpl(this._self, this._then);

  final _CommentDto _self;
  final $Res Function(_CommentDto) _then;

/// Create a copy of CommentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorId = null,Object? text = null,Object? authorSnapshot = null,Object? createdAt = freezed,}) {
  return _then(_CommentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,authorSnapshot: null == authorSnapshot ? _self.authorSnapshot : authorSnapshot // ignore: cast_nullable_to_non_nullable
as CommentAuthorDto,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of CommentDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommentAuthorDtoCopyWith<$Res> get authorSnapshot {
  
  return $CommentAuthorDtoCopyWith<$Res>(_self.authorSnapshot, (value) {
    return _then(_self.copyWith(authorSnapshot: value));
  });
}
}


/// @nodoc
mixin _$CommentAuthorDto {

 String? get username; String get displayName; String? get photoUrl;
/// Create a copy of CommentAuthorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommentAuthorDtoCopyWith<CommentAuthorDto> get copyWith => _$CommentAuthorDtoCopyWithImpl<CommentAuthorDto>(this as CommentAuthorDto, _$identity);

  /// Serializes this CommentAuthorDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommentAuthorDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommentAuthorDto&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommentAuthorDto;
  return Object.hash(runtimeType,_this.username,_this.displayName,_this.photoUrl);
}

@override
String toString() {
  final _this = this as CommentAuthorDto;
  return 'CommentAuthorDto(username: ${_this.username}, displayName: ${_this.displayName}, photoUrl: ${_this.photoUrl})';
}


}

/// @nodoc
abstract mixin class $CommentAuthorDtoCopyWith<$Res>  {
  factory $CommentAuthorDtoCopyWith(CommentAuthorDto value, $Res Function(CommentAuthorDto) _then) = _$CommentAuthorDtoCopyWithImpl;
@useResult
$Res call({
 String? username, String displayName, String? photoUrl
});




}
/// @nodoc
class _$CommentAuthorDtoCopyWithImpl<$Res>
    implements $CommentAuthorDtoCopyWith<$Res> {
  _$CommentAuthorDtoCopyWithImpl(this._self, this._then);

  final CommentAuthorDto _self;
  final $Res Function(CommentAuthorDto) _then;

/// Create a copy of CommentAuthorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? username = freezed,Object? displayName = null,Object? photoUrl = freezed,}) {
  return _then(CommentAuthorDto(
username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CommentAuthorDto].
extension CommentAuthorDtoPatterns on CommentAuthorDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommentAuthorDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommentAuthorDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommentAuthorDto value)  $default,){
final _that = this;
switch (_that) {
case _CommentAuthorDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommentAuthorDto value)?  $default,){
final _that = this;
switch (_that) {
case _CommentAuthorDto() when $default != null:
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
case _CommentAuthorDto() when $default != null:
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
case _CommentAuthorDto():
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
case _CommentAuthorDto() when $default != null:
return $default(_that.username,_that.displayName,_that.photoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommentAuthorDto implements CommentAuthorDto {
  const _CommentAuthorDto({this.username, this.displayName = '', this.photoUrl});
  factory _CommentAuthorDto.fromJson(Map<String, dynamic> json) => _$CommentAuthorDtoFromJson(json);

@override final  String? username;
@override@JsonKey() final  String displayName;
@override final  String? photoUrl;

/// Create a copy of CommentAuthorDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommentAuthorDtoCopyWith<_CommentAuthorDto> get copyWith => __$CommentAuthorDtoCopyWithImpl<_CommentAuthorDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommentAuthorDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommentAuthorDto&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,username,displayName,photoUrl);
}

@override
String toString() {
    return 'CommentAuthorDto(username: $username, displayName: $displayName, photoUrl: $photoUrl)';
}


}

/// @nodoc
abstract mixin class _$CommentAuthorDtoCopyWith<$Res> implements $CommentAuthorDtoCopyWith<$Res> {
  factory _$CommentAuthorDtoCopyWith(_CommentAuthorDto value, $Res Function(_CommentAuthorDto) _then) = __$CommentAuthorDtoCopyWithImpl;
@override @useResult
$Res call({
 String? username, String displayName, String? photoUrl
});




}
/// @nodoc
class __$CommentAuthorDtoCopyWithImpl<$Res>
    implements _$CommentAuthorDtoCopyWith<$Res> {
  __$CommentAuthorDtoCopyWithImpl(this._self, this._then);

  final _CommentAuthorDto _self;
  final $Res Function(_CommentAuthorDto) _then;

/// Create a copy of CommentAuthorDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? username = freezed,Object? displayName = null,Object? photoUrl = freezed,}) {
  return _then(_CommentAuthorDto(
username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
