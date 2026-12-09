// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'run_create_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RunCreateRequest {


/// Create a copy of RunCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunCreateRequestCopyWith<RunCreateRequest> get copyWith => _$RunCreateRequestCopyWithImpl<RunCreateRequest>(this as RunCreateRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RunCreateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunCreateRequest&&(identical(other.circleId, _this.circleId) || other.circleId == _this.circleId)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.scheduledAt, _this.scheduledAt) || other.scheduledAt == _this.scheduledAt)&&(identical(other.hostItem, _this.hostItem) || other.hostItem == _this.hostItem));
}


@override
int get hashCode {
  final _this = this as RunCreateRequest;
  return Object.hash(runtimeType,_this.circleId,_this.platform,_this.title,_this.scheduledAt,_this.hostItem);
}

@override
String toString() {
  final _this = this as RunCreateRequest;
  return 'RunCreateRequest(circleId: ${_this.circleId}, platform: ${_this.platform}, title: ${_this.title}, scheduledAt: ${_this.scheduledAt}, hostItem: ${_this.hostItem})';
}


}

/// @nodoc
abstract mixin class $RunCreateRequestCopyWith<$Res>  {
  factory $RunCreateRequestCopyWith(RunCreateRequest value, $Res Function(RunCreateRequest) _then) = _$RunCreateRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: RunCreateRequest._read_circleId, toJson: RunCreateRequest._write_circleId) ObjectId circleId,@JsonKey(required: true, disallowNullValue: true, fromJson: RunCreateRequest._read_platform, toJson: RunCreateRequest._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true) String title,@JsonKey(required: true, disallowNullValue: true, fromJson: RunCreateRequest._read_scheduledAt, toJson: RunCreateRequest._write_scheduledAt) DateTime scheduledAt,@JsonKey(disallowNullValue: true, includeIfNull: false) ItemSnapshot? hostItem
});


$ObjectIdCopyWith<$Res> get circleId;$ItemSnapshotCopyWith<$Res>? get hostItem;

}
/// @nodoc
class _$RunCreateRequestCopyWithImpl<$Res>
    implements $RunCreateRequestCopyWith<$Res> {
  _$RunCreateRequestCopyWithImpl(this._self, this._then);

  final RunCreateRequest _self;
  final $Res Function(RunCreateRequest) _then;

/// Create a copy of RunCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? circleId = null,Object? platform = null,Object? title = null,Object? scheduledAt = null,Object? hostItem = freezed,}) {
  return _then(RunCreateRequest(
circleId: null == circleId ? _self.circleId : circleId // ignore: cast_nullable_to_non_nullable
as ObjectId,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,hostItem: freezed == hostItem ? _self.hostItem : hostItem // ignore: cast_nullable_to_non_nullable
as ItemSnapshot?,
  ));
}
/// Create a copy of RunCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get circleId {
  
  return $ObjectIdCopyWith<$Res>(_self.circleId, (value) {
    return _then(_self.copyWith(circleId: value));
  });
}/// Create a copy of RunCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSnapshotCopyWith<$Res>? get hostItem {
    if (_self.hostItem == null) {
    return null;
  }

  return $ItemSnapshotCopyWith<$Res>(_self.hostItem!, (value) {
    return _then(_self.copyWith(hostItem: value));
  });
}
}


/// Adds pattern-matching-related methods to [RunCreateRequest].
extension RunCreateRequestPatterns on RunCreateRequest {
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
