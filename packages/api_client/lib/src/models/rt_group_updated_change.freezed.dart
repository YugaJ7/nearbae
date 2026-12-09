// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_group_updated_change.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtGroupUpdatedChange {


/// Create a copy of RtGroupUpdatedChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtGroupUpdatedChangeCopyWith<RtGroupUpdatedChange> get copyWith => _$RtGroupUpdatedChangeCopyWithImpl<RtGroupUpdatedChange>(this as RtGroupUpdatedChange, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtGroupUpdatedChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtGroupUpdatedChange&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.actorId, _this.actorId) || other.actorId == _this.actorId)&&(identical(other.subjectUserId, _this.subjectUserId) || other.subjectUserId == _this.subjectUserId)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtGroupUpdatedChange;
  return Object.hash(runtimeType,_this.kind,_this.actorId,_this.subjectUserId,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtGroupUpdatedChange;
  return 'RtGroupUpdatedChange(kind: ${_this.kind}, actorId: ${_this.actorId}, subjectUserId: ${_this.subjectUserId}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtGroupUpdatedChangeCopyWith<$Res>  {
  factory $RtGroupUpdatedChangeCopyWith(RtGroupUpdatedChange value, $Res Function(RtGroupUpdatedChange) _then) = _$RtGroupUpdatedChangeCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: RtGroupUpdatedChange._read_kind, toJson: RtGroupUpdatedChange._write_kind) RtGroupChangeKind kind,@JsonKey(required: true, fromJson: RtGroupUpdatedChange._read_actorId, toJson: RtGroupUpdatedChange._write_actorId) ObjectId? actorId,@JsonKey(required: true, fromJson: RtGroupUpdatedChange._read_subjectUserId, toJson: RtGroupUpdatedChange._write_subjectUserId) ObjectId? subjectUserId,@JsonKey(readValue: RtGroupUpdatedChange._extras, fromJson: RtGroupUpdatedChange._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res>? get actorId;$ObjectIdCopyWith<$Res>? get subjectUserId;

}
/// @nodoc
class _$RtGroupUpdatedChangeCopyWithImpl<$Res>
    implements $RtGroupUpdatedChangeCopyWith<$Res> {
  _$RtGroupUpdatedChangeCopyWithImpl(this._self, this._then);

  final RtGroupUpdatedChange _self;
  final $Res Function(RtGroupUpdatedChange) _then;

/// Create a copy of RtGroupUpdatedChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? actorId = freezed,Object? subjectUserId = freezed,Object? additionalProperties = null,}) {
  return _then(RtGroupUpdatedChange(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RtGroupChangeKind,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as ObjectId?,subjectUserId: freezed == subjectUserId ? _self.subjectUserId : subjectUserId // ignore: cast_nullable_to_non_nullable
as ObjectId?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtGroupUpdatedChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get actorId {
    if (_self.actorId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.actorId!, (value) {
    return _then(_self.copyWith(actorId: value));
  });
}/// Create a copy of RtGroupUpdatedChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get subjectUserId {
    if (_self.subjectUserId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.subjectUserId!, (value) {
    return _then(_self.copyWith(subjectUserId: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtGroupUpdatedChange].
extension RtGroupUpdatedChangePatterns on RtGroupUpdatedChange {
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
