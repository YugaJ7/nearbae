// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_run_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtRunSummary {


/// Create a copy of RtRunSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtRunSummaryCopyWith<RtRunSummary> get copyWith => _$RtRunSummaryCopyWithImpl<RtRunSummary>(this as RtRunSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtRunSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtRunSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.circleId, _this.circleId) || other.circleId == _this.circleId)&&(identical(other.circleName, _this.circleName) || other.circleName == _this.circleName)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.scheduledAt, _this.scheduledAt) || other.scheduledAt == _this.scheduledAt)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.hostName, _this.hostName) || other.hostName == _this.hostName)&&(identical(other.participantCount, _this.participantCount) || other.participantCount == _this.participantCount)&&(identical(other.maxPeople, _this.maxPeople) || other.maxPeople == _this.maxPeople)&&(identical(other.joined, _this.joined) || other.joined == _this.joined)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtRunSummary;
  return Object.hash(runtimeType,_this.id,_this.circleId,_this.circleName,_this.title,_this.platform,_this.scheduledAt,_this.hostId,_this.hostName,_this.participantCount,_this.maxPeople,_this.joined,_this.status,_this.cancelReason,_this.groupId,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtRunSummary;
  return 'RtRunSummary(id: ${_this.id}, circleId: ${_this.circleId}, circleName: ${_this.circleName}, title: ${_this.title}, platform: ${_this.platform}, scheduledAt: ${_this.scheduledAt}, hostId: ${_this.hostId}, hostName: ${_this.hostName}, participantCount: ${_this.participantCount}, maxPeople: ${_this.maxPeople}, joined: ${_this.joined}, status: ${_this.status}, cancelReason: ${_this.cancelReason}, groupId: ${_this.groupId}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtRunSummaryCopyWith<$Res>  {
  factory $RtRunSummaryCopyWith(RtRunSummary value, $Res Function(RtRunSummary) _then) = _$RtRunSummaryCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: RtRunSummary._read_id, toJson: RtRunSummary._write_id) ObjectId id,@JsonKey(required: true, fromJson: RtRunSummary._read_circleId, toJson: RtRunSummary._write_circleId) ObjectId circleId,@JsonKey(required: true, disallowNullValue: true) String circleName,@JsonKey(required: true, disallowNullValue: true) String title,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRunSummary._read_platform, toJson: RtRunSummary._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRunSummary._read_scheduledAt, toJson: RtRunSummary._write_scheduledAt) DateTime scheduledAt,@JsonKey(required: true, fromJson: RtRunSummary._read_hostId, toJson: RtRunSummary._write_hostId) ObjectId hostId,@JsonKey(required: true, disallowNullValue: true) String hostName,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRunSummary._read_participantCount, toJson: RtRunSummary._write_participantCount) int participantCount,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRunSummary._read_maxPeople, toJson: RtRunSummary._write_maxPeople) RtRunSummaryMaxPeople maxPeople,@JsonKey(required: true, disallowNullValue: true) bool joined,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRunSummary._read_status, toJson: RtRunSummary._write_status) RunStatus status,@JsonKey(required: true, fromJson: RtRunSummary._read_cancelReason, toJson: RtRunSummary._write_cancelReason) RunCancelReason? cancelReason,@JsonKey(required: true, fromJson: RtRunSummary._read_groupId, toJson: RtRunSummary._write_groupId) ObjectId? groupId,@JsonKey(readValue: RtRunSummary._extras, fromJson: RtRunSummary._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$ObjectIdCopyWith<$Res> get circleId;$ObjectIdCopyWith<$Res> get hostId;$ObjectIdCopyWith<$Res>? get groupId;

}
/// @nodoc
class _$RtRunSummaryCopyWithImpl<$Res>
    implements $RtRunSummaryCopyWith<$Res> {
  _$RtRunSummaryCopyWithImpl(this._self, this._then);

  final RtRunSummary _self;
  final $Res Function(RtRunSummary) _then;

/// Create a copy of RtRunSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? circleId = null,Object? circleName = null,Object? title = null,Object? platform = null,Object? scheduledAt = null,Object? hostId = null,Object? hostName = null,Object? participantCount = null,Object? maxPeople = null,Object? joined = null,Object? status = null,Object? cancelReason = freezed,Object? groupId = freezed,Object? additionalProperties = null,}) {
  return _then(RtRunSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,circleId: null == circleId ? _self.circleId : circleId // ignore: cast_nullable_to_non_nullable
as ObjectId,circleName: null == circleName ? _self.circleName : circleName // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as ObjectId,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,maxPeople: null == maxPeople ? _self.maxPeople : maxPeople // ignore: cast_nullable_to_non_nullable
as RtRunSummaryMaxPeople,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RunStatus,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as RunCancelReason?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtRunSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of RtRunSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get circleId {
  
  return $ObjectIdCopyWith<$Res>(_self.circleId, (value) {
    return _then(_self.copyWith(circleId: value));
  });
}/// Create a copy of RtRunSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get hostId {
  
  return $ObjectIdCopyWith<$Res>(_self.hostId, (value) {
    return _then(_self.copyWith(hostId: value));
  });
}/// Create a copy of RtRunSummary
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


/// Adds pattern-matching-related methods to [RtRunSummary].
extension RtRunSummaryPatterns on RtRunSummary {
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
