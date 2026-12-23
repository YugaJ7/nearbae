// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_group_updated.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtGroupUpdated {


/// Create a copy of RtGroupUpdated
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtGroupUpdatedCopyWith<RtGroupUpdated> get copyWith => _$RtGroupUpdatedCopyWithImpl<RtGroupUpdated>(this as RtGroupUpdated, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtGroupUpdated;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtGroupUpdated&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.change, _this.change) || other.change == _this.change)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.ratingPromptId, _this.ratingPromptId) || other.ratingPromptId == _this.ratingPromptId)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtGroupUpdated;
  return Object.hash(runtimeType,_this.groupId,_this.version,_this.change,_this.group,_this.deleted,_this.ratingPromptId,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtGroupUpdated;
  return 'RtGroupUpdated(groupId: ${_this.groupId}, version: ${_this.version}, change: ${_this.change}, group: ${_this.group}, deleted: ${_this.deleted}, ratingPromptId: ${_this.ratingPromptId}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtGroupUpdatedCopyWith<$Res>  {
  factory $RtGroupUpdatedCopyWith(RtGroupUpdated value, $Res Function(RtGroupUpdated) _then) = _$RtGroupUpdatedCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: RtGroupUpdated._read_groupId, toJson: RtGroupUpdated._write_groupId) ObjectId groupId,@JsonKey(required: true, disallowNullValue: true, fromJson: RtGroupUpdated._read_version, toJson: RtGroupUpdated._write_version) int version,@JsonKey(required: true, disallowNullValue: true) RtGroupUpdatedChange change,@JsonKey(required: true, disallowNullValue: true) Group group,@JsonKey(disallowNullValue: true, includeIfNull: false) bool? deleted,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: RtGroupUpdated._read_ratingPromptId, toJson: RtGroupUpdated._write_ratingPromptId) ObjectId? ratingPromptId,@JsonKey(readValue: RtGroupUpdated._extras, fromJson: RtGroupUpdated._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get groupId;$RtGroupUpdatedChangeCopyWith<$Res> get change;$GroupCopyWith<$Res> get group;$ObjectIdCopyWith<$Res>? get ratingPromptId;

}
/// @nodoc
class _$RtGroupUpdatedCopyWithImpl<$Res>
    implements $RtGroupUpdatedCopyWith<$Res> {
  _$RtGroupUpdatedCopyWithImpl(this._self, this._then);

  final RtGroupUpdated _self;
  final $Res Function(RtGroupUpdated) _then;

/// Create a copy of RtGroupUpdated
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? version = null,Object? change = null,Object? group = null,Object? deleted = freezed,Object? ratingPromptId = freezed,Object? additionalProperties = null,}) {
  return _then(RtGroupUpdated(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as RtGroupUpdatedChange,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as Group,deleted: freezed == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool?,ratingPromptId: freezed == ratingPromptId ? _self.ratingPromptId : ratingPromptId // ignore: cast_nullable_to_non_nullable
as ObjectId?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtGroupUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get groupId {
  
  return $ObjectIdCopyWith<$Res>(_self.groupId, (value) {
    return _then(_self.copyWith(groupId: value));
  });
}/// Create a copy of RtGroupUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RtGroupUpdatedChangeCopyWith<$Res> get change {
  
  return $RtGroupUpdatedChangeCopyWith<$Res>(_self.change, (value) {
    return _then(_self.copyWith(change: value));
  });
}/// Create a copy of RtGroupUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupCopyWith<$Res> get group {
  
  return $GroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of RtGroupUpdated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get ratingPromptId {
    if (_self.ratingPromptId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.ratingPromptId!, (value) {
    return _then(_self.copyWith(ratingPromptId: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtGroupUpdated].
extension RtGroupUpdatedPatterns on RtGroupUpdated {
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
