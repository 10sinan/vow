// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportDto {

 String get id; String get targetType; String get targetId; String get reason; String get status;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of ReportDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportDtoCopyWith<ReportDto> get copyWith => _$ReportDtoCopyWithImpl<ReportDto>(this as ReportDto, _$identity);

  /// Serializes this ReportDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReportDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.targetType, _this.targetType) || other.targetType == _this.targetType)&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportDto;
  return Object.hash(runtimeType,_this.id,_this.targetType,_this.targetId,_this.reason,_this.status,_this.createdAt);
}

@override
String toString() {
  final _this = this as ReportDto;
  return 'ReportDto(id: ${_this.id}, targetType: ${_this.targetType}, targetId: ${_this.targetId}, reason: ${_this.reason}, status: ${_this.status}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ReportDtoCopyWith<$Res>  {
  factory $ReportDtoCopyWith(ReportDto value, $Res Function(ReportDto) _then) = _$ReportDtoCopyWithImpl;
@useResult
$Res call({
 String id, String targetType, String targetId, String reason, String status,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class _$ReportDtoCopyWithImpl<$Res>
    implements $ReportDtoCopyWith<$Res> {
  _$ReportDtoCopyWithImpl(this._self, this._then);

  final ReportDto _self;
  final $Res Function(ReportDto) _then;

/// Create a copy of ReportDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? reason = null,Object? status = null,Object? createdAt = freezed,}) {
  return _then(ReportDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportDto].
extension ReportDtoPatterns on ReportDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportDto value)  $default,){
final _that = this;
switch (_that) {
case _ReportDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReportDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String targetType,  String targetId,  String reason,  String status, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportDto() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String targetType,  String targetId,  String reason,  String status, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _ReportDto():
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String targetType,  String targetId,  String reason,  String status, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ReportDto() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.status,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReportDto extends ReportDto {
  const _ReportDto({required this.id, required this.targetType, required this.targetId, this.reason = '', this.status = '', @TimestampConverter() this.createdAt}): super._();
  factory _ReportDto.fromJson(Map<String, dynamic> json) => _$ReportDtoFromJson(json);

@override final  String id;
@override final  String targetType;
@override final  String targetId;
@override@JsonKey() final  String reason;
@override@JsonKey() final  String status;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of ReportDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportDtoCopyWith<_ReportDto> get copyWith => __$ReportDtoCopyWithImpl<_ReportDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportDto&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,targetType,targetId,reason,status,createdAt);
}

@override
String toString() {
    return 'ReportDto(id: $id, targetType: $targetType, targetId: $targetId, reason: $reason, status: $status, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ReportDtoCopyWith<$Res> implements $ReportDtoCopyWith<$Res> {
  factory _$ReportDtoCopyWith(_ReportDto value, $Res Function(_ReportDto) _then) = __$ReportDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String targetType, String targetId, String reason, String status,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class __$ReportDtoCopyWithImpl<$Res>
    implements _$ReportDtoCopyWith<$Res> {
  __$ReportDtoCopyWithImpl(this._self, this._then);

  final _ReportDto _self;
  final $Res Function(_ReportDto) _then;

/// Create a copy of ReportDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? reason = null,Object? status = null,Object? createdAt = freezed,}) {
  return _then(_ReportDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ModeratedCommentDto {

 String get id; String get authorId; String get checkInId; String get text; String? get status;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of ModeratedCommentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModeratedCommentDtoCopyWith<ModeratedCommentDto> get copyWith => _$ModeratedCommentDtoCopyWithImpl<ModeratedCommentDto>(this as ModeratedCommentDto, _$identity);

  /// Serializes this ModeratedCommentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModeratedCommentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModeratedCommentDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.checkInId, _this.checkInId) || other.checkInId == _this.checkInId)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModeratedCommentDto;
  return Object.hash(runtimeType,_this.id,_this.authorId,_this.checkInId,_this.text,_this.status,_this.createdAt);
}

@override
String toString() {
  final _this = this as ModeratedCommentDto;
  return 'ModeratedCommentDto(id: ${_this.id}, authorId: ${_this.authorId}, checkInId: ${_this.checkInId}, text: ${_this.text}, status: ${_this.status}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ModeratedCommentDtoCopyWith<$Res>  {
  factory $ModeratedCommentDtoCopyWith(ModeratedCommentDto value, $Res Function(ModeratedCommentDto) _then) = _$ModeratedCommentDtoCopyWithImpl;
@useResult
$Res call({
 String id, String authorId, String checkInId, String text, String? status,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class _$ModeratedCommentDtoCopyWithImpl<$Res>
    implements $ModeratedCommentDtoCopyWith<$Res> {
  _$ModeratedCommentDtoCopyWithImpl(this._self, this._then);

  final ModeratedCommentDto _self;
  final $Res Function(ModeratedCommentDto) _then;

/// Create a copy of ModeratedCommentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorId = null,Object? checkInId = null,Object? text = null,Object? status = freezed,Object? createdAt = freezed,}) {
  return _then(ModeratedCommentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,checkInId: null == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ModeratedCommentDto].
extension ModeratedCommentDtoPatterns on ModeratedCommentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModeratedCommentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModeratedCommentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModeratedCommentDto value)  $default,){
final _that = this;
switch (_that) {
case _ModeratedCommentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModeratedCommentDto value)?  $default,){
final _that = this;
switch (_that) {
case _ModeratedCommentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorId,  String checkInId,  String text,  String? status, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModeratedCommentDto() when $default != null:
return $default(_that.id,_that.authorId,_that.checkInId,_that.text,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorId,  String checkInId,  String text,  String? status, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _ModeratedCommentDto():
return $default(_that.id,_that.authorId,_that.checkInId,_that.text,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorId,  String checkInId,  String text,  String? status, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ModeratedCommentDto() when $default != null:
return $default(_that.id,_that.authorId,_that.checkInId,_that.text,_that.status,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModeratedCommentDto extends ModeratedCommentDto {
  const _ModeratedCommentDto({required this.id, required this.authorId, required this.checkInId, this.text = '', this.status, @TimestampConverter() this.createdAt}): super._();
  factory _ModeratedCommentDto.fromJson(Map<String, dynamic> json) => _$ModeratedCommentDtoFromJson(json);

@override final  String id;
@override final  String authorId;
@override final  String checkInId;
@override@JsonKey() final  String text;
@override final  String? status;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of ModeratedCommentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModeratedCommentDtoCopyWith<_ModeratedCommentDto> get copyWith => __$ModeratedCommentDtoCopyWithImpl<_ModeratedCommentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModeratedCommentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModeratedCommentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.checkInId, checkInId) || other.checkInId == checkInId)&&(identical(other.text, text) || other.text == text)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,authorId,checkInId,text,status,createdAt);
}

@override
String toString() {
    return 'ModeratedCommentDto(id: $id, authorId: $authorId, checkInId: $checkInId, text: $text, status: $status, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ModeratedCommentDtoCopyWith<$Res> implements $ModeratedCommentDtoCopyWith<$Res> {
  factory _$ModeratedCommentDtoCopyWith(_ModeratedCommentDto value, $Res Function(_ModeratedCommentDto) _then) = __$ModeratedCommentDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorId, String checkInId, String text, String? status,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class __$ModeratedCommentDtoCopyWithImpl<$Res>
    implements _$ModeratedCommentDtoCopyWith<$Res> {
  __$ModeratedCommentDtoCopyWithImpl(this._self, this._then);

  final _ModeratedCommentDto _self;
  final $Res Function(_ModeratedCommentDto) _then;

/// Create a copy of ModeratedCommentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorId = null,Object? checkInId = null,Object? text = null,Object? status = freezed,Object? createdAt = freezed,}) {
  return _then(_ModeratedCommentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,checkInId: null == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$ModerationActionDto {

 String get id; String get targetType; String? get content; String? get account; int? get days; String? get reason;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of ModerationActionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModerationActionDtoCopyWith<ModerationActionDto> get copyWith => _$ModerationActionDtoCopyWithImpl<ModerationActionDto>(this as ModerationActionDto, _$identity);

  /// Serializes this ModerationActionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModerationActionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationActionDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.targetType, _this.targetType) || other.targetType == _this.targetType)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.days, _this.days) || other.days == _this.days)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModerationActionDto;
  return Object.hash(runtimeType,_this.id,_this.targetType,_this.content,_this.account,_this.days,_this.reason,_this.createdAt);
}

@override
String toString() {
  final _this = this as ModerationActionDto;
  return 'ModerationActionDto(id: ${_this.id}, targetType: ${_this.targetType}, content: ${_this.content}, account: ${_this.account}, days: ${_this.days}, reason: ${_this.reason}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ModerationActionDtoCopyWith<$Res>  {
  factory $ModerationActionDtoCopyWith(ModerationActionDto value, $Res Function(ModerationActionDto) _then) = _$ModerationActionDtoCopyWithImpl;
@useResult
$Res call({
 String id, String targetType, String? content, String? account, int? days, String? reason,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class _$ModerationActionDtoCopyWithImpl<$Res>
    implements $ModerationActionDtoCopyWith<$Res> {
  _$ModerationActionDtoCopyWithImpl(this._self, this._then);

  final ModerationActionDto _self;
  final $Res Function(ModerationActionDto) _then;

/// Create a copy of ModerationActionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? targetType = null,Object? content = freezed,Object? account = freezed,Object? days = freezed,Object? reason = freezed,Object? createdAt = freezed,}) {
  return _then(ModerationActionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String?,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ModerationActionDto].
extension ModerationActionDtoPatterns on ModerationActionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModerationActionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModerationActionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModerationActionDto value)  $default,){
final _that = this;
switch (_that) {
case _ModerationActionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModerationActionDto value)?  $default,){
final _that = this;
switch (_that) {
case _ModerationActionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String targetType,  String? content,  String? account,  int? days,  String? reason, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModerationActionDto() when $default != null:
return $default(_that.id,_that.targetType,_that.content,_that.account,_that.days,_that.reason,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String targetType,  String? content,  String? account,  int? days,  String? reason, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _ModerationActionDto():
return $default(_that.id,_that.targetType,_that.content,_that.account,_that.days,_that.reason,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String targetType,  String? content,  String? account,  int? days,  String? reason, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ModerationActionDto() when $default != null:
return $default(_that.id,_that.targetType,_that.content,_that.account,_that.days,_that.reason,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModerationActionDto extends ModerationActionDto {
  const _ModerationActionDto({required this.id, this.targetType = '', this.content, this.account, this.days, this.reason, @TimestampConverter() this.createdAt}): super._();
  factory _ModerationActionDto.fromJson(Map<String, dynamic> json) => _$ModerationActionDtoFromJson(json);

@override final  String id;
@override@JsonKey() final  String targetType;
@override final  String? content;
@override final  String? account;
@override final  int? days;
@override final  String? reason;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of ModerationActionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModerationActionDtoCopyWith<_ModerationActionDto> get copyWith => __$ModerationActionDtoCopyWithImpl<_ModerationActionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModerationActionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModerationActionDto&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.content, content) || other.content == content)&&(identical(other.account, account) || other.account == account)&&(identical(other.days, days) || other.days == days)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,targetType,content,account,days,reason,createdAt);
}

@override
String toString() {
    return 'ModerationActionDto(id: $id, targetType: $targetType, content: $content, account: $account, days: $days, reason: $reason, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ModerationActionDtoCopyWith<$Res> implements $ModerationActionDtoCopyWith<$Res> {
  factory _$ModerationActionDtoCopyWith(_ModerationActionDto value, $Res Function(_ModerationActionDto) _then) = __$ModerationActionDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String targetType, String? content, String? account, int? days, String? reason,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class __$ModerationActionDtoCopyWithImpl<$Res>
    implements _$ModerationActionDtoCopyWith<$Res> {
  __$ModerationActionDtoCopyWithImpl(this._self, this._then);

  final _ModerationActionDto _self;
  final $Res Function(_ModerationActionDto) _then;

/// Create a copy of ModerationActionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetType = null,Object? content = freezed,Object? account = freezed,Object? days = freezed,Object? reason = freezed,Object? createdAt = freezed,}) {
  return _then(_ModerationActionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as String,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String?,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
