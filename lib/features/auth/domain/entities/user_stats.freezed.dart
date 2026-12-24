// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserStats {

 int get challengesJoined; int get challengesWon; int get totalApproved; int get totalScore;
/// Create a copy of UserStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserStatsCopyWith<UserStats> get copyWith => _$UserStatsCopyWithImpl<UserStats>(this as UserStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserStats&&(identical(other.challengesJoined, _this.challengesJoined) || other.challengesJoined == _this.challengesJoined)&&(identical(other.challengesWon, _this.challengesWon) || other.challengesWon == _this.challengesWon)&&(identical(other.totalApproved, _this.totalApproved) || other.totalApproved == _this.totalApproved)&&(identical(other.totalScore, _this.totalScore) || other.totalScore == _this.totalScore));
}


@override
int get hashCode {
  final _this = this as UserStats;
  return Object.hash(runtimeType,_this.challengesJoined,_this.challengesWon,_this.totalApproved,_this.totalScore);
}

@override
String toString() {
  final _this = this as UserStats;
  return 'UserStats(challengesJoined: ${_this.challengesJoined}, challengesWon: ${_this.challengesWon}, totalApproved: ${_this.totalApproved}, totalScore: ${_this.totalScore})';
}


}

/// @nodoc
abstract mixin class $UserStatsCopyWith<$Res>  {
  factory $UserStatsCopyWith(UserStats value, $Res Function(UserStats) _then) = _$UserStatsCopyWithImpl;
@useResult
$Res call({
 int challengesJoined, int challengesWon, int totalApproved, int totalScore
});




}
/// @nodoc
class _$UserStatsCopyWithImpl<$Res>
    implements $UserStatsCopyWith<$Res> {
  _$UserStatsCopyWithImpl(this._self, this._then);

  final UserStats _self;
  final $Res Function(UserStats) _then;

/// Create a copy of UserStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? challengesJoined = null,Object? challengesWon = null,Object? totalApproved = null,Object? totalScore = null,}) {
  return _then(UserStats(
challengesJoined: null == challengesJoined ? _self.challengesJoined : challengesJoined // ignore: cast_nullable_to_non_nullable
as int,challengesWon: null == challengesWon ? _self.challengesWon : challengesWon // ignore: cast_nullable_to_non_nullable
as int,totalApproved: null == totalApproved ? _self.totalApproved : totalApproved // ignore: cast_nullable_to_non_nullable
as int,totalScore: null == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UserStats].
extension UserStatsPatterns on UserStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserStats value)  $default,){
final _that = this;
switch (_that) {
case _UserStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserStats value)?  $default,){
final _that = this;
switch (_that) {
case _UserStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int challengesJoined,  int challengesWon,  int totalApproved,  int totalScore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserStats() when $default != null:
return $default(_that.challengesJoined,_that.challengesWon,_that.totalApproved,_that.totalScore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int challengesJoined,  int challengesWon,  int totalApproved,  int totalScore)  $default,) {final _that = this;
switch (_that) {
case _UserStats():
return $default(_that.challengesJoined,_that.challengesWon,_that.totalApproved,_that.totalScore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int challengesJoined,  int challengesWon,  int totalApproved,  int totalScore)?  $default,) {final _that = this;
switch (_that) {
case _UserStats() when $default != null:
return $default(_that.challengesJoined,_that.challengesWon,_that.totalApproved,_that.totalScore);case _:
  return null;

}
}

}

/// @nodoc


class _UserStats implements UserStats {
  const _UserStats({this.challengesJoined = 0, this.challengesWon = 0, this.totalApproved = 0, this.totalScore = 0});
  

@override@JsonKey() final  int challengesJoined;
@override@JsonKey() final  int challengesWon;
@override@JsonKey() final  int totalApproved;
@override@JsonKey() final  int totalScore;

/// Create a copy of UserStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserStatsCopyWith<_UserStats> get copyWith => __$UserStatsCopyWithImpl<_UserStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserStats&&(identical(other.challengesJoined, challengesJoined) || other.challengesJoined == challengesJoined)&&(identical(other.challengesWon, challengesWon) || other.challengesWon == challengesWon)&&(identical(other.totalApproved, totalApproved) || other.totalApproved == totalApproved)&&(identical(other.totalScore, totalScore) || other.totalScore == totalScore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengesJoined,challengesWon,totalApproved,totalScore);
}

@override
String toString() {
    return 'UserStats(challengesJoined: $challengesJoined, challengesWon: $challengesWon, totalApproved: $totalApproved, totalScore: $totalScore)';
}


}

/// @nodoc
abstract mixin class _$UserStatsCopyWith<$Res> implements $UserStatsCopyWith<$Res> {
  factory _$UserStatsCopyWith(_UserStats value, $Res Function(_UserStats) _then) = __$UserStatsCopyWithImpl;
@override @useResult
$Res call({
 int challengesJoined, int challengesWon, int totalApproved, int totalScore
});




}
/// @nodoc
class __$UserStatsCopyWithImpl<$Res>
    implements _$UserStatsCopyWith<$Res> {
  __$UserStatsCopyWithImpl(this._self, this._then);

  final _UserStats _self;
  final $Res Function(_UserStats) _then;

/// Create a copy of UserStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? challengesJoined = null,Object? challengesWon = null,Object? totalApproved = null,Object? totalScore = null,}) {
  return _then(_UserStats(
challengesJoined: null == challengesJoined ? _self.challengesJoined : challengesJoined // ignore: cast_nullable_to_non_nullable
as int,challengesWon: null == challengesWon ? _self.challengesWon : challengesWon // ignore: cast_nullable_to_non_nullable
as int,totalApproved: null == totalApproved ? _self.totalApproved : totalApproved // ignore: cast_nullable_to_non_nullable
as int,totalScore: null == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
