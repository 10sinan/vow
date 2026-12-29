// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ModerationDecision {

 ContentAction get content; AccountAction get account;/// Only counts for a suspension.
 SuspensionLength get length; String get reason;
/// Create a copy of ModerationDecision
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModerationDecisionCopyWith<ModerationDecision> get copyWith => _$ModerationDecisionCopyWithImpl<ModerationDecision>(this as ModerationDecision, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ModerationDecision;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationDecision&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.length, _this.length) || other.length == _this.length)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}


@override
int get hashCode {
  final _this = this as ModerationDecision;
  return Object.hash(runtimeType,_this.content,_this.account,_this.length,_this.reason);
}

@override
String toString() {
  final _this = this as ModerationDecision;
  return 'ModerationDecision(content: ${_this.content}, account: ${_this.account}, length: ${_this.length}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $ModerationDecisionCopyWith<$Res>  {
  factory $ModerationDecisionCopyWith(ModerationDecision value, $Res Function(ModerationDecision) _then) = _$ModerationDecisionCopyWithImpl;
@useResult
$Res call({
 ContentAction content, AccountAction account, SuspensionLength length, String reason
});




}
/// @nodoc
class _$ModerationDecisionCopyWithImpl<$Res>
    implements $ModerationDecisionCopyWith<$Res> {
  _$ModerationDecisionCopyWithImpl(this._self, this._then);

  final ModerationDecision _self;
  final $Res Function(ModerationDecision) _then;

/// Create a copy of ModerationDecision
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? content = null,Object? account = null,Object? length = null,Object? reason = null,}) {
  return _then(ModerationDecision(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as ContentAction,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountAction,length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as SuspensionLength,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ModerationDecision].
extension ModerationDecisionPatterns on ModerationDecision {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModerationDecision value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModerationDecision() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModerationDecision value)  $default,){
final _that = this;
switch (_that) {
case _ModerationDecision():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModerationDecision value)?  $default,){
final _that = this;
switch (_that) {
case _ModerationDecision() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ContentAction content,  AccountAction account,  SuspensionLength length,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModerationDecision() when $default != null:
return $default(_that.content,_that.account,_that.length,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ContentAction content,  AccountAction account,  SuspensionLength length,  String reason)  $default,) {final _that = this;
switch (_that) {
case _ModerationDecision():
return $default(_that.content,_that.account,_that.length,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ContentAction content,  AccountAction account,  SuspensionLength length,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _ModerationDecision() when $default != null:
return $default(_that.content,_that.account,_that.length,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _ModerationDecision extends ModerationDecision {
  const _ModerationDecision({this.content = ContentAction.none, this.account = AccountAction.none, this.length = SuspensionLength.day, this.reason = ''}): super._();
  

@override@JsonKey() final  ContentAction content;
@override@JsonKey() final  AccountAction account;
/// Only counts for a suspension.
@override@JsonKey() final  SuspensionLength length;
@override@JsonKey() final  String reason;

/// Create a copy of ModerationDecision
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModerationDecisionCopyWith<_ModerationDecision> get copyWith => __$ModerationDecisionCopyWithImpl<_ModerationDecision>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModerationDecision&&(identical(other.content, content) || other.content == content)&&(identical(other.account, account) || other.account == account)&&(identical(other.length, length) || other.length == length)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,content,account,length,reason);
}

@override
String toString() {
    return 'ModerationDecision(content: $content, account: $account, length: $length, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ModerationDecisionCopyWith<$Res> implements $ModerationDecisionCopyWith<$Res> {
  factory _$ModerationDecisionCopyWith(_ModerationDecision value, $Res Function(_ModerationDecision) _then) = __$ModerationDecisionCopyWithImpl;
@override @useResult
$Res call({
 ContentAction content, AccountAction account, SuspensionLength length, String reason
});




}
/// @nodoc
class __$ModerationDecisionCopyWithImpl<$Res>
    implements _$ModerationDecisionCopyWith<$Res> {
  __$ModerationDecisionCopyWithImpl(this._self, this._then);

  final _ModerationDecision _self;
  final $Res Function(_ModerationDecision) _then;

/// Create a copy of ModerationDecision
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? content = null,Object? account = null,Object? length = null,Object? reason = null,}) {
  return _then(_ModerationDecision(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as ContentAction,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountAction,length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as SuspensionLength,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ModerationRequest {

/// Repeating the call under the same ID does nothing twice (§8.4).
 String get actionId; ReportTargetType get targetType; String get targetId; ModerationDecision get decision;/// The content the admin saw; needed to remove a check-in (BR-09).
 String? get revision;/// The latest report the admin saw (BR-07); `null` without a report.
 DateTime? get reportsUntil;
/// Create a copy of ModerationRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModerationRequestCopyWith<ModerationRequest> get copyWith => _$ModerationRequestCopyWithImpl<ModerationRequest>(this as ModerationRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ModerationRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationRequest&&(identical(other.actionId, _this.actionId) || other.actionId == _this.actionId)&&(identical(other.targetType, _this.targetType) || other.targetType == _this.targetType)&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.revision, _this.revision) || other.revision == _this.revision)&&(identical(other.reportsUntil, _this.reportsUntil) || other.reportsUntil == _this.reportsUntil));
}


@override
int get hashCode {
  final _this = this as ModerationRequest;
  return Object.hash(runtimeType,_this.actionId,_this.targetType,_this.targetId,_this.decision,_this.revision,_this.reportsUntil);
}

@override
String toString() {
  final _this = this as ModerationRequest;
  return 'ModerationRequest(actionId: ${_this.actionId}, targetType: ${_this.targetType}, targetId: ${_this.targetId}, decision: ${_this.decision}, revision: ${_this.revision}, reportsUntil: ${_this.reportsUntil})';
}


}

/// @nodoc
abstract mixin class $ModerationRequestCopyWith<$Res>  {
  factory $ModerationRequestCopyWith(ModerationRequest value, $Res Function(ModerationRequest) _then) = _$ModerationRequestCopyWithImpl;
@useResult
$Res call({
 String actionId, ReportTargetType targetType, String targetId, ModerationDecision decision, String? revision, DateTime? reportsUntil
});


$ModerationDecisionCopyWith<$Res> get decision;

}
/// @nodoc
class _$ModerationRequestCopyWithImpl<$Res>
    implements $ModerationRequestCopyWith<$Res> {
  _$ModerationRequestCopyWithImpl(this._self, this._then);

  final ModerationRequest _self;
  final $Res Function(ModerationRequest) _then;

/// Create a copy of ModerationRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? actionId = null,Object? targetType = null,Object? targetId = null,Object? decision = null,Object? revision = freezed,Object? reportsUntil = freezed,}) {
  return _then(ModerationRequest(
actionId: null == actionId ? _self.actionId : actionId // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as ReportTargetType,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as ModerationDecision,revision: freezed == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as String?,reportsUntil: freezed == reportsUntil ? _self.reportsUntil : reportsUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of ModerationRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModerationDecisionCopyWith<$Res> get decision {
  
  return $ModerationDecisionCopyWith<$Res>(_self.decision, (value) {
    return _then(_self.copyWith(decision: value));
  });
}
}


/// Adds pattern-matching-related methods to [ModerationRequest].
extension ModerationRequestPatterns on ModerationRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModerationRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModerationRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModerationRequest value)  $default,){
final _that = this;
switch (_that) {
case _ModerationRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModerationRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ModerationRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String actionId,  ReportTargetType targetType,  String targetId,  ModerationDecision decision,  String? revision,  DateTime? reportsUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModerationRequest() when $default != null:
return $default(_that.actionId,_that.targetType,_that.targetId,_that.decision,_that.revision,_that.reportsUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String actionId,  ReportTargetType targetType,  String targetId,  ModerationDecision decision,  String? revision,  DateTime? reportsUntil)  $default,) {final _that = this;
switch (_that) {
case _ModerationRequest():
return $default(_that.actionId,_that.targetType,_that.targetId,_that.decision,_that.revision,_that.reportsUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String actionId,  ReportTargetType targetType,  String targetId,  ModerationDecision decision,  String? revision,  DateTime? reportsUntil)?  $default,) {final _that = this;
switch (_that) {
case _ModerationRequest() when $default != null:
return $default(_that.actionId,_that.targetType,_that.targetId,_that.decision,_that.revision,_that.reportsUntil);case _:
  return null;

}
}

}

/// @nodoc


class _ModerationRequest implements ModerationRequest {
  const _ModerationRequest({required this.actionId, required this.targetType, required this.targetId, required this.decision, this.revision, this.reportsUntil});
  

/// Repeating the call under the same ID does nothing twice (§8.4).
@override final  String actionId;
@override final  ReportTargetType targetType;
@override final  String targetId;
@override final  ModerationDecision decision;
/// The content the admin saw; needed to remove a check-in (BR-09).
@override final  String? revision;
/// The latest report the admin saw (BR-07); `null` without a report.
@override final  DateTime? reportsUntil;

/// Create a copy of ModerationRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModerationRequestCopyWith<_ModerationRequest> get copyWith => __$ModerationRequestCopyWithImpl<_ModerationRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModerationRequest&&(identical(other.actionId, actionId) || other.actionId == actionId)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.reportsUntil, reportsUntil) || other.reportsUntil == reportsUntil));
}


@override
int get hashCode {
    return Object.hash(runtimeType,actionId,targetType,targetId,decision,revision,reportsUntil);
}

@override
String toString() {
    return 'ModerationRequest(actionId: $actionId, targetType: $targetType, targetId: $targetId, decision: $decision, revision: $revision, reportsUntil: $reportsUntil)';
}


}

/// @nodoc
abstract mixin class _$ModerationRequestCopyWith<$Res> implements $ModerationRequestCopyWith<$Res> {
  factory _$ModerationRequestCopyWith(_ModerationRequest value, $Res Function(_ModerationRequest) _then) = __$ModerationRequestCopyWithImpl;
@override @useResult
$Res call({
 String actionId, ReportTargetType targetType, String targetId, ModerationDecision decision, String? revision, DateTime? reportsUntil
});


@override $ModerationDecisionCopyWith<$Res> get decision;

}
/// @nodoc
class __$ModerationRequestCopyWithImpl<$Res>
    implements _$ModerationRequestCopyWith<$Res> {
  __$ModerationRequestCopyWithImpl(this._self, this._then);

  final _ModerationRequest _self;
  final $Res Function(_ModerationRequest) _then;

/// Create a copy of ModerationRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? actionId = null,Object? targetType = null,Object? targetId = null,Object? decision = null,Object? revision = freezed,Object? reportsUntil = freezed,}) {
  return _then(_ModerationRequest(
actionId: null == actionId ? _self.actionId : actionId // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as ReportTargetType,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as ModerationDecision,revision: freezed == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as String?,reportsUntil: freezed == reportsUntil ? _self.reportsUntil : reportsUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of ModerationRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModerationDecisionCopyWith<$Res> get decision {
  
  return $ModerationDecisionCopyWith<$Res>(_self.decision, (value) {
    return _then(_self.copyWith(decision: value));
  });
}
}

/// @nodoc
mixin _$ModerationAction {

 String get id; ReportTargetType get targetType; ContentAction get content; AccountAction get account; DateTime get createdAt; int? get days; String? get reason;
/// Create a copy of ModerationAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModerationActionCopyWith<ModerationAction> get copyWith => _$ModerationActionCopyWithImpl<ModerationAction>(this as ModerationAction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ModerationAction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModerationAction&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.targetType, _this.targetType) || other.targetType == _this.targetType)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.days, _this.days) || other.days == _this.days)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}


@override
int get hashCode {
  final _this = this as ModerationAction;
  return Object.hash(runtimeType,_this.id,_this.targetType,_this.content,_this.account,_this.createdAt,_this.days,_this.reason);
}

@override
String toString() {
  final _this = this as ModerationAction;
  return 'ModerationAction(id: ${_this.id}, targetType: ${_this.targetType}, content: ${_this.content}, account: ${_this.account}, createdAt: ${_this.createdAt}, days: ${_this.days}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $ModerationActionCopyWith<$Res>  {
  factory $ModerationActionCopyWith(ModerationAction value, $Res Function(ModerationAction) _then) = _$ModerationActionCopyWithImpl;
@useResult
$Res call({
 String id, ReportTargetType targetType, ContentAction content, AccountAction account, DateTime createdAt, int? days, String? reason
});




}
/// @nodoc
class _$ModerationActionCopyWithImpl<$Res>
    implements $ModerationActionCopyWith<$Res> {
  _$ModerationActionCopyWithImpl(this._self, this._then);

  final ModerationAction _self;
  final $Res Function(ModerationAction) _then;

/// Create a copy of ModerationAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? targetType = null,Object? content = null,Object? account = null,Object? createdAt = null,Object? days = freezed,Object? reason = freezed,}) {
  return _then(ModerationAction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as ReportTargetType,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as ContentAction,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountAction,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ModerationAction].
extension ModerationActionPatterns on ModerationAction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModerationAction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModerationAction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModerationAction value)  $default,){
final _that = this;
switch (_that) {
case _ModerationAction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModerationAction value)?  $default,){
final _that = this;
switch (_that) {
case _ModerationAction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ReportTargetType targetType,  ContentAction content,  AccountAction account,  DateTime createdAt,  int? days,  String? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModerationAction() when $default != null:
return $default(_that.id,_that.targetType,_that.content,_that.account,_that.createdAt,_that.days,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ReportTargetType targetType,  ContentAction content,  AccountAction account,  DateTime createdAt,  int? days,  String? reason)  $default,) {final _that = this;
switch (_that) {
case _ModerationAction():
return $default(_that.id,_that.targetType,_that.content,_that.account,_that.createdAt,_that.days,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ReportTargetType targetType,  ContentAction content,  AccountAction account,  DateTime createdAt,  int? days,  String? reason)?  $default,) {final _that = this;
switch (_that) {
case _ModerationAction() when $default != null:
return $default(_that.id,_that.targetType,_that.content,_that.account,_that.createdAt,_that.days,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _ModerationAction implements ModerationAction {
  const _ModerationAction({required this.id, required this.targetType, required this.content, required this.account, required this.createdAt, this.days, this.reason});
  

@override final  String id;
@override final  ReportTargetType targetType;
@override final  ContentAction content;
@override final  AccountAction account;
@override final  DateTime createdAt;
@override final  int? days;
@override final  String? reason;

/// Create a copy of ModerationAction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModerationActionCopyWith<_ModerationAction> get copyWith => __$ModerationActionCopyWithImpl<_ModerationAction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModerationAction&&(identical(other.id, id) || other.id == id)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.content, content) || other.content == content)&&(identical(other.account, account) || other.account == account)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.days, days) || other.days == days)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,targetType,content,account,createdAt,days,reason);
}

@override
String toString() {
    return 'ModerationAction(id: $id, targetType: $targetType, content: $content, account: $account, createdAt: $createdAt, days: $days, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ModerationActionCopyWith<$Res> implements $ModerationActionCopyWith<$Res> {
  factory _$ModerationActionCopyWith(_ModerationAction value, $Res Function(_ModerationAction) _then) = __$ModerationActionCopyWithImpl;
@override @useResult
$Res call({
 String id, ReportTargetType targetType, ContentAction content, AccountAction account, DateTime createdAt, int? days, String? reason
});




}
/// @nodoc
class __$ModerationActionCopyWithImpl<$Res>
    implements _$ModerationActionCopyWith<$Res> {
  __$ModerationActionCopyWithImpl(this._self, this._then);

  final _ModerationAction _self;
  final $Res Function(_ModerationAction) _then;

/// Create a copy of ModerationAction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetType = null,Object? content = null,Object? account = null,Object? createdAt = null,Object? days = freezed,Object? reason = freezed,}) {
  return _then(_ModerationAction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetType: null == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as ReportTargetType,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as ContentAction,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountAction,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,days: freezed == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
