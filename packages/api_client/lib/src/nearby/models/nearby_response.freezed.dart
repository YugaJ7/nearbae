// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nearby_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NearbyResponse {


/// Create a copy of NearbyResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyResponseCopyWith<NearbyResponse> get copyWith => _$NearbyResponseCopyWithImpl<NearbyResponse>(this as NearbyResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NearbyResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyResponse&&(identical(other.myIntent, _this.myIntent) || other.myIntent == _this.myIntent)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.pendingOutgoing, _this.pendingOutgoing) || other.pendingOutgoing == _this.pendingOutgoing)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as NearbyResponse;
  return Object.hash(runtimeType,_this.myIntent,const DeepCollectionEquality().hash(_this.items),_this.pendingOutgoing,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as NearbyResponse;
  return 'NearbyResponse(myIntent: ${_this.myIntent}, items: ${_this.items}, pendingOutgoing: ${_this.pendingOutgoing}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $NearbyResponseCopyWith<$Res>  {
  factory $NearbyResponseCopyWith(NearbyResponse value, $Res Function(NearbyResponse) _then) = _$NearbyResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) Intent myIntent,@JsonKey(required: true, disallowNullValue: true) List<NearbyPerson> items,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyResponse._read_pendingOutgoing, toJson: NearbyResponse._write_pendingOutgoing) int pendingOutgoing,@JsonKey(readValue: NearbyResponse._extras, fromJson: NearbyResponse._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$IntentCopyWith<$Res> get myIntent;

}
/// @nodoc
class _$NearbyResponseCopyWithImpl<$Res>
    implements $NearbyResponseCopyWith<$Res> {
  _$NearbyResponseCopyWithImpl(this._self, this._then);

  final NearbyResponse _self;
  final $Res Function(NearbyResponse) _then;

/// Create a copy of NearbyResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? myIntent = null,Object? items = null,Object? pendingOutgoing = null,Object? additionalProperties = null,}) {
  return _then(NearbyResponse(
myIntent: null == myIntent ? _self.myIntent : myIntent // ignore: cast_nullable_to_non_nullable
as Intent,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<NearbyPerson>,pendingOutgoing: null == pendingOutgoing ? _self.pendingOutgoing : pendingOutgoing // ignore: cast_nullable_to_non_nullable
as int,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of NearbyResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IntentCopyWith<$Res> get myIntent {
  
  return $IntentCopyWith<$Res>(_self.myIntent, (value) {
    return _then(_self.copyWith(myIntent: value));
  });
}
}


/// Adds pattern-matching-related methods to [NearbyResponse].
extension NearbyResponsePatterns on NearbyResponse {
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
