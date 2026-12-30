// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CategoryDraft {

 String get slug; LocalizedText get name; String get icon;/// `#RRGGBB`.
 String get color; int get order; bool get isActive;
/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryDraftCopyWith<CategoryDraft> get copyWith => _$CategoryDraftCopyWithImpl<CategoryDraft>(this as CategoryDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CategoryDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryDraft&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}


@override
int get hashCode {
  final _this = this as CategoryDraft;
  return Object.hash(runtimeType,_this.slug,_this.name,_this.icon,_this.color,_this.order,_this.isActive);
}

@override
String toString() {
  final _this = this as CategoryDraft;
  return 'CategoryDraft(slug: ${_this.slug}, name: ${_this.name}, icon: ${_this.icon}, color: ${_this.color}, order: ${_this.order}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $CategoryDraftCopyWith<$Res>  {
  factory $CategoryDraftCopyWith(CategoryDraft value, $Res Function(CategoryDraft) _then) = _$CategoryDraftCopyWithImpl;
@useResult
$Res call({
 String slug, LocalizedText name, String icon, String color, int order, bool isActive
});


$LocalizedTextCopyWith<$Res> get name;

}
/// @nodoc
class _$CategoryDraftCopyWithImpl<$Res>
    implements $CategoryDraftCopyWith<$Res> {
  _$CategoryDraftCopyWithImpl(this._self, this._then);

  final CategoryDraft _self;
  final $Res Function(CategoryDraft) _then;

/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? name = null,Object? icon = null,Object? color = null,Object? order = null,Object? isActive = null,}) {
  return _then(CategoryDraft(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get name {
  
  return $LocalizedTextCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}


/// Adds pattern-matching-related methods to [CategoryDraft].
extension CategoryDraftPatterns on CategoryDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryDraft value)  $default,){
final _that = this;
switch (_that) {
case _CategoryDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryDraft value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String slug,  LocalizedText name,  String icon,  String color,  int order,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryDraft() when $default != null:
return $default(_that.slug,_that.name,_that.icon,_that.color,_that.order,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String slug,  LocalizedText name,  String icon,  String color,  int order,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _CategoryDraft():
return $default(_that.slug,_that.name,_that.icon,_that.color,_that.order,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String slug,  LocalizedText name,  String icon,  String color,  int order,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _CategoryDraft() when $default != null:
return $default(_that.slug,_that.name,_that.icon,_that.color,_that.order,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc


class _CategoryDraft extends CategoryDraft {
  const _CategoryDraft({this.slug = '', this.name = const LocalizedText(), this.icon = '', this.color = '', this.order = 0, this.isActive = true}): super._();
  

@override@JsonKey() final  String slug;
@override@JsonKey() final  LocalizedText name;
@override@JsonKey() final  String icon;
/// `#RRGGBB`.
@override@JsonKey() final  String color;
@override@JsonKey() final  int order;
@override@JsonKey() final  bool isActive;

/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryDraftCopyWith<_CategoryDraft> get copyWith => __$CategoryDraftCopyWithImpl<_CategoryDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryDraft&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.order, order) || other.order == order)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode {
    return Object.hash(runtimeType,slug,name,icon,color,order,isActive);
}

@override
String toString() {
    return 'CategoryDraft(slug: $slug, name: $name, icon: $icon, color: $color, order: $order, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$CategoryDraftCopyWith<$Res> implements $CategoryDraftCopyWith<$Res> {
  factory _$CategoryDraftCopyWith(_CategoryDraft value, $Res Function(_CategoryDraft) _then) = __$CategoryDraftCopyWithImpl;
@override @useResult
$Res call({
 String slug, LocalizedText name, String icon, String color, int order, bool isActive
});


@override $LocalizedTextCopyWith<$Res> get name;

}
/// @nodoc
class __$CategoryDraftCopyWithImpl<$Res>
    implements _$CategoryDraftCopyWith<$Res> {
  __$CategoryDraftCopyWithImpl(this._self, this._then);

  final _CategoryDraft _self;
  final $Res Function(_CategoryDraft) _then;

/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? name = null,Object? icon = null,Object? color = null,Object? order = null,Object? isActive = null,}) {
  return _then(_CategoryDraft(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get name {
  
  return $LocalizedTextCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}

/// @nodoc
mixin _$BadgeDraft {

 String get slug; LocalizedText get name; LocalizedText get description; String get icon; BadgeTier get tier;/// `null` for one that this version does not know.
 BadgeCriteriaType? get criteria; int get threshold; bool get isActive;
/// Create a copy of BadgeDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BadgeDraftCopyWith<BadgeDraft> get copyWith => _$BadgeDraftCopyWithImpl<BadgeDraft>(this as BadgeDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BadgeDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BadgeDraft&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.criteria, _this.criteria) || other.criteria == _this.criteria)&&(identical(other.threshold, _this.threshold) || other.threshold == _this.threshold)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}


@override
int get hashCode {
  final _this = this as BadgeDraft;
  return Object.hash(runtimeType,_this.slug,_this.name,_this.description,_this.icon,_this.tier,_this.criteria,_this.threshold,_this.isActive);
}

@override
String toString() {
  final _this = this as BadgeDraft;
  return 'BadgeDraft(slug: ${_this.slug}, name: ${_this.name}, description: ${_this.description}, icon: ${_this.icon}, tier: ${_this.tier}, criteria: ${_this.criteria}, threshold: ${_this.threshold}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $BadgeDraftCopyWith<$Res>  {
  factory $BadgeDraftCopyWith(BadgeDraft value, $Res Function(BadgeDraft) _then) = _$BadgeDraftCopyWithImpl;
@useResult
$Res call({
 String slug, LocalizedText name, LocalizedText description, String icon, BadgeTier tier, BadgeCriteriaType? criteria, int threshold, bool isActive
});


$LocalizedTextCopyWith<$Res> get name;$LocalizedTextCopyWith<$Res> get description;

}
/// @nodoc
class _$BadgeDraftCopyWithImpl<$Res>
    implements $BadgeDraftCopyWith<$Res> {
  _$BadgeDraftCopyWithImpl(this._self, this._then);

  final BadgeDraft _self;
  final $Res Function(BadgeDraft) _then;

/// Create a copy of BadgeDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? name = null,Object? description = null,Object? icon = null,Object? tier = null,Object? criteria = freezed,Object? threshold = null,Object? isActive = null,}) {
  return _then(BadgeDraft(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as BadgeTier,criteria: freezed == criteria ? _self.criteria : criteria // ignore: cast_nullable_to_non_nullable
as BadgeCriteriaType?,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of BadgeDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get name {
  
  return $LocalizedTextCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of BadgeDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}


/// Adds pattern-matching-related methods to [BadgeDraft].
extension BadgeDraftPatterns on BadgeDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BadgeDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BadgeDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BadgeDraft value)  $default,){
final _that = this;
switch (_that) {
case _BadgeDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BadgeDraft value)?  $default,){
final _that = this;
switch (_that) {
case _BadgeDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String slug,  LocalizedText name,  LocalizedText description,  String icon,  BadgeTier tier,  BadgeCriteriaType? criteria,  int threshold,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BadgeDraft() when $default != null:
return $default(_that.slug,_that.name,_that.description,_that.icon,_that.tier,_that.criteria,_that.threshold,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String slug,  LocalizedText name,  LocalizedText description,  String icon,  BadgeTier tier,  BadgeCriteriaType? criteria,  int threshold,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _BadgeDraft():
return $default(_that.slug,_that.name,_that.description,_that.icon,_that.tier,_that.criteria,_that.threshold,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String slug,  LocalizedText name,  LocalizedText description,  String icon,  BadgeTier tier,  BadgeCriteriaType? criteria,  int threshold,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _BadgeDraft() when $default != null:
return $default(_that.slug,_that.name,_that.description,_that.icon,_that.tier,_that.criteria,_that.threshold,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc


class _BadgeDraft extends BadgeDraft {
  const _BadgeDraft({this.slug = '', this.name = const LocalizedText(), this.description = const LocalizedText(), this.icon = '', this.tier = BadgeTier.bronze, this.criteria = BadgeCriteriaType.streak, this.threshold = 1, this.isActive = true}): super._();
  

@override@JsonKey() final  String slug;
@override@JsonKey() final  LocalizedText name;
@override@JsonKey() final  LocalizedText description;
@override@JsonKey() final  String icon;
@override@JsonKey() final  BadgeTier tier;
/// `null` for one that this version does not know.
@override@JsonKey() final  BadgeCriteriaType? criteria;
@override@JsonKey() final  int threshold;
@override@JsonKey() final  bool isActive;

/// Create a copy of BadgeDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BadgeDraftCopyWith<_BadgeDraft> get copyWith => __$BadgeDraftCopyWithImpl<_BadgeDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BadgeDraft&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.criteria, criteria) || other.criteria == criteria)&&(identical(other.threshold, threshold) || other.threshold == threshold)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode {
    return Object.hash(runtimeType,slug,name,description,icon,tier,criteria,threshold,isActive);
}

@override
String toString() {
    return 'BadgeDraft(slug: $slug, name: $name, description: $description, icon: $icon, tier: $tier, criteria: $criteria, threshold: $threshold, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$BadgeDraftCopyWith<$Res> implements $BadgeDraftCopyWith<$Res> {
  factory _$BadgeDraftCopyWith(_BadgeDraft value, $Res Function(_BadgeDraft) _then) = __$BadgeDraftCopyWithImpl;
@override @useResult
$Res call({
 String slug, LocalizedText name, LocalizedText description, String icon, BadgeTier tier, BadgeCriteriaType? criteria, int threshold, bool isActive
});


@override $LocalizedTextCopyWith<$Res> get name;@override $LocalizedTextCopyWith<$Res> get description;

}
/// @nodoc
class __$BadgeDraftCopyWithImpl<$Res>
    implements _$BadgeDraftCopyWith<$Res> {
  __$BadgeDraftCopyWithImpl(this._self, this._then);

  final _BadgeDraft _self;
  final $Res Function(_BadgeDraft) _then;

/// Create a copy of BadgeDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? name = null,Object? description = null,Object? icon = null,Object? tier = null,Object? criteria = freezed,Object? threshold = null,Object? isActive = null,}) {
  return _then(_BadgeDraft(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as BadgeTier,criteria: freezed == criteria ? _self.criteria : criteria // ignore: cast_nullable_to_non_nullable
as BadgeCriteriaType?,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of BadgeDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get name {
  
  return $LocalizedTextCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of BadgeDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}

// dart format on
