// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plugin_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PluginSource {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PluginSource);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PluginSource()';
}


}

/// @nodoc
class $PluginSourceCopyWith<$Res>  {
$PluginSourceCopyWith(PluginSource _, $Res Function(PluginSource) __);
}


/// Adds pattern-matching-related methods to [PluginSource].
extension PluginSourcePatterns on PluginSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PluginSource_FS value)?  fs,TResult Function( PluginSource_Bundle value)?  bundle,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PluginSource_FS() when fs != null:
return fs(_that);case PluginSource_Bundle() when bundle != null:
return bundle(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PluginSource_FS value)  fs,required TResult Function( PluginSource_Bundle value)  bundle,}){
final _that = this;
switch (_that) {
case PluginSource_FS():
return fs(_that);case PluginSource_Bundle():
return bundle(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PluginSource_FS value)?  fs,TResult? Function( PluginSource_Bundle value)?  bundle,}){
final _that = this;
switch (_that) {
case PluginSource_FS() when fs != null:
return fs(_that);case PluginSource_Bundle() when bundle != null:
return bundle(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( FileSystemEntity position)?  fs,TResult Function( String key)?  bundle,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PluginSource_FS() when fs != null:
return fs(_that.position);case PluginSource_Bundle() when bundle != null:
return bundle(_that.key);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( FileSystemEntity position)  fs,required TResult Function( String key)  bundle,}) {final _that = this;
switch (_that) {
case PluginSource_FS():
return fs(_that.position);case PluginSource_Bundle():
return bundle(_that.key);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( FileSystemEntity position)?  fs,TResult? Function( String key)?  bundle,}) {final _that = this;
switch (_that) {
case PluginSource_FS() when fs != null:
return fs(_that.position);case PluginSource_Bundle() when bundle != null:
return bundle(_that.key);case _:
  return null;

}
}

}


/// @nodoc


class PluginSource_Bundle implements PluginSource {
  const PluginSource_Bundle(this.key);
  

 final  String key;

/// Create a copy of PluginSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PluginSource_BundleCopyWith<PluginSource_Bundle> get copyWith => _$PluginSource_BundleCopyWithImpl<PluginSource_Bundle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PluginSource_Bundle&&(identical(other.key, key) || other.key == key));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key);
}

@override
String toString() {
    return 'PluginSource.bundle(key: $key)';
}


}

/// @nodoc
abstract mixin class $PluginSource_BundleCopyWith<$Res> implements $PluginSourceCopyWith<$Res> {
  factory $PluginSource_BundleCopyWith(PluginSource_Bundle value, $Res Function(PluginSource_Bundle) _then) = _$PluginSource_BundleCopyWithImpl;
@useResult
$Res call({
 String key
});




}
/// @nodoc
class _$PluginSource_BundleCopyWithImpl<$Res>
    implements $PluginSource_BundleCopyWith<$Res> {
  _$PluginSource_BundleCopyWithImpl(this._self, this._then);

  final PluginSource_Bundle _self;
  final $Res Function(PluginSource_Bundle) _then;

/// Create a copy of PluginSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,}) {
  return _then(PluginSource_Bundle(
null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
