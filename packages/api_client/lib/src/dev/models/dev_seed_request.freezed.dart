// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dev_seed_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DevSeedRequest {


/// Create a copy of DevSeedRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevSeedRequestCopyWith<DevSeedRequest> get copyWith => _$DevSeedRequestCopyWithImpl<DevSeedRequest>(this as DevSeedRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DevSeedRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevSeedRequest&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.radiusM, _this.radiusM) || other.radiusM == _this.radiusM)&&const DeepCollectionEquality().equals(other.platforms, _this.platforms)&&(identical(other.autoRespond, _this.autoRespond) || other.autoRespond == _this.autoRespond));
}


@override
int get hashCode {
  final _this = this as DevSeedRequest;
  return Object.hash(runtimeType,_this.lat,_this.lng,_this.count,_this.radiusM,const DeepCollectionEquality().hash(_this.platforms),_this.autoRespond);
}

@override
String toString() {
  final _this = this as DevSeedRequest;
  return 'DevSeedRequest(lat: ${_this.lat}, lng: ${_this.lng}, count: ${_this.count}, radiusM: ${_this.radiusM}, platforms: ${_this.platforms}, autoRespond: ${_this.autoRespond})';
}


}

/// @nodoc
abstract mixin class $DevSeedRequestCopyWith<$Res>  {
  factory $DevSeedRequestCopyWith(DevSeedRequest value, $Res Function(DevSeedRequest) _then) = _$DevSeedRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) num lat,@JsonKey(required: true, disallowNullValue: true) num lng,@JsonKey(required: true, disallowNullValue: true, fromJson: DevSeedRequest._read_count, toJson: DevSeedRequest._write_count) int count,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: DevSeedRequest._read_radiusM, toJson: DevSeedRequest._write_radiusM) RadiusM? radiusM,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: DevSeedRequest._read_platforms, toJson: DevSeedRequest._write_platforms) List<Platform>? platforms,@JsonKey(disallowNullValue: true, includeIfNull: false) DevSeedRequestAutoRespond? autoRespond
});


$DevSeedRequestAutoRespondCopyWith<$Res>? get autoRespond;

}
/// @nodoc
class _$DevSeedRequestCopyWithImpl<$Res>
    implements $DevSeedRequestCopyWith<$Res> {
  _$DevSeedRequestCopyWithImpl(this._self, this._then);

  final DevSeedRequest _self;
  final $Res Function(DevSeedRequest) _then;

/// Create a copy of DevSeedRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lng = null,Object? count = null,Object? radiusM = freezed,Object? platforms = freezed,Object? autoRespond = freezed,}) {
  return _then(DevSeedRequest(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as num,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as num,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,radiusM: freezed == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM?,platforms: freezed == platforms ? _self.platforms : platforms // ignore: cast_nullable_to_non_nullable
as List<Platform>?,autoRespond: freezed == autoRespond ? _self.autoRespond : autoRespond // ignore: cast_nullable_to_non_nullable
as DevSeedRequestAutoRespond?,
  ));
}
/// Create a copy of DevSeedRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DevSeedRequestAutoRespondCopyWith<$Res>? get autoRespond {
    if (_self.autoRespond == null) {
    return null;
  }

  return $DevSeedRequestAutoRespondCopyWith<$Res>(_self.autoRespond!, (value) {
    return _then(_self.copyWith(autoRespond: value));
  });
}
}


/// Adds pattern-matching-related methods to [DevSeedRequest].
extension DevSeedRequestPatterns on DevSeedRequest {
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
