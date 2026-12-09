// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'run.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Run {


/// Create a copy of Run
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunCopyWith<Run> get copyWith => _$RunCopyWithImpl<Run>(this as Run, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Run;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Run&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.circle, _this.circle) || other.circle == _this.circle)&&(identical(other.host, _this.host) || other.host == _this.host)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.scheduledAt, _this.scheduledAt) || other.scheduledAt == _this.scheduledAt)&&(identical(other.maxPeople, _this.maxPeople) || other.maxPeople == _this.maxPeople)&&const DeepCollectionEquality().equals(other.participants, _this.participants)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.joined, _this.joined) || other.joined == _this.joined)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as Run;
  return Object.hash(runtimeType,_this.id,_this.circle,_this.host,_this.platform,_this.title,_this.scheduledAt,_this.maxPeople,const DeepCollectionEquality().hash(_this.participants),_this.status,_this.cancelReason,_this.groupId,_this.joined,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as Run;
  return 'Run(id: ${_this.id}, circle: ${_this.circle}, host: ${_this.host}, platform: ${_this.platform}, title: ${_this.title}, scheduledAt: ${_this.scheduledAt}, maxPeople: ${_this.maxPeople}, participants: ${_this.participants}, status: ${_this.status}, cancelReason: ${_this.cancelReason}, groupId: ${_this.groupId}, joined: ${_this.joined}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RunCopyWith<$Res>  {
  factory $RunCopyWith(Run value, $Res Function(Run) _then) = _$RunCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: Run._read_id, toJson: Run._write_id) ObjectId id,@JsonKey(required: true, disallowNullValue: true) RunCircle circle,@JsonKey(required: true, disallowNullValue: true) PublicUser host,@JsonKey(required: true, disallowNullValue: true, fromJson: Run._read_platform, toJson: Run._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true) String title,@JsonKey(required: true, disallowNullValue: true, fromJson: Run._read_scheduledAt, toJson: Run._write_scheduledAt) DateTime scheduledAt,@JsonKey(required: true, disallowNullValue: true, fromJson: Run._read_maxPeople, toJson: Run._write_maxPeople) RunMaxPeople maxPeople,@JsonKey(required: true, disallowNullValue: true) List<RunParticipant> participants,@JsonKey(required: true, disallowNullValue: true, fromJson: Run._read_status, toJson: Run._write_status) RunStatus status,@JsonKey(includeIfNull: false, fromJson: Run._read_cancelReason, toJson: Run._write_cancelReason) RunCancelReason? cancelReason,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: Run._read_groupId, toJson: Run._write_groupId) ObjectId? groupId,@JsonKey(required: true, disallowNullValue: true) bool joined,@JsonKey(readValue: Run._extras, fromJson: Run._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$RunCircleCopyWith<$Res> get circle;$PublicUserCopyWith<$Res> get host;$ObjectIdCopyWith<$Res>? get groupId;

}
/// @nodoc
class _$RunCopyWithImpl<$Res>
    implements $RunCopyWith<$Res> {
  _$RunCopyWithImpl(this._self, this._then);

  final Run _self;
  final $Res Function(Run) _then;

/// Create a copy of Run
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? circle = null,Object? host = null,Object? platform = null,Object? title = null,Object? scheduledAt = null,Object? maxPeople = null,Object? participants = null,Object? status = null,Object? cancelReason = freezed,Object? groupId = freezed,Object? joined = null,Object? additionalProperties = null,}) {
  return _then(Run(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,circle: null == circle ? _self.circle : circle // ignore: cast_nullable_to_non_nullable
as RunCircle,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as PublicUser,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,maxPeople: null == maxPeople ? _self.maxPeople : maxPeople // ignore: cast_nullable_to_non_nullable
as RunMaxPeople,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<RunParticipant>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RunStatus,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as RunCancelReason?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of Run
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of Run
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RunCircleCopyWith<$Res> get circle {
  
  return $RunCircleCopyWith<$Res>(_self.circle, (value) {
    return _then(_self.copyWith(circle: value));
  });
}/// Create a copy of Run
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicUserCopyWith<$Res> get host {
  
  return $PublicUserCopyWith<$Res>(_self.host, (value) {
    return _then(_self.copyWith(host: value));
  });
}/// Create a copy of Run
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


/// Adds pattern-matching-related methods to [Run].
extension RunPatterns on Run {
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
