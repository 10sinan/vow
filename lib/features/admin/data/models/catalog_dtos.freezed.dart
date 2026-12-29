// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CategoryRecordDto {

 String get id; LocalizedTextDto get name; String get icon; String get color; int get order; bool get isActive;
/// Create a copy of CategoryRecordDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryRecordDtoCopyWith<CategoryRecordDto> get copyWith => _$CategoryRecordDtoCopyWithImpl<CategoryRecordDto>(this as CategoryRecordDto, _$identity);

  /// Serializes this CategoryRecordDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CategoryRecordDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryRecordDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CategoryRecordDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon,_this.color,_this.order,_this.isActive);
}

@override
String toString() {
  final _this = this as CategoryRecordDto;
  return 'CategoryRecordDto(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon}, color: ${_this.color}, order: ${_this.order}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $CategoryRecordDtoCopyWith<$Res>  {
  factory $CategoryRecordDtoCopyWith(CategoryRecordDto value, $Res Function(CategoryRecordDto) _then) = _$CategoryRecordDtoCopyWithImpl;
@useResult
$Res call({
 String id, LocalizedTextDto name, String icon, String color, int order, bool isActive
});


$LocalizedTextDtoCopyWith<$Res> get name;

}
/// @nodoc
class _$CategoryRecordDtoCopyWithImpl<$Res>
    implements $CategoryRecordDtoCopyWith<$Res> {
  _$CategoryRecordDtoCopyWithImpl(this._self, this._then);

  final CategoryRecordDto _self;
  final $Res Function(CategoryRecordDto) _then;

/// Create a copy of CategoryRecordDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? color = null,Object? order = null,Object? isActive = null,}) {
  return _then(CategoryRecordDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CategoryRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get name {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}


/// Adds pattern-matching-related methods to [CategoryRecordDto].
extension CategoryRecordDtoPatterns on CategoryRecordDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryRecordDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryRecordDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryRecordDto value)  $default,){
final _that = this;
switch (_that) {
case _CategoryRecordDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryRecordDto value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryRecordDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LocalizedTextDto name,  String icon,  String color,  int order,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryRecordDto() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.color,_that.order,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LocalizedTextDto name,  String icon,  String color,  int order,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _CategoryRecordDto():
return $default(_that.id,_that.name,_that.icon,_that.color,_that.order,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LocalizedTextDto name,  String icon,  String color,  int order,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _CategoryRecordDto() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.color,_that.order,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CategoryRecordDto extends CategoryRecordDto {
  const _CategoryRecordDto({required this.id, this.name = const LocalizedTextDto(), this.icon = '', this.color = '', this.order = 0, this.isActive = false}): super._();
  factory _CategoryRecordDto.fromJson(Map<String, dynamic> json) => _$CategoryRecordDtoFromJson(json);

@override final  String id;
@override@JsonKey() final  LocalizedTextDto name;
@override@JsonKey() final  String icon;
@override@JsonKey() final  String color;
@override@JsonKey() final  int order;
@override@JsonKey() final  bool isActive;

/// Create a copy of CategoryRecordDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryRecordDtoCopyWith<_CategoryRecordDto> get copyWith => __$CategoryRecordDtoCopyWithImpl<_CategoryRecordDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryRecordDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryRecordDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.order, order) || other.order == order)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon,color,order,isActive);
}

@override
String toString() {
    return 'CategoryRecordDto(id: $id, name: $name, icon: $icon, color: $color, order: $order, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$CategoryRecordDtoCopyWith<$Res> implements $CategoryRecordDtoCopyWith<$Res> {
  factory _$CategoryRecordDtoCopyWith(_CategoryRecordDto value, $Res Function(_CategoryRecordDto) _then) = __$CategoryRecordDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, LocalizedTextDto name, String icon, String color, int order, bool isActive
});


@override $LocalizedTextDtoCopyWith<$Res> get name;

}
/// @nodoc
class __$CategoryRecordDtoCopyWithImpl<$Res>
    implements _$CategoryRecordDtoCopyWith<$Res> {
  __$CategoryRecordDtoCopyWithImpl(this._self, this._then);

  final _CategoryRecordDto _self;
  final $Res Function(_CategoryRecordDto) _then;

/// Create a copy of CategoryRecordDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? color = null,Object? order = null,Object? isActive = null,}) {
  return _then(_CategoryRecordDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CategoryRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get name {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}


/// @nodoc
mixin _$BadgeRecordDto {

 String get id; LocalizedTextDto get name; LocalizedTextDto get description; String get icon; String? get tier; CriteriaDto get criteria; bool get isActive;
/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BadgeRecordDtoCopyWith<BadgeRecordDto> get copyWith => _$BadgeRecordDtoCopyWithImpl<BadgeRecordDto>(this as BadgeRecordDto, _$identity);

  /// Serializes this BadgeRecordDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BadgeRecordDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BadgeRecordDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.criteria, _this.criteria) || other.criteria == _this.criteria)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BadgeRecordDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.icon,_this.tier,_this.criteria,_this.isActive);
}

@override
String toString() {
  final _this = this as BadgeRecordDto;
  return 'BadgeRecordDto(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, icon: ${_this.icon}, tier: ${_this.tier}, criteria: ${_this.criteria}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $BadgeRecordDtoCopyWith<$Res>  {
  factory $BadgeRecordDtoCopyWith(BadgeRecordDto value, $Res Function(BadgeRecordDto) _then) = _$BadgeRecordDtoCopyWithImpl;
@useResult
$Res call({
 String id, LocalizedTextDto name, LocalizedTextDto description, String icon, String? tier, CriteriaDto criteria, bool isActive
});


$LocalizedTextDtoCopyWith<$Res> get name;$LocalizedTextDtoCopyWith<$Res> get description;$CriteriaDtoCopyWith<$Res> get criteria;

}
/// @nodoc
class _$BadgeRecordDtoCopyWithImpl<$Res>
    implements $BadgeRecordDtoCopyWith<$Res> {
  _$BadgeRecordDtoCopyWithImpl(this._self, this._then);

  final BadgeRecordDto _self;
  final $Res Function(BadgeRecordDto) _then;

/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? icon = null,Object? tier = freezed,Object? criteria = null,Object? isActive = null,}) {
  return _then(BadgeRecordDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,criteria: null == criteria ? _self.criteria : criteria // ignore: cast_nullable_to_non_nullable
as CriteriaDto,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get name {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get description {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CriteriaDtoCopyWith<$Res> get criteria {
  
  return $CriteriaDtoCopyWith<$Res>(_self.criteria, (value) {
    return _then(_self.copyWith(criteria: value));
  });
}
}


/// Adds pattern-matching-related methods to [BadgeRecordDto].
extension BadgeRecordDtoPatterns on BadgeRecordDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BadgeRecordDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BadgeRecordDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BadgeRecordDto value)  $default,){
final _that = this;
switch (_that) {
case _BadgeRecordDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BadgeRecordDto value)?  $default,){
final _that = this;
switch (_that) {
case _BadgeRecordDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LocalizedTextDto name,  LocalizedTextDto description,  String icon,  String? tier,  CriteriaDto criteria,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BadgeRecordDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.icon,_that.tier,_that.criteria,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LocalizedTextDto name,  LocalizedTextDto description,  String icon,  String? tier,  CriteriaDto criteria,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _BadgeRecordDto():
return $default(_that.id,_that.name,_that.description,_that.icon,_that.tier,_that.criteria,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LocalizedTextDto name,  LocalizedTextDto description,  String icon,  String? tier,  CriteriaDto criteria,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _BadgeRecordDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.icon,_that.tier,_that.criteria,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BadgeRecordDto extends BadgeRecordDto {
  const _BadgeRecordDto({required this.id, this.name = const LocalizedTextDto(), this.description = const LocalizedTextDto(), this.icon = '', this.tier, this.criteria = const CriteriaDto(), this.isActive = false}): super._();
  factory _BadgeRecordDto.fromJson(Map<String, dynamic> json) => _$BadgeRecordDtoFromJson(json);

@override final  String id;
@override@JsonKey() final  LocalizedTextDto name;
@override@JsonKey() final  LocalizedTextDto description;
@override@JsonKey() final  String icon;
@override final  String? tier;
@override@JsonKey() final  CriteriaDto criteria;
@override@JsonKey() final  bool isActive;

/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BadgeRecordDtoCopyWith<_BadgeRecordDto> get copyWith => __$BadgeRecordDtoCopyWithImpl<_BadgeRecordDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BadgeRecordDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BadgeRecordDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.criteria, criteria) || other.criteria == criteria)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,icon,tier,criteria,isActive);
}

@override
String toString() {
    return 'BadgeRecordDto(id: $id, name: $name, description: $description, icon: $icon, tier: $tier, criteria: $criteria, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$BadgeRecordDtoCopyWith<$Res> implements $BadgeRecordDtoCopyWith<$Res> {
  factory _$BadgeRecordDtoCopyWith(_BadgeRecordDto value, $Res Function(_BadgeRecordDto) _then) = __$BadgeRecordDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, LocalizedTextDto name, LocalizedTextDto description, String icon, String? tier, CriteriaDto criteria, bool isActive
});


@override $LocalizedTextDtoCopyWith<$Res> get name;@override $LocalizedTextDtoCopyWith<$Res> get description;@override $CriteriaDtoCopyWith<$Res> get criteria;

}
/// @nodoc
class __$BadgeRecordDtoCopyWithImpl<$Res>
    implements _$BadgeRecordDtoCopyWith<$Res> {
  __$BadgeRecordDtoCopyWithImpl(this._self, this._then);

  final _BadgeRecordDto _self;
  final $Res Function(_BadgeRecordDto) _then;

/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? icon = null,Object? tier = freezed,Object? criteria = null,Object? isActive = null,}) {
  return _then(_BadgeRecordDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,criteria: null == criteria ? _self.criteria : criteria // ignore: cast_nullable_to_non_nullable
as CriteriaDto,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get name {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get description {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}/// Create a copy of BadgeRecordDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CriteriaDtoCopyWith<$Res> get criteria {
  
  return $CriteriaDtoCopyWith<$Res>(_self.criteria, (value) {
    return _then(_self.copyWith(criteria: value));
  });
}
}


/// @nodoc
mixin _$CriteriaDto {

 String? get type; int get threshold;
/// Create a copy of CriteriaDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CriteriaDtoCopyWith<CriteriaDto> get copyWith => _$CriteriaDtoCopyWithImpl<CriteriaDto>(this as CriteriaDto, _$identity);

  /// Serializes this CriteriaDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CriteriaDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CriteriaDto&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.threshold, _this.threshold) || other.threshold == _this.threshold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CriteriaDto;
  return Object.hash(runtimeType,_this.type,_this.threshold);
}

@override
String toString() {
  final _this = this as CriteriaDto;
  return 'CriteriaDto(type: ${_this.type}, threshold: ${_this.threshold})';
}


}

/// @nodoc
abstract mixin class $CriteriaDtoCopyWith<$Res>  {
  factory $CriteriaDtoCopyWith(CriteriaDto value, $Res Function(CriteriaDto) _then) = _$CriteriaDtoCopyWithImpl;
@useResult
$Res call({
 String? type, int threshold
});




}
/// @nodoc
class _$CriteriaDtoCopyWithImpl<$Res>
    implements $CriteriaDtoCopyWith<$Res> {
  _$CriteriaDtoCopyWithImpl(this._self, this._then);

  final CriteriaDto _self;
  final $Res Function(CriteriaDto) _then;

/// Create a copy of CriteriaDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = freezed,Object? threshold = null,}) {
  return _then(CriteriaDto(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CriteriaDto].
extension CriteriaDtoPatterns on CriteriaDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CriteriaDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CriteriaDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CriteriaDto value)  $default,){
final _that = this;
switch (_that) {
case _CriteriaDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CriteriaDto value)?  $default,){
final _that = this;
switch (_that) {
case _CriteriaDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? type,  int threshold)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CriteriaDto() when $default != null:
return $default(_that.type,_that.threshold);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? type,  int threshold)  $default,) {final _that = this;
switch (_that) {
case _CriteriaDto():
return $default(_that.type,_that.threshold);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? type,  int threshold)?  $default,) {final _that = this;
switch (_that) {
case _CriteriaDto() when $default != null:
return $default(_that.type,_that.threshold);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CriteriaDto implements CriteriaDto {
  const _CriteriaDto({this.type, this.threshold = 1});
  factory _CriteriaDto.fromJson(Map<String, dynamic> json) => _$CriteriaDtoFromJson(json);

@override final  String? type;
@override@JsonKey() final  int threshold;

/// Create a copy of CriteriaDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CriteriaDtoCopyWith<_CriteriaDto> get copyWith => __$CriteriaDtoCopyWithImpl<_CriteriaDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CriteriaDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CriteriaDto&&(identical(other.type, type) || other.type == type)&&(identical(other.threshold, threshold) || other.threshold == threshold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,threshold);
}

@override
String toString() {
    return 'CriteriaDto(type: $type, threshold: $threshold)';
}


}

/// @nodoc
abstract mixin class _$CriteriaDtoCopyWith<$Res> implements $CriteriaDtoCopyWith<$Res> {
  factory _$CriteriaDtoCopyWith(_CriteriaDto value, $Res Function(_CriteriaDto) _then) = __$CriteriaDtoCopyWithImpl;
@override @useResult
$Res call({
 String? type, int threshold
});




}
/// @nodoc
class __$CriteriaDtoCopyWithImpl<$Res>
    implements _$CriteriaDtoCopyWith<$Res> {
  __$CriteriaDtoCopyWithImpl(this._self, this._then);

  final _CriteriaDto _self;
  final $Res Function(_CriteriaDto) _then;

/// Create a copy of CriteriaDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = freezed,Object? threshold = null,}) {
  return _then(_CriteriaDto(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
