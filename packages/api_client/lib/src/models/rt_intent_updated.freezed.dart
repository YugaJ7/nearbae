// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_intent_updated.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtIntentUpdated {


/// Create a copy of RtIntentUpdated
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtIntentUpdatedCopyWith<RtIntentUpdated> get copyWith => _$RtIntentUpdatedCopyWithImpl<RtIntentUpdated>(this as RtIntentUpdated, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtIntentUpdated;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtIntentUpdated&&(identical(other.op, _this.op) || other.op == _this.op)&&(identical(other.intentId, _this.intentId) || other.intentId == _this.intentId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.minutesLeft, _this.minutesLeft) || other.minutesLeft == _this.minutesLeft)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtIntentUpdated;
  return Object.hash(runtimeType,_this.op,_this.intentId,_this.status,_this.expiresAt,_this.groupId,_this.minutesLeft,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtIntentUpdated;
  return 'RtIntentUpdated(op: ${_this.op}, intentId: ${_this.intentId}, status: ${_this.status}, expiresAt: ${_this.expiresAt}, groupId: ${_this.groupId}, minutesLeft: ${_this.minutesLeft}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtIntentUpdatedCopyWith<$Res>  {
  factory $RtIntentUpdatedCopyWith(RtIntentUpdated value, $Res Function(RtIntentUpdated) _then) = _$RtIntentUpdatedCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: RtIntentUpdated._read_op, toJson: RtIntentUpdated._write_op) RtIntentUpdatedOp op,@JsonKey(required: true, fromJson: RtIntentUpdated._read_intentId, toJson: RtIntentUpdated._write_intentId) ObjectId intentId,@JsonKey(required: true, disallowNullValue: true, fromJson: RtIntentUpdated._read_status, toJson: RtIntentUpdated._write_status) IntentStatus status,@JsonKey(required: true, disallowNullValue: true, fromJson: RtIntentUpdated._read_expiresAt, toJson: RtIntentUpdated._write_expiresAt) DateTime expiresAt,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: RtIntentUpdated._read_groupId, toJson: RtIntentUpdated._write_groupId) ObjectId? groupId,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: RtIntentUpdated._read_minutesLeft, toJson: RtIntentUpdated._write_minutesLeft) int? minutesLeft,@JsonKey(readValue: RtIntentUpdated._extras, fromJson: RtIntentUpdated._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get intentId;$ObjectIdCopyWith<$Res>? get groupId;

}
/// @nodoc
class _$RtIntentUpdatedCopyWithImpl<$Res>
    implements $RtIntentUpdatedCopyWith<$Res> {
  _$RtIntentUpdatedCopyWithImpl(this._self, this._then);

  final RtIntentUpdated _self;
  final $Res Function(RtIntentUpdated) _then;

/// Create a copy of RtIntentUpdated
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? op = null,Object? intentId = null,Object? status = null,Object? expiresAt = null,Object? groupId = freezed,Object? minutesLeft = freezed,Object? additionalProperties = null,}) {
  return _then(RtIntentUpdated(
op: null == op ? _self.op : op // ignore: cast_nullable_to_non_nullable
as RtIntentUpdatedOp,intentId: null == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as ObjectId,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IntentStatus,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,minutesLeft: freezed == minutesLeft ? _self.minutesLeft : minutesLeft // ignore: cast_nullable_to_non_nullable
as int?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtIntentUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get intentId {
  
  return $ObjectIdCopyWith<$Res>(_self.intentId, (value) {
    return _then(_self.copyWith(intentId: value));
  });
}/// Create a copy of RtIntentUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get groupId {
    if (_self.groupId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.groupId!, (value) {
    return _then(_self.copyWith(groupId: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtIntentUpdated].
extension RtIntentUpdatedPatterns on RtIntentUpdated {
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
