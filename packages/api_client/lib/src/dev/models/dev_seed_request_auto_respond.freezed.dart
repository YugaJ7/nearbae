// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dev_seed_request_auto_respond.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DevSeedRequestAutoRespond {


/// Create a copy of DevSeedRequestAutoRespond
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevSeedRequestAutoRespondCopyWith<DevSeedRequestAutoRespond> get copyWith => _$DevSeedRequestAutoRespondCopyWithImpl<DevSeedRequestAutoRespond>(this as DevSeedRequestAutoRespond, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DevSeedRequestAutoRespond;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevSeedRequestAutoRespond&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.minDelayS, _this.minDelayS) || other.minDelayS == _this.minDelayS)&&(identical(other.maxDelayS, _this.maxDelayS) || other.maxDelayS == _this.maxDelayS)&&(identical(other.acceptRatio, _this.acceptRatio) || other.acceptRatio == _this.acceptRatio));
}


@override
int get hashCode {
  final _this = this as DevSeedRequestAutoRespond;
  return Object.hash(runtimeType,_this.enabled,_this.minDelayS,_this.maxDelayS,_this.acceptRatio);
}

@override
String toString() {
  final _this = this as DevSeedRequestAutoRespond;
  return 'DevSeedRequestAutoRespond(enabled: ${_this.enabled}, minDelayS: ${_this.minDelayS}, maxDelayS: ${_this.maxDelayS}, acceptRatio: ${_this.acceptRatio})';
}


}

/// @nodoc
abstract mixin class $DevSeedRequestAutoRespondCopyWith<$Res>  {
  factory $DevSeedRequestAutoRespondCopyWith(DevSeedRequestAutoRespond value, $Res Function(DevSeedRequestAutoRespond) _then) = _$DevSeedRequestAutoRespondCopyWithImpl;
@useResult
$Res call({
@JsonKey(disallowNullValue: true, readValue: DevSeedRequestAutoRespond._presentValue, fromJson: DevSeedRequestAutoRespond._read_enabled, toJson: DevSeedRequestAutoRespond._write_enabled) bool enabled,@JsonKey(disallowNullValue: true, readValue: DevSeedRequestAutoRespond._presentValue, fromJson: DevSeedRequestAutoRespond._read_minDelayS, toJson: DevSeedRequestAutoRespond._write_minDelayS) int minDelayS,@JsonKey(disallowNullValue: true, readValue: DevSeedRequestAutoRespond._presentValue, fromJson: DevSeedRequestAutoRespond._read_maxDelayS, toJson: DevSeedRequestAutoRespond._write_maxDelayS) int maxDelayS,@JsonKey(disallowNullValue: true, readValue: DevSeedRequestAutoRespond._presentValue, fromJson: DevSeedRequestAutoRespond._read_acceptRatio, toJson: DevSeedRequestAutoRespond._write_acceptRatio) num acceptRatio
});




}
/// @nodoc
class _$DevSeedRequestAutoRespondCopyWithImpl<$Res>
    implements $DevSeedRequestAutoRespondCopyWith<$Res> {
  _$DevSeedRequestAutoRespondCopyWithImpl(this._self, this._then);

  final DevSeedRequestAutoRespond _self;
  final $Res Function(DevSeedRequestAutoRespond) _then;

/// Create a copy of DevSeedRequestAutoRespond
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? minDelayS = null,Object? maxDelayS = null,Object? acceptRatio = null,}) {
  return _then(DevSeedRequestAutoRespond(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,minDelayS: null == minDelayS ? _self.minDelayS : minDelayS // ignore: cast_nullable_to_non_nullable
as int,maxDelayS: null == maxDelayS ? _self.maxDelayS : maxDelayS // ignore: cast_nullable_to_non_nullable
as int,acceptRatio: null == acceptRatio ? _self.acceptRatio : acceptRatio // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [DevSeedRequestAutoRespond].
extension DevSeedRequestAutoRespondPatterns on DevSeedRequestAutoRespond {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

// dart format on
