// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_nearby_changed.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtNearbyChanged {


/// Create a copy of RtNearbyChanged
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtNearbyChangedCopyWith<RtNearbyChanged> get copyWith => _$RtNearbyChangedCopyWithImpl<RtNearbyChanged>(this as RtNearbyChanged, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtNearbyChanged;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtNearbyChanged&&(identical(other.op, _this.op) || other.op == _this.op)&&(identical(other.intentId, _this.intentId) || other.intentId == _this.intentId)&&(identical(other.person, _this.person) || other.person == _this.person)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtNearbyChanged;
  return Object.hash(runtimeType,_this.op,_this.intentId,_this.person,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtNearbyChanged;
  return 'RtNearbyChanged(op: ${_this.op}, intentId: ${_this.intentId}, person: ${_this.person}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtNearbyChangedCopyWith<$Res>  {
  factory $RtNearbyChangedCopyWith(RtNearbyChanged value, $Res Function(RtNearbyChanged) _then) = _$RtNearbyChangedCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: RtNearbyChanged._read_op, toJson: RtNearbyChanged._write_op) RtNearbyOp op,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: RtNearbyChanged._read_intentId, toJson: RtNearbyChanged._write_intentId) ObjectId? intentId,@JsonKey(disallowNullValue: true, includeIfNull: false) NearbyPerson? person,@JsonKey(readValue: RtNearbyChanged._extras, fromJson: RtNearbyChanged._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res>? get intentId;$NearbyPersonCopyWith<$Res>? get person;

}
/// @nodoc
class _$RtNearbyChangedCopyWithImpl<$Res>
    implements $RtNearbyChangedCopyWith<$Res> {
  _$RtNearbyChangedCopyWithImpl(this._self, this._then);

  final RtNearbyChanged _self;
  final $Res Function(RtNearbyChanged) _then;

/// Create a copy of RtNearbyChanged
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? op = null,Object? intentId = freezed,Object? person = freezed,Object? additionalProperties = null,}) {
  return _then(RtNearbyChanged(
op: null == op ? _self.op : op // ignore: cast_nullable_to_non_nullable
as RtNearbyOp,intentId: freezed == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as ObjectId?,person: freezed == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as NearbyPerson?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtNearbyChanged
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get intentId {
    if (_self.intentId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.intentId!, (value) {
    return _then(_self.copyWith(intentId: value));
  });
}/// Create a copy of RtNearbyChanged
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NearbyPersonCopyWith<$Res>? get person {
    if (_self.person == null) {
    return null;
  }

  return $NearbyPersonCopyWith<$Res>(_self.person!, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtNearbyChanged].
extension RtNearbyChangedPatterns on RtNearbyChanged {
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
