// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationData {


/// Create a copy of NotificationData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationDataCopyWith<NotificationData> get copyWith => _$NotificationDataCopyWithImpl<NotificationData>(this as NotificationData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationData&&(identical(other.route, _this.route) || other.route == _this.route)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.runId, _this.runId) || other.runId == _this.runId)&&(identical(other.intentId, _this.intentId) || other.intentId == _this.intentId)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as NotificationData;
  return Object.hash(runtimeType,_this.route,_this.groupId,_this.requestId,_this.runId,_this.intentId,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as NotificationData;
  return 'NotificationData(route: ${_this.route}, groupId: ${_this.groupId}, requestId: ${_this.requestId}, runId: ${_this.runId}, intentId: ${_this.intentId}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $NotificationDataCopyWith<$Res>  {
  factory $NotificationDataCopyWith(NotificationData value, $Res Function(NotificationData) _then) = _$NotificationDataCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String route,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: NotificationData._read_groupId, toJson: NotificationData._write_groupId) ObjectId? groupId,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: NotificationData._read_requestId, toJson: NotificationData._write_requestId) ObjectId? requestId,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: NotificationData._read_runId, toJson: NotificationData._write_runId) ObjectId? runId,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: NotificationData._read_intentId, toJson: NotificationData._write_intentId) ObjectId? intentId,@JsonKey(readValue: NotificationData._extras, fromJson: NotificationData._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res>? get groupId;$ObjectIdCopyWith<$Res>? get requestId;$ObjectIdCopyWith<$Res>? get runId;$ObjectIdCopyWith<$Res>? get intentId;

}
/// @nodoc
class _$NotificationDataCopyWithImpl<$Res>
    implements $NotificationDataCopyWith<$Res> {
  _$NotificationDataCopyWithImpl(this._self, this._then);

  final NotificationData _self;
  final $Res Function(NotificationData) _then;

/// Create a copy of NotificationData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? route = null,Object? groupId = freezed,Object? requestId = freezed,Object? runId = freezed,Object? intentId = freezed,Object? additionalProperties = null,}) {
  return _then(NotificationData(
route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as ObjectId?,runId: freezed == runId ? _self.runId : runId // ignore: cast_nullable_to_non_nullable
as ObjectId?,intentId: freezed == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as ObjectId?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of NotificationData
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
}/// Create a copy of NotificationData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get requestId {
    if (_self.requestId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.requestId!, (value) {
    return _then(_self.copyWith(requestId: value));
  });
}/// Create a copy of NotificationData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get runId {
    if (_self.runId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.runId!, (value) {
    return _then(_self.copyWith(runId: value));
  });
}/// Create a copy of NotificationData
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
}
}


/// Adds pattern-matching-related methods to [NotificationData].
extension NotificationDataPatterns on NotificationData {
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
