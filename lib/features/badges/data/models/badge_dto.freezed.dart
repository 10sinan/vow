// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'badge_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LocalizedTextDto {

 String get tr; String get en;
/// Create a copy of LocalizedTextDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<LocalizedTextDto> get copyWith => _$LocalizedTextDtoCopyWithImpl<LocalizedTextDto>(this as LocalizedTextDto, _$identity);

  /// Serializes this LocalizedTextDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LocalizedTextDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LocalizedTextDto&&(identical(other.tr, _this.tr) || other.tr == _this.tr)&&(identical(other.en, _this.en) || other.en == _this.en));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LocalizedTextDto;
  return Object.hash(runtimeType,_this.tr,_this.en);
}

@override
String toString() {
  final _this = this as LocalizedTextDto;
  return 'LocalizedTextDto(tr: ${_this.tr}, en: ${_this.en})';
}


}

/// @nodoc
abstract mixin class $LocalizedTextDtoCopyWith<$Res>  {
  factory $LocalizedTextDtoCopyWith(LocalizedTextDto value, $Res Function(LocalizedTextDto) _then) = _$LocalizedTextDtoCopyWithImpl;
@useResult
$Res call({
 String tr, String en
});




}
/// @nodoc
class _$LocalizedTextDtoCopyWithImpl<$Res>
    implements $LocalizedTextDtoCopyWith<$Res> {
  _$LocalizedTextDtoCopyWithImpl(this._self, this._then);

  final LocalizedTextDto _self;
  final $Res Function(LocalizedTextDto) _then;

/// Create a copy of LocalizedTextDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tr = null,Object? en = null,}) {
  return _then(LocalizedTextDto(
tr: null == tr ? _self.tr : tr // ignore: cast_nullable_to_non_nullable
as String,en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LocalizedTextDto].
extension LocalizedTextDtoPatterns on LocalizedTextDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LocalizedTextDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LocalizedTextDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LocalizedTextDto value)  $default,){
final _that = this;
switch (_that) {
case _LocalizedTextDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LocalizedTextDto value)?  $default,){
final _that = this;
switch (_that) {
case _LocalizedTextDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tr,  String en)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LocalizedTextDto() when $default != null:
return $default(_that.tr,_that.en);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tr,  String en)  $default,) {final _that = this;
switch (_that) {
case _LocalizedTextDto():
return $default(_that.tr,_that.en);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tr,  String en)?  $default,) {final _that = this;
switch (_that) {
case _LocalizedTextDto() when $default != null:
return $default(_that.tr,_that.en);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LocalizedTextDto extends LocalizedTextDto {
  const _LocalizedTextDto({this.tr = '', this.en = ''}): super._();
  factory _LocalizedTextDto.fromJson(Map<String, dynamic> json) => _$LocalizedTextDtoFromJson(json);

@override@JsonKey() final  String tr;
@override@JsonKey() final  String en;

/// Create a copy of LocalizedTextDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocalizedTextDtoCopyWith<_LocalizedTextDto> get copyWith => __$LocalizedTextDtoCopyWithImpl<_LocalizedTextDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LocalizedTextDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocalizedTextDto&&(identical(other.tr, tr) || other.tr == tr)&&(identical(other.en, en) || other.en == en));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tr,en);
}

@override
String toString() {
    return 'LocalizedTextDto(tr: $tr, en: $en)';
}


}

/// @nodoc
abstract mixin class _$LocalizedTextDtoCopyWith<$Res> implements $LocalizedTextDtoCopyWith<$Res> {
  factory _$LocalizedTextDtoCopyWith(_LocalizedTextDto value, $Res Function(_LocalizedTextDto) _then) = __$LocalizedTextDtoCopyWithImpl;
@override @useResult
$Res call({
 String tr, String en
});




}
/// @nodoc
class __$LocalizedTextDtoCopyWithImpl<$Res>
    implements _$LocalizedTextDtoCopyWith<$Res> {
  __$LocalizedTextDtoCopyWithImpl(this._self, this._then);

  final _LocalizedTextDto _self;
  final $Res Function(_LocalizedTextDto) _then;

/// Create a copy of LocalizedTextDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tr = null,Object? en = null,}) {
  return _then(_LocalizedTextDto(
tr: null == tr ? _self.tr : tr // ignore: cast_nullable_to_non_nullable
as String,en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BadgeDto {

 String get id; LocalizedTextDto get name; LocalizedTextDto get description; String get icon; String? get tier;
/// Create a copy of BadgeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BadgeDtoCopyWith<BadgeDto> get copyWith => _$BadgeDtoCopyWithImpl<BadgeDto>(this as BadgeDto, _$identity);

  /// Serializes this BadgeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BadgeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BadgeDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.tier, _this.tier) || other.tier == _this.tier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BadgeDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.icon,_this.tier);
}

@override
String toString() {
  final _this = this as BadgeDto;
  return 'BadgeDto(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, icon: ${_this.icon}, tier: ${_this.tier})';
}


}

/// @nodoc
abstract mixin class $BadgeDtoCopyWith<$Res>  {
  factory $BadgeDtoCopyWith(BadgeDto value, $Res Function(BadgeDto) _then) = _$BadgeDtoCopyWithImpl;
@useResult
$Res call({
 String id, LocalizedTextDto name, LocalizedTextDto description, String icon, String? tier
});


$LocalizedTextDtoCopyWith<$Res> get name;$LocalizedTextDtoCopyWith<$Res> get description;

}
/// @nodoc
class _$BadgeDtoCopyWithImpl<$Res>
    implements $BadgeDtoCopyWith<$Res> {
  _$BadgeDtoCopyWithImpl(this._self, this._then);

  final BadgeDto _self;
  final $Res Function(BadgeDto) _then;

/// Create a copy of BadgeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? icon = null,Object? tier = freezed,}) {
  return _then(BadgeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of BadgeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get name {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of BadgeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get description {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}


/// Adds pattern-matching-related methods to [BadgeDto].
extension BadgeDtoPatterns on BadgeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BadgeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BadgeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BadgeDto value)  $default,){
final _that = this;
switch (_that) {
case _BadgeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BadgeDto value)?  $default,){
final _that = this;
switch (_that) {
case _BadgeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LocalizedTextDto name,  LocalizedTextDto description,  String icon,  String? tier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BadgeDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.icon,_that.tier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LocalizedTextDto name,  LocalizedTextDto description,  String icon,  String? tier)  $default,) {final _that = this;
switch (_that) {
case _BadgeDto():
return $default(_that.id,_that.name,_that.description,_that.icon,_that.tier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LocalizedTextDto name,  LocalizedTextDto description,  String icon,  String? tier)?  $default,) {final _that = this;
switch (_that) {
case _BadgeDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.icon,_that.tier);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BadgeDto extends BadgeDto {
  const _BadgeDto({required this.id, this.name = const LocalizedTextDto(), this.description = const LocalizedTextDto(), this.icon = '', this.tier}): super._();
  factory _BadgeDto.fromJson(Map<String, dynamic> json) => _$BadgeDtoFromJson(json);

@override final  String id;
@override@JsonKey() final  LocalizedTextDto name;
@override@JsonKey() final  LocalizedTextDto description;
@override@JsonKey() final  String icon;
@override final  String? tier;

/// Create a copy of BadgeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BadgeDtoCopyWith<_BadgeDto> get copyWith => __$BadgeDtoCopyWithImpl<_BadgeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BadgeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BadgeDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.tier, tier) || other.tier == tier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,icon,tier);
}

@override
String toString() {
    return 'BadgeDto(id: $id, name: $name, description: $description, icon: $icon, tier: $tier)';
}


}

/// @nodoc
abstract mixin class _$BadgeDtoCopyWith<$Res> implements $BadgeDtoCopyWith<$Res> {
  factory _$BadgeDtoCopyWith(_BadgeDto value, $Res Function(_BadgeDto) _then) = __$BadgeDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, LocalizedTextDto name, LocalizedTextDto description, String icon, String? tier
});


@override $LocalizedTextDtoCopyWith<$Res> get name;@override $LocalizedTextDtoCopyWith<$Res> get description;

}
/// @nodoc
class __$BadgeDtoCopyWithImpl<$Res>
    implements _$BadgeDtoCopyWith<$Res> {
  __$BadgeDtoCopyWithImpl(this._self, this._then);

  final _BadgeDto _self;
  final $Res Function(_BadgeDto) _then;

/// Create a copy of BadgeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? icon = null,Object? tier = freezed,}) {
  return _then(_BadgeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedTextDto,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of BadgeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get name {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of BadgeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextDtoCopyWith<$Res> get description {
  
  return $LocalizedTextDtoCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}

// dart format on
