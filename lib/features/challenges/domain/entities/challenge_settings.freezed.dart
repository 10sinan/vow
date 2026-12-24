// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'challenge_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Frequency {

 int? get timesPerWeek;
/// Create a copy of Frequency
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrequencyCopyWith<Frequency> get copyWith => _$FrequencyCopyWithImpl<Frequency>(this as Frequency, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Frequency;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Frequency&&(identical(other.timesPerWeek, _this.timesPerWeek) || other.timesPerWeek == _this.timesPerWeek));
}


@override
int get hashCode {
  final _this = this as Frequency;
  return Object.hash(runtimeType,_this.timesPerWeek);
}

@override
String toString() {
  final _this = this as Frequency;
  return 'Frequency(timesPerWeek: ${_this.timesPerWeek})';
}


}

/// @nodoc
abstract mixin class $FrequencyCopyWith<$Res>  {
  factory $FrequencyCopyWith(Frequency value, $Res Function(Frequency) _then) = _$FrequencyCopyWithImpl;
@useResult
$Res call({
 int? timesPerWeek
});




}
/// @nodoc
class _$FrequencyCopyWithImpl<$Res>
    implements $FrequencyCopyWith<$Res> {
  _$FrequencyCopyWithImpl(this._self, this._then);

  final Frequency _self;
  final $Res Function(Frequency) _then;

/// Create a copy of Frequency
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? timesPerWeek = freezed,}) {
  return _then(Frequency(
timesPerWeek: freezed == timesPerWeek ? _self.timesPerWeek : timesPerWeek // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Frequency].
extension FrequencyPatterns on Frequency {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Frequency value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Frequency() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Frequency value)  $default,){
final _that = this;
switch (_that) {
case _Frequency():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Frequency value)?  $default,){
final _that = this;
switch (_that) {
case _Frequency() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? timesPerWeek)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Frequency() when $default != null:
return $default(_that.timesPerWeek);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? timesPerWeek)  $default,) {final _that = this;
switch (_that) {
case _Frequency():
return $default(_that.timesPerWeek);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? timesPerWeek)?  $default,) {final _that = this;
switch (_that) {
case _Frequency() when $default != null:
return $default(_that.timesPerWeek);case _:
  return null;

}
}

}

/// @nodoc


class _Frequency extends Frequency {
  const _Frequency({this.timesPerWeek}): super._();
  

@override final  int? timesPerWeek;

/// Create a copy of Frequency
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrequencyCopyWith<_Frequency> get copyWith => __$FrequencyCopyWithImpl<_Frequency>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Frequency&&(identical(other.timesPerWeek, timesPerWeek) || other.timesPerWeek == timesPerWeek));
}


@override
int get hashCode {
    return Object.hash(runtimeType,timesPerWeek);
}

@override
String toString() {
    return 'Frequency(timesPerWeek: $timesPerWeek)';
}


}

/// @nodoc
abstract mixin class _$FrequencyCopyWith<$Res> implements $FrequencyCopyWith<$Res> {
  factory _$FrequencyCopyWith(_Frequency value, $Res Function(_Frequency) _then) = __$FrequencyCopyWithImpl;
@override @useResult
$Res call({
 int? timesPerWeek
});




}
/// @nodoc
class __$FrequencyCopyWithImpl<$Res>
    implements _$FrequencyCopyWith<$Res> {
  __$FrequencyCopyWithImpl(this._self, this._then);

  final _Frequency _self;
  final $Res Function(_Frequency) _then;

/// Create a copy of Frequency
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? timesPerWeek = freezed,}) {
  return _then(_Frequency(
timesPerWeek: freezed == timesPerWeek ? _self.timesPerWeek : timesPerWeek // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$CheckInWindow {

 int get startMinute; int get endMinute;
/// Create a copy of CheckInWindow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInWindowCopyWith<CheckInWindow> get copyWith => _$CheckInWindowCopyWithImpl<CheckInWindow>(this as CheckInWindow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckInWindow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInWindow&&(identical(other.startMinute, _this.startMinute) || other.startMinute == _this.startMinute)&&(identical(other.endMinute, _this.endMinute) || other.endMinute == _this.endMinute));
}


@override
int get hashCode {
  final _this = this as CheckInWindow;
  return Object.hash(runtimeType,_this.startMinute,_this.endMinute);
}

@override
String toString() {
  final _this = this as CheckInWindow;
  return 'CheckInWindow(startMinute: ${_this.startMinute}, endMinute: ${_this.endMinute})';
}


}

/// @nodoc
abstract mixin class $CheckInWindowCopyWith<$Res>  {
  factory $CheckInWindowCopyWith(CheckInWindow value, $Res Function(CheckInWindow) _then) = _$CheckInWindowCopyWithImpl;
@useResult
$Res call({
 int startMinute, int endMinute
});




}
/// @nodoc
class _$CheckInWindowCopyWithImpl<$Res>
    implements $CheckInWindowCopyWith<$Res> {
  _$CheckInWindowCopyWithImpl(this._self, this._then);

  final CheckInWindow _self;
  final $Res Function(CheckInWindow) _then;

/// Create a copy of CheckInWindow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startMinute = null,Object? endMinute = null,}) {
  return _then(CheckInWindow(
startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckInWindow].
extension CheckInWindowPatterns on CheckInWindow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckInWindow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckInWindow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckInWindow value)  $default,){
final _that = this;
switch (_that) {
case _CheckInWindow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckInWindow value)?  $default,){
final _that = this;
switch (_that) {
case _CheckInWindow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int startMinute,  int endMinute)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckInWindow() when $default != null:
return $default(_that.startMinute,_that.endMinute);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int startMinute,  int endMinute)  $default,) {final _that = this;
switch (_that) {
case _CheckInWindow():
return $default(_that.startMinute,_that.endMinute);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int startMinute,  int endMinute)?  $default,) {final _that = this;
switch (_that) {
case _CheckInWindow() when $default != null:
return $default(_that.startMinute,_that.endMinute);case _:
  return null;

}
}

}

/// @nodoc


class _CheckInWindow implements CheckInWindow {
  const _CheckInWindow({this.startMinute = 5 * 60, this.endMinute = 23 * 60 + 59});
  

@override@JsonKey() final  int startMinute;
@override@JsonKey() final  int endMinute;

/// Create a copy of CheckInWindow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInWindowCopyWith<_CheckInWindow> get copyWith => __$CheckInWindowCopyWithImpl<_CheckInWindow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckInWindow&&(identical(other.startMinute, startMinute) || other.startMinute == startMinute)&&(identical(other.endMinute, endMinute) || other.endMinute == endMinute));
}


@override
int get hashCode {
    return Object.hash(runtimeType,startMinute,endMinute);
}

@override
String toString() {
    return 'CheckInWindow(startMinute: $startMinute, endMinute: $endMinute)';
}


}

/// @nodoc
abstract mixin class _$CheckInWindowCopyWith<$Res> implements $CheckInWindowCopyWith<$Res> {
  factory _$CheckInWindowCopyWith(_CheckInWindow value, $Res Function(_CheckInWindow) _then) = __$CheckInWindowCopyWithImpl;
@override @useResult
$Res call({
 int startMinute, int endMinute
});




}
/// @nodoc
class __$CheckInWindowCopyWithImpl<$Res>
    implements _$CheckInWindowCopyWith<$Res> {
  __$CheckInWindowCopyWithImpl(this._self, this._then);

  final _CheckInWindow _self;
  final $Res Function(_CheckInWindow) _then;

/// Create a copy of CheckInWindow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startMinute = null,Object? endMinute = null,}) {
  return _then(_CheckInWindow(
startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$PenaltyRule {

 PenaltyType get type; int get points; String get socialText;
/// Create a copy of PenaltyRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PenaltyRuleCopyWith<PenaltyRule> get copyWith => _$PenaltyRuleCopyWithImpl<PenaltyRule>(this as PenaltyRule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PenaltyRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PenaltyRule&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.socialText, _this.socialText) || other.socialText == _this.socialText));
}


@override
int get hashCode {
  final _this = this as PenaltyRule;
  return Object.hash(runtimeType,_this.type,_this.points,_this.socialText);
}

@override
String toString() {
  final _this = this as PenaltyRule;
  return 'PenaltyRule(type: ${_this.type}, points: ${_this.points}, socialText: ${_this.socialText})';
}


}

/// @nodoc
abstract mixin class $PenaltyRuleCopyWith<$Res>  {
  factory $PenaltyRuleCopyWith(PenaltyRule value, $Res Function(PenaltyRule) _then) = _$PenaltyRuleCopyWithImpl;
@useResult
$Res call({
 PenaltyType type, int points, String socialText
});




}
/// @nodoc
class _$PenaltyRuleCopyWithImpl<$Res>
    implements $PenaltyRuleCopyWith<$Res> {
  _$PenaltyRuleCopyWithImpl(this._self, this._then);

  final PenaltyRule _self;
  final $Res Function(PenaltyRule) _then;

/// Create a copy of PenaltyRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? points = null,Object? socialText = null,}) {
  return _then(PenaltyRule(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PenaltyType,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,socialText: null == socialText ? _self.socialText : socialText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PenaltyRule].
extension PenaltyRulePatterns on PenaltyRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PenaltyRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PenaltyRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PenaltyRule value)  $default,){
final _that = this;
switch (_that) {
case _PenaltyRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PenaltyRule value)?  $default,){
final _that = this;
switch (_that) {
case _PenaltyRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PenaltyType type,  int points,  String socialText)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PenaltyRule() when $default != null:
return $default(_that.type,_that.points,_that.socialText);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PenaltyType type,  int points,  String socialText)  $default,) {final _that = this;
switch (_that) {
case _PenaltyRule():
return $default(_that.type,_that.points,_that.socialText);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PenaltyType type,  int points,  String socialText)?  $default,) {final _that = this;
switch (_that) {
case _PenaltyRule() when $default != null:
return $default(_that.type,_that.points,_that.socialText);case _:
  return null;

}
}

}

/// @nodoc


class _PenaltyRule implements PenaltyRule {
  const _PenaltyRule({this.type = PenaltyType.points, this.points = 5, this.socialText = ''});
  

@override@JsonKey() final  PenaltyType type;
@override@JsonKey() final  int points;
@override@JsonKey() final  String socialText;

/// Create a copy of PenaltyRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PenaltyRuleCopyWith<_PenaltyRule> get copyWith => __$PenaltyRuleCopyWithImpl<_PenaltyRule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PenaltyRule&&(identical(other.type, type) || other.type == type)&&(identical(other.points, points) || other.points == points)&&(identical(other.socialText, socialText) || other.socialText == socialText));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,points,socialText);
}

@override
String toString() {
    return 'PenaltyRule(type: $type, points: $points, socialText: $socialText)';
}


}

/// @nodoc
abstract mixin class _$PenaltyRuleCopyWith<$Res> implements $PenaltyRuleCopyWith<$Res> {
  factory _$PenaltyRuleCopyWith(_PenaltyRule value, $Res Function(_PenaltyRule) _then) = __$PenaltyRuleCopyWithImpl;
@override @useResult
$Res call({
 PenaltyType type, int points, String socialText
});




}
/// @nodoc
class __$PenaltyRuleCopyWithImpl<$Res>
    implements _$PenaltyRuleCopyWith<$Res> {
  __$PenaltyRuleCopyWithImpl(this._self, this._then);

  final _PenaltyRule _self;
  final $Res Function(_PenaltyRule) _then;

/// Create a copy of PenaltyRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? points = null,Object? socialText = null,}) {
  return _then(_PenaltyRule(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PenaltyType,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,socialText: null == socialText ? _self.socialText : socialText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ChallengeSettings {

 CalendarDay get firstDay; CalendarDay get lastDay; String get timezone; String get title; String get description; String get categoryId; String get rules; String get moderatorId; bool get allowModeratorAsPlayer; Frequency get frequency; CheckInWindow get checkInWindow; bool get noteRequired; bool get cameraOnly; PenaltyRule get penaltyRule; int get maxParticipants;
/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeSettingsCopyWith<ChallengeSettings> get copyWith => _$ChallengeSettingsCopyWithImpl<ChallengeSettings>(this as ChallengeSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChallengeSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeSettings&&(identical(other.firstDay, _this.firstDay) || other.firstDay == _this.firstDay)&&(identical(other.lastDay, _this.lastDay) || other.lastDay == _this.lastDay)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&(identical(other.moderatorId, _this.moderatorId) || other.moderatorId == _this.moderatorId)&&(identical(other.allowModeratorAsPlayer, _this.allowModeratorAsPlayer) || other.allowModeratorAsPlayer == _this.allowModeratorAsPlayer)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency)&&(identical(other.checkInWindow, _this.checkInWindow) || other.checkInWindow == _this.checkInWindow)&&(identical(other.noteRequired, _this.noteRequired) || other.noteRequired == _this.noteRequired)&&(identical(other.cameraOnly, _this.cameraOnly) || other.cameraOnly == _this.cameraOnly)&&(identical(other.penaltyRule, _this.penaltyRule) || other.penaltyRule == _this.penaltyRule)&&(identical(other.maxParticipants, _this.maxParticipants) || other.maxParticipants == _this.maxParticipants));
}


@override
int get hashCode {
  final _this = this as ChallengeSettings;
  return Object.hash(runtimeType,_this.firstDay,_this.lastDay,_this.timezone,_this.title,_this.description,_this.categoryId,_this.rules,_this.moderatorId,_this.allowModeratorAsPlayer,_this.frequency,_this.checkInWindow,_this.noteRequired,_this.cameraOnly,_this.penaltyRule,_this.maxParticipants);
}

@override
String toString() {
  final _this = this as ChallengeSettings;
  return 'ChallengeSettings(firstDay: ${_this.firstDay}, lastDay: ${_this.lastDay}, timezone: ${_this.timezone}, title: ${_this.title}, description: ${_this.description}, categoryId: ${_this.categoryId}, rules: ${_this.rules}, moderatorId: ${_this.moderatorId}, allowModeratorAsPlayer: ${_this.allowModeratorAsPlayer}, frequency: ${_this.frequency}, checkInWindow: ${_this.checkInWindow}, noteRequired: ${_this.noteRequired}, cameraOnly: ${_this.cameraOnly}, penaltyRule: ${_this.penaltyRule}, maxParticipants: ${_this.maxParticipants})';
}


}

/// @nodoc
abstract mixin class $ChallengeSettingsCopyWith<$Res>  {
  factory $ChallengeSettingsCopyWith(ChallengeSettings value, $Res Function(ChallengeSettings) _then) = _$ChallengeSettingsCopyWithImpl;
@useResult
$Res call({
 CalendarDay firstDay, CalendarDay lastDay, String timezone, String title, String description, String categoryId, String rules, String moderatorId, bool allowModeratorAsPlayer, Frequency frequency, CheckInWindow checkInWindow, bool noteRequired, bool cameraOnly, PenaltyRule penaltyRule, int maxParticipants
});


$FrequencyCopyWith<$Res> get frequency;$CheckInWindowCopyWith<$Res> get checkInWindow;$PenaltyRuleCopyWith<$Res> get penaltyRule;

}
/// @nodoc
class _$ChallengeSettingsCopyWithImpl<$Res>
    implements $ChallengeSettingsCopyWith<$Res> {
  _$ChallengeSettingsCopyWithImpl(this._self, this._then);

  final ChallengeSettings _self;
  final $Res Function(ChallengeSettings) _then;

/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstDay = null,Object? lastDay = null,Object? timezone = null,Object? title = null,Object? description = null,Object? categoryId = null,Object? rules = null,Object? moderatorId = null,Object? allowModeratorAsPlayer = null,Object? frequency = null,Object? checkInWindow = null,Object? noteRequired = null,Object? cameraOnly = null,Object? penaltyRule = null,Object? maxParticipants = null,}) {
  return _then(ChallengeSettings(
firstDay: null == firstDay ? _self.firstDay : firstDay // ignore: cast_nullable_to_non_nullable
as CalendarDay,lastDay: null == lastDay ? _self.lastDay : lastDay // ignore: cast_nullable_to_non_nullable
as CalendarDay,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as String,moderatorId: null == moderatorId ? _self.moderatorId : moderatorId // ignore: cast_nullable_to_non_nullable
as String,allowModeratorAsPlayer: null == allowModeratorAsPlayer ? _self.allowModeratorAsPlayer : allowModeratorAsPlayer // ignore: cast_nullable_to_non_nullable
as bool,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as Frequency,checkInWindow: null == checkInWindow ? _self.checkInWindow : checkInWindow // ignore: cast_nullable_to_non_nullable
as CheckInWindow,noteRequired: null == noteRequired ? _self.noteRequired : noteRequired // ignore: cast_nullable_to_non_nullable
as bool,cameraOnly: null == cameraOnly ? _self.cameraOnly : cameraOnly // ignore: cast_nullable_to_non_nullable
as bool,penaltyRule: null == penaltyRule ? _self.penaltyRule : penaltyRule // ignore: cast_nullable_to_non_nullable
as PenaltyRule,maxParticipants: null == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FrequencyCopyWith<$Res> get frequency {
  
  return $FrequencyCopyWith<$Res>(_self.frequency, (value) {
    return _then(_self.copyWith(frequency: value));
  });
}/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckInWindowCopyWith<$Res> get checkInWindow {
  
  return $CheckInWindowCopyWith<$Res>(_self.checkInWindow, (value) {
    return _then(_self.copyWith(checkInWindow: value));
  });
}/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PenaltyRuleCopyWith<$Res> get penaltyRule {
  
  return $PenaltyRuleCopyWith<$Res>(_self.penaltyRule, (value) {
    return _then(_self.copyWith(penaltyRule: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChallengeSettings].
extension ChallengeSettingsPatterns on ChallengeSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengeSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengeSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengeSettings value)  $default,){
final _that = this;
switch (_that) {
case _ChallengeSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengeSettings value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengeSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CalendarDay firstDay,  CalendarDay lastDay,  String timezone,  String title,  String description,  String categoryId,  String rules,  String moderatorId,  bool allowModeratorAsPlayer,  Frequency frequency,  CheckInWindow checkInWindow,  bool noteRequired,  bool cameraOnly,  PenaltyRule penaltyRule,  int maxParticipants)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengeSettings() when $default != null:
return $default(_that.firstDay,_that.lastDay,_that.timezone,_that.title,_that.description,_that.categoryId,_that.rules,_that.moderatorId,_that.allowModeratorAsPlayer,_that.frequency,_that.checkInWindow,_that.noteRequired,_that.cameraOnly,_that.penaltyRule,_that.maxParticipants);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CalendarDay firstDay,  CalendarDay lastDay,  String timezone,  String title,  String description,  String categoryId,  String rules,  String moderatorId,  bool allowModeratorAsPlayer,  Frequency frequency,  CheckInWindow checkInWindow,  bool noteRequired,  bool cameraOnly,  PenaltyRule penaltyRule,  int maxParticipants)  $default,) {final _that = this;
switch (_that) {
case _ChallengeSettings():
return $default(_that.firstDay,_that.lastDay,_that.timezone,_that.title,_that.description,_that.categoryId,_that.rules,_that.moderatorId,_that.allowModeratorAsPlayer,_that.frequency,_that.checkInWindow,_that.noteRequired,_that.cameraOnly,_that.penaltyRule,_that.maxParticipants);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CalendarDay firstDay,  CalendarDay lastDay,  String timezone,  String title,  String description,  String categoryId,  String rules,  String moderatorId,  bool allowModeratorAsPlayer,  Frequency frequency,  CheckInWindow checkInWindow,  bool noteRequired,  bool cameraOnly,  PenaltyRule penaltyRule,  int maxParticipants)?  $default,) {final _that = this;
switch (_that) {
case _ChallengeSettings() when $default != null:
return $default(_that.firstDay,_that.lastDay,_that.timezone,_that.title,_that.description,_that.categoryId,_that.rules,_that.moderatorId,_that.allowModeratorAsPlayer,_that.frequency,_that.checkInWindow,_that.noteRequired,_that.cameraOnly,_that.penaltyRule,_that.maxParticipants);case _:
  return null;

}
}

}

/// @nodoc


class _ChallengeSettings extends ChallengeSettings {
  const _ChallengeSettings({required this.firstDay, required this.lastDay, required this.timezone, this.title = '', this.description = '', this.categoryId = '', this.rules = '', this.moderatorId = '', this.allowModeratorAsPlayer = false, this.frequency = const Frequency(), this.checkInWindow = const CheckInWindow(), this.noteRequired = false, this.cameraOnly = false, this.penaltyRule = const PenaltyRule(), this.maxParticipants = 10}): super._();
  

@override final  CalendarDay firstDay;
@override final  CalendarDay lastDay;
@override final  String timezone;
@override@JsonKey() final  String title;
@override@JsonKey() final  String description;
@override@JsonKey() final  String categoryId;
@override@JsonKey() final  String rules;
@override@JsonKey() final  String moderatorId;
@override@JsonKey() final  bool allowModeratorAsPlayer;
@override@JsonKey() final  Frequency frequency;
@override@JsonKey() final  CheckInWindow checkInWindow;
@override@JsonKey() final  bool noteRequired;
@override@JsonKey() final  bool cameraOnly;
@override@JsonKey() final  PenaltyRule penaltyRule;
@override@JsonKey() final  int maxParticipants;

/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengeSettingsCopyWith<_ChallengeSettings> get copyWith => __$ChallengeSettingsCopyWithImpl<_ChallengeSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengeSettings&&(identical(other.firstDay, firstDay) || other.firstDay == firstDay)&&(identical(other.lastDay, lastDay) || other.lastDay == lastDay)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.rules, rules) || other.rules == rules)&&(identical(other.moderatorId, moderatorId) || other.moderatorId == moderatorId)&&(identical(other.allowModeratorAsPlayer, allowModeratorAsPlayer) || other.allowModeratorAsPlayer == allowModeratorAsPlayer)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.checkInWindow, checkInWindow) || other.checkInWindow == checkInWindow)&&(identical(other.noteRequired, noteRequired) || other.noteRequired == noteRequired)&&(identical(other.cameraOnly, cameraOnly) || other.cameraOnly == cameraOnly)&&(identical(other.penaltyRule, penaltyRule) || other.penaltyRule == penaltyRule)&&(identical(other.maxParticipants, maxParticipants) || other.maxParticipants == maxParticipants));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstDay,lastDay,timezone,title,description,categoryId,rules,moderatorId,allowModeratorAsPlayer,frequency,checkInWindow,noteRequired,cameraOnly,penaltyRule,maxParticipants);
}

@override
String toString() {
    return 'ChallengeSettings(firstDay: $firstDay, lastDay: $lastDay, timezone: $timezone, title: $title, description: $description, categoryId: $categoryId, rules: $rules, moderatorId: $moderatorId, allowModeratorAsPlayer: $allowModeratorAsPlayer, frequency: $frequency, checkInWindow: $checkInWindow, noteRequired: $noteRequired, cameraOnly: $cameraOnly, penaltyRule: $penaltyRule, maxParticipants: $maxParticipants)';
}


}

/// @nodoc
abstract mixin class _$ChallengeSettingsCopyWith<$Res> implements $ChallengeSettingsCopyWith<$Res> {
  factory _$ChallengeSettingsCopyWith(_ChallengeSettings value, $Res Function(_ChallengeSettings) _then) = __$ChallengeSettingsCopyWithImpl;
@override @useResult
$Res call({
 CalendarDay firstDay, CalendarDay lastDay, String timezone, String title, String description, String categoryId, String rules, String moderatorId, bool allowModeratorAsPlayer, Frequency frequency, CheckInWindow checkInWindow, bool noteRequired, bool cameraOnly, PenaltyRule penaltyRule, int maxParticipants
});


@override $FrequencyCopyWith<$Res> get frequency;@override $CheckInWindowCopyWith<$Res> get checkInWindow;@override $PenaltyRuleCopyWith<$Res> get penaltyRule;

}
/// @nodoc
class __$ChallengeSettingsCopyWithImpl<$Res>
    implements _$ChallengeSettingsCopyWith<$Res> {
  __$ChallengeSettingsCopyWithImpl(this._self, this._then);

  final _ChallengeSettings _self;
  final $Res Function(_ChallengeSettings) _then;

/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstDay = null,Object? lastDay = null,Object? timezone = null,Object? title = null,Object? description = null,Object? categoryId = null,Object? rules = null,Object? moderatorId = null,Object? allowModeratorAsPlayer = null,Object? frequency = null,Object? checkInWindow = null,Object? noteRequired = null,Object? cameraOnly = null,Object? penaltyRule = null,Object? maxParticipants = null,}) {
  return _then(_ChallengeSettings(
firstDay: null == firstDay ? _self.firstDay : firstDay // ignore: cast_nullable_to_non_nullable
as CalendarDay,lastDay: null == lastDay ? _self.lastDay : lastDay // ignore: cast_nullable_to_non_nullable
as CalendarDay,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as String,moderatorId: null == moderatorId ? _self.moderatorId : moderatorId // ignore: cast_nullable_to_non_nullable
as String,allowModeratorAsPlayer: null == allowModeratorAsPlayer ? _self.allowModeratorAsPlayer : allowModeratorAsPlayer // ignore: cast_nullable_to_non_nullable
as bool,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as Frequency,checkInWindow: null == checkInWindow ? _self.checkInWindow : checkInWindow // ignore: cast_nullable_to_non_nullable
as CheckInWindow,noteRequired: null == noteRequired ? _self.noteRequired : noteRequired // ignore: cast_nullable_to_non_nullable
as bool,cameraOnly: null == cameraOnly ? _self.cameraOnly : cameraOnly // ignore: cast_nullable_to_non_nullable
as bool,penaltyRule: null == penaltyRule ? _self.penaltyRule : penaltyRule // ignore: cast_nullable_to_non_nullable
as PenaltyRule,maxParticipants: null == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FrequencyCopyWith<$Res> get frequency {
  
  return $FrequencyCopyWith<$Res>(_self.frequency, (value) {
    return _then(_self.copyWith(frequency: value));
  });
}/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckInWindowCopyWith<$Res> get checkInWindow {
  
  return $CheckInWindowCopyWith<$Res>(_self.checkInWindow, (value) {
    return _then(_self.copyWith(checkInWindow: value));
  });
}/// Create a copy of ChallengeSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PenaltyRuleCopyWith<$Res> get penaltyRule {
  
  return $PenaltyRuleCopyWith<$Res>(_self.penaltyRule, (value) {
    return _then(_self.copyWith(penaltyRule: value));
  });
}
}

// dart format on
