// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'challenge_category.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CategorySnapshot {

 String get nameTr; String get nameEn; String get icon;
/// Create a copy of CategorySnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategorySnapshotCopyWith<CategorySnapshot> get copyWith => _$CategorySnapshotCopyWithImpl<CategorySnapshot>(this as CategorySnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CategorySnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategorySnapshot&&(identical(other.nameTr, _this.nameTr) || other.nameTr == _this.nameTr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.icon, _this.icon) || other.icon == _this.icon));
}


@override
int get hashCode {
  final _this = this as CategorySnapshot;
  return Object.hash(runtimeType,_this.nameTr,_this.nameEn,_this.icon);
}

@override
String toString() {
  final _this = this as CategorySnapshot;
  return 'CategorySnapshot(nameTr: ${_this.nameTr}, nameEn: ${_this.nameEn}, icon: ${_this.icon})';
}


}

/// @nodoc
abstract mixin class $CategorySnapshotCopyWith<$Res>  {
  factory $CategorySnapshotCopyWith(CategorySnapshot value, $Res Function(CategorySnapshot) _then) = _$CategorySnapshotCopyWithImpl;
@useResult
$Res call({
 String nameTr, String nameEn, String icon
});




}
/// @nodoc
class _$CategorySnapshotCopyWithImpl<$Res>
    implements $CategorySnapshotCopyWith<$Res> {
  _$CategorySnapshotCopyWithImpl(this._self, this._then);

  final CategorySnapshot _self;
  final $Res Function(CategorySnapshot) _then;

/// Create a copy of CategorySnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nameTr = null,Object? nameEn = null,Object? icon = null,}) {
  return _then(CategorySnapshot(
nameTr: null == nameTr ? _self.nameTr : nameTr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CategorySnapshot].
extension CategorySnapshotPatterns on CategorySnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategorySnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategorySnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategorySnapshot value)  $default,){
final _that = this;
switch (_that) {
case _CategorySnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategorySnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _CategorySnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nameTr,  String nameEn,  String icon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategorySnapshot() when $default != null:
return $default(_that.nameTr,_that.nameEn,_that.icon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nameTr,  String nameEn,  String icon)  $default,) {final _that = this;
switch (_that) {
case _CategorySnapshot():
return $default(_that.nameTr,_that.nameEn,_that.icon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nameTr,  String nameEn,  String icon)?  $default,) {final _that = this;
switch (_that) {
case _CategorySnapshot() when $default != null:
return $default(_that.nameTr,_that.nameEn,_that.icon);case _:
  return null;

}
}

}

/// @nodoc


class _CategorySnapshot extends CategorySnapshot {
  const _CategorySnapshot({this.nameTr = '', this.nameEn = '', this.icon = ''}): super._();
  

@override@JsonKey() final  String nameTr;
@override@JsonKey() final  String nameEn;
@override@JsonKey() final  String icon;

/// Create a copy of CategorySnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategorySnapshotCopyWith<_CategorySnapshot> get copyWith => __$CategorySnapshotCopyWithImpl<_CategorySnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategorySnapshot&&(identical(other.nameTr, nameTr) || other.nameTr == nameTr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.icon, icon) || other.icon == icon));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nameTr,nameEn,icon);
}

@override
String toString() {
    return 'CategorySnapshot(nameTr: $nameTr, nameEn: $nameEn, icon: $icon)';
}


}

/// @nodoc
abstract mixin class _$CategorySnapshotCopyWith<$Res> implements $CategorySnapshotCopyWith<$Res> {
  factory _$CategorySnapshotCopyWith(_CategorySnapshot value, $Res Function(_CategorySnapshot) _then) = __$CategorySnapshotCopyWithImpl;
@override @useResult
$Res call({
 String nameTr, String nameEn, String icon
});




}
/// @nodoc
class __$CategorySnapshotCopyWithImpl<$Res>
    implements _$CategorySnapshotCopyWith<$Res> {
  __$CategorySnapshotCopyWithImpl(this._self, this._then);

  final _CategorySnapshot _self;
  final $Res Function(_CategorySnapshot) _then;

/// Create a copy of CategorySnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nameTr = null,Object? nameEn = null,Object? icon = null,}) {
  return _then(_CategorySnapshot(
nameTr: null == nameTr ? _self.nameTr : nameTr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ChallengeCategory {

 String get id; CategorySnapshot get snapshot; int get order;
/// Create a copy of ChallengeCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeCategoryCopyWith<ChallengeCategory> get copyWith => _$ChallengeCategoryCopyWithImpl<ChallengeCategory>(this as ChallengeCategory, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChallengeCategory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeCategory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.snapshot, _this.snapshot) || other.snapshot == _this.snapshot)&&(identical(other.order, _this.order) || other.order == _this.order));
}


@override
int get hashCode {
  final _this = this as ChallengeCategory;
  return Object.hash(runtimeType,_this.id,_this.snapshot,_this.order);
}

@override
String toString() {
  final _this = this as ChallengeCategory;
  return 'ChallengeCategory(id: ${_this.id}, snapshot: ${_this.snapshot}, order: ${_this.order})';
}


}

/// @nodoc
abstract mixin class $ChallengeCategoryCopyWith<$Res>  {
  factory $ChallengeCategoryCopyWith(ChallengeCategory value, $Res Function(ChallengeCategory) _then) = _$ChallengeCategoryCopyWithImpl;
@useResult
$Res call({
 String id, CategorySnapshot snapshot, int order
});


$CategorySnapshotCopyWith<$Res> get snapshot;

}
/// @nodoc
class _$ChallengeCategoryCopyWithImpl<$Res>
    implements $ChallengeCategoryCopyWith<$Res> {
  _$ChallengeCategoryCopyWithImpl(this._self, this._then);

  final ChallengeCategory _self;
  final $Res Function(ChallengeCategory) _then;

/// Create a copy of ChallengeCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? snapshot = null,Object? order = null,}) {
  return _then(ChallengeCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as CategorySnapshot,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ChallengeCategory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategorySnapshotCopyWith<$Res> get snapshot {
  
  return $CategorySnapshotCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChallengeCategory].
extension ChallengeCategoryPatterns on ChallengeCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChallengeCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChallengeCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChallengeCategory value)  $default,){
final _that = this;
switch (_that) {
case _ChallengeCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChallengeCategory value)?  $default,){
final _that = this;
switch (_that) {
case _ChallengeCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  CategorySnapshot snapshot,  int order)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChallengeCategory() when $default != null:
return $default(_that.id,_that.snapshot,_that.order);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  CategorySnapshot snapshot,  int order)  $default,) {final _that = this;
switch (_that) {
case _ChallengeCategory():
return $default(_that.id,_that.snapshot,_that.order);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  CategorySnapshot snapshot,  int order)?  $default,) {final _that = this;
switch (_that) {
case _ChallengeCategory() when $default != null:
return $default(_that.id,_that.snapshot,_that.order);case _:
  return null;

}
}

}

/// @nodoc


class _ChallengeCategory implements ChallengeCategory {
  const _ChallengeCategory({required this.id, required this.snapshot, this.order = 0});
  

@override final  String id;
@override final  CategorySnapshot snapshot;
@override@JsonKey() final  int order;

/// Create a copy of ChallengeCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChallengeCategoryCopyWith<_ChallengeCategory> get copyWith => __$ChallengeCategoryCopyWithImpl<_ChallengeCategory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChallengeCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot)&&(identical(other.order, order) || other.order == order));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,snapshot,order);
}

@override
String toString() {
    return 'ChallengeCategory(id: $id, snapshot: $snapshot, order: $order)';
}


}

/// @nodoc
abstract mixin class _$ChallengeCategoryCopyWith<$Res> implements $ChallengeCategoryCopyWith<$Res> {
  factory _$ChallengeCategoryCopyWith(_ChallengeCategory value, $Res Function(_ChallengeCategory) _then) = __$ChallengeCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, CategorySnapshot snapshot, int order
});


@override $CategorySnapshotCopyWith<$Res> get snapshot;

}
/// @nodoc
class __$ChallengeCategoryCopyWithImpl<$Res>
    implements _$ChallengeCategoryCopyWith<$Res> {
  __$ChallengeCategoryCopyWithImpl(this._self, this._then);

  final _ChallengeCategory _self;
  final $Res Function(_ChallengeCategory) _then;

/// Create a copy of ChallengeCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? snapshot = null,Object? order = null,}) {
  return _then(_ChallengeCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as CategorySnapshot,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ChallengeCategory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategorySnapshotCopyWith<$Res> get snapshot {
  
  return $CategorySnapshotCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}

// dart format on
