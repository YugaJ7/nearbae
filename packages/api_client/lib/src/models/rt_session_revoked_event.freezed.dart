// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_session_revoked_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtSessionRevokedEvent {


/// Create a copy of RtSessionRevokedEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtSessionRevokedEventCopyWith<RtSessionRevokedEvent> get copyWith => _$RtSessionRevokedEventCopyWithImpl<RtSessionRevokedEvent>(this as RtSessionRevokedEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtSessionRevokedEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtSessionRevokedEvent&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.v, _this.v) || other.v == _this.v)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt)&&(identical(other.data, _this.data) || other.data == _this.data)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtSessionRevokedEvent;
  return Object.hash(runtimeType,_this.eventId,_this.v,_this.sentAt,_this.data,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtSessionRevokedEvent;
  return 'RtSessionRevokedEvent(eventId: ${_this.eventId}, v: ${_this.v}, sentAt: ${_this.sentAt}, data: ${_this.data}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtSessionRevokedEventCopyWith<$Res>  {
  factory $RtSessionRevokedEventCopyWith(RtSessionRevokedEvent value, $Res Function(RtSessionRevokedEvent) _then) = _$RtSessionRevokedEventCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String eventId,@JsonKey(required: true, disallowNullValue: true, fromJson: RtSessionRevokedEvent._read_v, toJson: RtSessionRevokedEvent._write_v) RtEnvelopeV v,@JsonKey(required: true, disallowNullValue: true, fromJson: RtSessionRevokedEvent._read_sentAt, toJson: RtSessionRevokedEvent._write_sentAt) DateTime sentAt,@JsonKey(required: true, disallowNullValue: true) RtSessionRevoked data,@JsonKey(readValue: RtSessionRevokedEvent._extras, fromJson: RtSessionRevokedEvent._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$RtSessionRevokedCopyWith<$Res> get data;

}
/// @nodoc
class _$RtSessionRevokedEventCopyWithImpl<$Res>
    implements $RtSessionRevokedEventCopyWith<$Res> {
  _$RtSessionRevokedEventCopyWithImpl(this._self, this._then);

  final RtSessionRevokedEvent _self;
  final $Res Function(RtSessionRevokedEvent) _then;

/// Create a copy of RtSessionRevokedEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? v = null,Object? sentAt = null,Object? data = null,Object? additionalProperties = null,}) {
  return _then(RtSessionRevokedEvent(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,v: null == v ? _self.v : v // ignore: cast_nullable_to_non_nullable
as RtEnvelopeV,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as RtSessionRevoked,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtSessionRevokedEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RtSessionRevokedCopyWith<$Res> get data {
  
  return $RtSessionRevokedCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtSessionRevokedEvent].
extension RtSessionRevokedEventPatterns on RtSessionRevokedEvent {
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
