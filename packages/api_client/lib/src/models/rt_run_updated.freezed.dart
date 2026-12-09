// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_run_updated.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtRunUpdated {


/// Create a copy of RtRunUpdated
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtRunUpdatedCopyWith<RtRunUpdated> get copyWith => _$RtRunUpdatedCopyWithImpl<RtRunUpdated>(this as RtRunUpdated, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtRunUpdated;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtRunUpdated&&(identical(other.op, _this.op) || other.op == _this.op)&&(identical(other.run, _this.run) || other.run == _this.run)&&(identical(other.notEligibleReason, _this.notEligibleReason) || other.notEligibleReason == _this.notEligibleReason)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtRunUpdated;
  return Object.hash(runtimeType,_this.op,_this.run,_this.notEligibleReason,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtRunUpdated;
  return 'RtRunUpdated(op: ${_this.op}, run: ${_this.run}, notEligibleReason: ${_this.notEligibleReason}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtRunUpdatedCopyWith<$Res>  {
  factory $RtRunUpdatedCopyWith(RtRunUpdated value, $Res Function(RtRunUpdated) _then) = _$RtRunUpdatedCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: RtRunUpdated._read_op, toJson: RtRunUpdated._write_op) RtRunOp op,@JsonKey(required: true, disallowNullValue: true) RtRunSummary run,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: RtRunUpdated._read_notEligibleReason, toJson: RtRunUpdated._write_notEligibleReason) RtRunUpdatedNotEligibleReason? notEligibleReason,@JsonKey(readValue: RtRunUpdated._extras, fromJson: RtRunUpdated._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$RtRunSummaryCopyWith<$Res> get run;

}
/// @nodoc
class _$RtRunUpdatedCopyWithImpl<$Res>
    implements $RtRunUpdatedCopyWith<$Res> {
  _$RtRunUpdatedCopyWithImpl(this._self, this._then);

  final RtRunUpdated _self;
  final $Res Function(RtRunUpdated) _then;

/// Create a copy of RtRunUpdated
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? op = null,Object? run = null,Object? notEligibleReason = freezed,Object? additionalProperties = null,}) {
  return _then(RtRunUpdated(
op: null == op ? _self.op : op // ignore: cast_nullable_to_non_nullable
as RtRunOp,run: null == run ? _self.run : run // ignore: cast_nullable_to_non_nullable
as RtRunSummary,notEligibleReason: freezed == notEligibleReason ? _self.notEligibleReason : notEligibleReason // ignore: cast_nullable_to_non_nullable
as RtRunUpdatedNotEligibleReason?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtRunUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RtRunSummaryCopyWith<$Res> get run {
  
  return $RtRunSummaryCopyWith<$Res>(_self.run, (value) {
    return _then(_self.copyWith(run: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtRunUpdated].
extension RtRunUpdatedPatterns on RtRunUpdated {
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
