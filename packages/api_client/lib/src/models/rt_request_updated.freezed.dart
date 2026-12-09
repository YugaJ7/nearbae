// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_request_updated.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtRequestUpdated {


/// Create a copy of RtRequestUpdated
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtRequestUpdatedCopyWith<RtRequestUpdated> get copyWith => _$RtRequestUpdatedCopyWithImpl<RtRequestUpdated>(this as RtRequestUpdated, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtRequestUpdated;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtRequestUpdated&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.counterpart, _this.counterpart) || other.counterpart == _this.counterpart)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtRequestUpdated;
  return Object.hash(runtimeType,_this.requestId,_this.status,_this.cancelReason,_this.groupId,_this.counterpart,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtRequestUpdated;
  return 'RtRequestUpdated(requestId: ${_this.requestId}, status: ${_this.status}, cancelReason: ${_this.cancelReason}, groupId: ${_this.groupId}, counterpart: ${_this.counterpart}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtRequestUpdatedCopyWith<$Res>  {
  factory $RtRequestUpdatedCopyWith(RtRequestUpdated value, $Res Function(RtRequestUpdated) _then) = _$RtRequestUpdatedCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: RtRequestUpdated._read_requestId, toJson: RtRequestUpdated._write_requestId) ObjectId requestId,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRequestUpdated._read_status, toJson: RtRequestUpdated._write_status) RtRequestUpdatedStatus status,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: RtRequestUpdated._read_cancelReason, toJson: RtRequestUpdated._write_cancelReason) RequestCancelReason? cancelReason,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: RtRequestUpdated._read_groupId, toJson: RtRequestUpdated._write_groupId) ObjectId? groupId,@JsonKey(required: true, disallowNullValue: true) RtCounterpart counterpart,@JsonKey(readValue: RtRequestUpdated._extras, fromJson: RtRequestUpdated._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get requestId;$ObjectIdCopyWith<$Res>? get groupId;$RtCounterpartCopyWith<$Res> get counterpart;

}
/// @nodoc
class _$RtRequestUpdatedCopyWithImpl<$Res>
    implements $RtRequestUpdatedCopyWith<$Res> {
  _$RtRequestUpdatedCopyWithImpl(this._self, this._then);

  final RtRequestUpdated _self;
  final $Res Function(RtRequestUpdated) _then;

/// Create a copy of RtRequestUpdated
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? status = null,Object? cancelReason = freezed,Object? groupId = freezed,Object? counterpart = null,Object? additionalProperties = null,}) {
  return _then(RtRequestUpdated(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as ObjectId,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RtRequestUpdatedStatus,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as RequestCancelReason?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,counterpart: null == counterpart ? _self.counterpart : counterpart // ignore: cast_nullable_to_non_nullable
as RtCounterpart,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtRequestUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get requestId {
  
  return $ObjectIdCopyWith<$Res>(_self.requestId, (value) {
    return _then(_self.copyWith(requestId: value));
  });
}/// Create a copy of RtRequestUpdated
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
}/// Create a copy of RtRequestUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RtCounterpartCopyWith<$Res> get counterpart {
  
  return $RtCounterpartCopyWith<$Res>(_self.counterpart, (value) {
    return _then(_self.copyWith(counterpart: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtRequestUpdated].
extension RtRequestUpdatedPatterns on RtRequestUpdated {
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
