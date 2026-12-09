// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meeting_point.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MeetingPoint {


/// Create a copy of MeetingPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeetingPointCopyWith<MeetingPoint> get copyWith => _$MeetingPointCopyWithImpl<MeetingPoint>(this as MeetingPoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MeetingPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeetingPoint&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.setBy, _this.setBy) || other.setBy == _this.setBy)&&(identical(other.setAt, _this.setAt) || other.setAt == _this.setAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as MeetingPoint;
  return Object.hash(runtimeType,_this.label,_this.note,_this.setBy,_this.setAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as MeetingPoint;
  return 'MeetingPoint(label: ${_this.label}, note: ${_this.note}, setBy: ${_this.setBy}, setAt: ${_this.setAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $MeetingPointCopyWith<$Res>  {
  factory $MeetingPointCopyWith(MeetingPoint value, $Res Function(MeetingPoint) _then) = _$MeetingPointCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String label,@JsonKey(required: true) String? note,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: MeetingPoint._read_setBy, toJson: MeetingPoint._write_setBy) ObjectId? setBy,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: MeetingPoint._read_setAt, toJson: MeetingPoint._write_setAt) DateTime? setAt,@JsonKey(readValue: MeetingPoint._extras, fromJson: MeetingPoint._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res>? get setBy;

}
/// @nodoc
class _$MeetingPointCopyWithImpl<$Res>
    implements $MeetingPointCopyWith<$Res> {
  _$MeetingPointCopyWithImpl(this._self, this._then);

  final MeetingPoint _self;
  final $Res Function(MeetingPoint) _then;

/// Create a copy of MeetingPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? note = freezed,Object? setBy = freezed,Object? setAt = freezed,Object? additionalProperties = null,}) {
  return _then(MeetingPoint(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,setBy: freezed == setBy ? _self.setBy : setBy // ignore: cast_nullable_to_non_nullable
as ObjectId?,setAt: freezed == setAt ? _self.setAt : setAt // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of MeetingPoint
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get setBy {
    if (_self.setBy == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.setBy!, (value) {
    return _then(_self.copyWith(setBy: value));
  });
}
}


/// Adds pattern-matching-related methods to [MeetingPoint].
extension MeetingPointPatterns on MeetingPoint {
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
