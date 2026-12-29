// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Report {

 String get id; ReportTargetType get targetType;/// Whoever reports writes it, so it may be anything.
 String get targetId; String get reason; bool get isOpen; DateTime get createdAt;
/// Create a copy of Report
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportCopyWith<Report> get copyWith => _$ReportCopyWithImpl<Report>(this as Report, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Report;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Report&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.targetType, _this.targetType) || other.targetType == _this.targetType)&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as Report;
  return Object.hash(runtimeType,_this.id,_this.targetType,_this.targetId,_this.reason,_this.isOpen,_this.createdAt);
}

@override
String toString() {
  final _this = this as Report;
  return 'Report(id: ${_this.id}, targetType: ${_this.targetType}, targetId: ${_this.targetId}, reason: ${_this.reason}, isOpen: ${_this.isOpen}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ReportCopyWith<$Res>  {
  factory $ReportCopyWith(Report value, $Res Function(Report) _then) = _$ReportCopyWithImpl;
@useResult
$Res call({
 String id, ReportTargetType targetType, String targetId, String reason, bool isOpen, DateTime createdAt
});




}
/// @nodoc
class _$ReportCopyWithImpl<$Res>
    implements $ReportCopyWith<$Res> {
  _$ReportCopyWithImpl(this._self, this._then);

  final Report _self;
  final $Res Function(Report) _then;

/// Create a copy of Report
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? reason = null,Object? isOpen = null,Object? createdAt = null,}) {
  return _then(Report(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as ReportTargetType,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Report].
extension ReportPatterns on Report {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Report value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Report() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Report value)  $default,){
final _that = this;
switch (_that) {
case _Report():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Report value)?  $default,){
final _that = this;
switch (_that) {
case _Report() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ReportTargetType targetType,  String targetId,  String reason,  bool isOpen,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Report() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.isOpen,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ReportTargetType targetType,  String targetId,  String reason,  bool isOpen,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Report():
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.isOpen,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ReportTargetType targetType,  String targetId,  String reason,  bool isOpen,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Report() when $default != null:
return $default(_that.id,_that.targetType,_that.targetId,_that.reason,_that.isOpen,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _Report implements Report {
  const _Report({required this.id, required this.targetType, required this.targetId, required this.reason, required this.isOpen, required this.createdAt});
  

@override final  String id;
@override final  ReportTargetType targetType;
/// Whoever reports writes it, so it may be anything.
@override final  String targetId;
@override final  String reason;
@override final  bool isOpen;
@override final  DateTime createdAt;

/// Create a copy of Report
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportCopyWith<_Report> get copyWith => __$ReportCopyWithImpl<_Report>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Report&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,targetType,targetId,reason,isOpen,createdAt);
}

@override
String toString() {
    return 'Report(id: $id, targetType: $targetType, targetId: $targetId, reason: $reason, isOpen: $isOpen, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ReportCopyWith<$Res> implements $ReportCopyWith<$Res> {
  factory _$ReportCopyWith(_Report value, $Res Function(_Report) _then) = __$ReportCopyWithImpl;
@override @useResult
$Res call({
 String id, ReportTargetType targetType, String targetId, String reason, bool isOpen, DateTime createdAt
});




}
/// @nodoc
class __$ReportCopyWithImpl<$Res>
    implements _$ReportCopyWith<$Res> {
  __$ReportCopyWithImpl(this._self, this._then);

  final _Report _self;
  final $Res Function(_Report) _then;

/// Create a copy of Report
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetType = null,Object? targetId = null,Object? reason = null,Object? isOpen = null,Object? createdAt = null,}) {
  return _then(_Report(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as ReportTargetType,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$ModeratedComment {

 String get id; String get authorId; String get text; CommentStatus get status; DateTime get createdAt;/// When the check-in above it was created; `null` if that is gone. Only
/// known for a hidden comment, which it may keep from coming back (BR-12).
 DateTime? get checkInCreatedAt;
/// Create a copy of ModeratedComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModeratedCommentCopyWith<ModeratedComment> get copyWith => _$ModeratedCommentCopyWithImpl<ModeratedComment>(this as ModeratedComment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ModeratedComment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModeratedComment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.checkInCreatedAt, _this.checkInCreatedAt) || other.checkInCreatedAt == _this.checkInCreatedAt));
}


@override
int get hashCode {
  final _this = this as ModeratedComment;
  return Object.hash(runtimeType,_this.id,_this.authorId,_this.text,_this.status,_this.createdAt,_this.checkInCreatedAt);
}

@override
String toString() {
  final _this = this as ModeratedComment;
  return 'ModeratedComment(id: ${_this.id}, authorId: ${_this.authorId}, text: ${_this.text}, status: ${_this.status}, createdAt: ${_this.createdAt}, checkInCreatedAt: ${_this.checkInCreatedAt})';
}


}

/// @nodoc
abstract mixin class $ModeratedCommentCopyWith<$Res>  {
  factory $ModeratedCommentCopyWith(ModeratedComment value, $Res Function(ModeratedComment) _then) = _$ModeratedCommentCopyWithImpl;
@useResult
$Res call({
 String id, String authorId, String text, CommentStatus status, DateTime createdAt, DateTime? checkInCreatedAt
});




}
/// @nodoc
class _$ModeratedCommentCopyWithImpl<$Res>
    implements $ModeratedCommentCopyWith<$Res> {
  _$ModeratedCommentCopyWithImpl(this._self, this._then);

  final ModeratedComment _self;
  final $Res Function(ModeratedComment) _then;

/// Create a copy of ModeratedComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorId = null,Object? text = null,Object? status = null,Object? createdAt = null,Object? checkInCreatedAt = freezed,}) {
  return _then(ModeratedComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CommentStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,checkInCreatedAt: freezed == checkInCreatedAt ? _self.checkInCreatedAt : checkInCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ModeratedComment].
extension ModeratedCommentPatterns on ModeratedComment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModeratedComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModeratedComment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModeratedComment value)  $default,){
final _that = this;
switch (_that) {
case _ModeratedComment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModeratedComment value)?  $default,){
final _that = this;
switch (_that) {
case _ModeratedComment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorId,  String text,  CommentStatus status,  DateTime createdAt,  DateTime? checkInCreatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModeratedComment() when $default != null:
return $default(_that.id,_that.authorId,_that.text,_that.status,_that.createdAt,_that.checkInCreatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorId,  String text,  CommentStatus status,  DateTime createdAt,  DateTime? checkInCreatedAt)  $default,) {final _that = this;
switch (_that) {
case _ModeratedComment():
return $default(_that.id,_that.authorId,_that.text,_that.status,_that.createdAt,_that.checkInCreatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorId,  String text,  CommentStatus status,  DateTime createdAt,  DateTime? checkInCreatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ModeratedComment() when $default != null:
return $default(_that.id,_that.authorId,_that.text,_that.status,_that.createdAt,_that.checkInCreatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _ModeratedComment implements ModeratedComment {
  const _ModeratedComment({required this.id, required this.authorId, required this.text, required this.status, required this.createdAt, this.checkInCreatedAt});
  

@override final  String id;
@override final  String authorId;
@override final  String text;
@override final  CommentStatus status;
@override final  DateTime createdAt;
/// When the check-in above it was created; `null` if that is gone. Only
/// known for a hidden comment, which it may keep from coming back (BR-12).
@override final  DateTime? checkInCreatedAt;

/// Create a copy of ModeratedComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModeratedCommentCopyWith<_ModeratedComment> get copyWith => __$ModeratedCommentCopyWithImpl<_ModeratedComment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModeratedComment&&(identical(other.id, id) || other.id == id)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.text, text) || other.text == text)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.checkInCreatedAt, checkInCreatedAt) || other.checkInCreatedAt == checkInCreatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,authorId,text,status,createdAt,checkInCreatedAt);
}

@override
String toString() {
    return 'ModeratedComment(id: $id, authorId: $authorId, text: $text, status: $status, createdAt: $createdAt, checkInCreatedAt: $checkInCreatedAt)';
}


}

/// @nodoc
abstract mixin class _$ModeratedCommentCopyWith<$Res> implements $ModeratedCommentCopyWith<$Res> {
  factory _$ModeratedCommentCopyWith(_ModeratedComment value, $Res Function(_ModeratedComment) _then) = __$ModeratedCommentCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorId, String text, CommentStatus status, DateTime createdAt, DateTime? checkInCreatedAt
});




}
/// @nodoc
class __$ModeratedCommentCopyWithImpl<$Res>
    implements _$ModeratedCommentCopyWith<$Res> {
  __$ModeratedCommentCopyWithImpl(this._self, this._then);

  final _ModeratedComment _self;
  final $Res Function(_ModeratedComment) _then;

/// Create a copy of ModeratedComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorId = null,Object? text = null,Object? status = null,Object? createdAt = null,Object? checkInCreatedAt = freezed,}) {
  return _then(_ModeratedComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CommentStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,checkInCreatedAt: freezed == checkInCreatedAt ? _self.checkInCreatedAt : checkInCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
