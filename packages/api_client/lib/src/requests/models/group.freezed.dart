// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Group {


/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupCopyWith<Group> get copyWith => _$GroupCopyWithImpl<Group>(this as Group, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Group;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Group&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.runId, _this.runId) || other.runId == _this.runId)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.closeReason, _this.closeReason) || other.closeReason == _this.closeReason)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.hostUpiId, _this.hostUpiId) || other.hostUpiId == _this.hostUpiId)&&const DeepCollectionEquality().equals(other.members, _this.members)&&(identical(other.meetingPoint, _this.meetingPoint) || other.meetingPoint == _this.meetingPoint)&&(identical(other.freeDeliveryThresholdInr, _this.freeDeliveryThresholdInr) || other.freeDeliveryThresholdInr == _this.freeDeliveryThresholdInr)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.remainingGapInr, _this.remainingGapInr) || other.remainingGapInr == _this.remainingGapInr)&&(identical(other.totalInr, _this.totalInr) || other.totalInr == _this.totalInr)&&(identical(other.hostNeededSince, _this.hostNeededSince) || other.hostNeededSince == _this.hostNeededSince)&&(identical(other.orderPlacedAt, _this.orderPlacedAt) || other.orderPlacedAt == _this.orderPlacedAt)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as Group;
  return Object.hashAll([runtimeType,_this.id,_this.version,_this.origin,_this.runId,_this.platform,_this.status,_this.closeReason,_this.hostId,_this.hostUpiId,const DeepCollectionEquality().hash(_this.members),_this.meetingPoint,_this.freeDeliveryThresholdInr,_this.cartValueInr,_this.remainingGapInr,_this.totalInr,_this.hostNeededSince,_this.orderPlacedAt,_this.closedAt,_this.createdAt,const DeepCollectionEquality().hash(_this.additionalProperties)]);
}

@override
String toString() {
  final _this = this as Group;
  return 'Group(id: ${_this.id}, version: ${_this.version}, origin: ${_this.origin}, runId: ${_this.runId}, platform: ${_this.platform}, status: ${_this.status}, closeReason: ${_this.closeReason}, hostId: ${_this.hostId}, hostUpiId: ${_this.hostUpiId}, members: ${_this.members}, meetingPoint: ${_this.meetingPoint}, freeDeliveryThresholdInr: ${_this.freeDeliveryThresholdInr}, cartValueInr: ${_this.cartValueInr}, remainingGapInr: ${_this.remainingGapInr}, totalInr: ${_this.totalInr}, hostNeededSince: ${_this.hostNeededSince}, orderPlacedAt: ${_this.orderPlacedAt}, closedAt: ${_this.closedAt}, createdAt: ${_this.createdAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $GroupCopyWith<$Res>  {
  factory $GroupCopyWith(Group value, $Res Function(Group) _then) = _$GroupCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: Group._read_id, toJson: Group._write_id) ObjectId id,@JsonKey(required: true, disallowNullValue: true, fromJson: Group._read_version, toJson: Group._write_version) int version,@JsonKey(required: true, disallowNullValue: true, fromJson: Group._read_origin, toJson: Group._write_origin) GroupOrigin origin,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: Group._read_runId, toJson: Group._write_runId) ObjectId? runId,@JsonKey(required: true, disallowNullValue: true, fromJson: Group._read_platform, toJson: Group._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true, fromJson: Group._read_status, toJson: Group._write_status) GroupStatus status,@JsonKey(required: true, fromJson: Group._read_closeReason, toJson: Group._write_closeReason) GroupCloseReason? closeReason,@JsonKey(required: true, fromJson: Group._read_hostId, toJson: Group._write_hostId) ObjectId? hostId,@JsonKey(required: true) String? hostUpiId,@JsonKey(required: true, disallowNullValue: true) List<GroupMember> members,@JsonKey(required: true) MeetingPoint? meetingPoint,@JsonKey(includeIfNull: false, fromJson: Group._read_freeDeliveryThresholdInr, toJson: Group._write_freeDeliveryThresholdInr) int? freeDeliveryThresholdInr,@JsonKey(required: true, fromJson: Group._read_cartValueInr, toJson: Group._write_cartValueInr) Inr cartValueInr,@JsonKey(required: true, fromJson: Group._read_remainingGapInr, toJson: Group._write_remainingGapInr) Inr remainingGapInr,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: Group._read_totalInr, toJson: Group._write_totalInr) Inr? totalInr,@JsonKey(required: true, fromJson: Group._read_hostNeededSince, toJson: Group._write_hostNeededSince) DateTime? hostNeededSince,@JsonKey(required: true, fromJson: Group._read_orderPlacedAt, toJson: Group._write_orderPlacedAt) DateTime? orderPlacedAt,@JsonKey(required: true, fromJson: Group._read_closedAt, toJson: Group._write_closedAt) DateTime? closedAt,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: Group._read_createdAt, toJson: Group._write_createdAt) DateTime? createdAt,@JsonKey(readValue: Group._extras, fromJson: Group._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$ObjectIdCopyWith<$Res>? get runId;$ObjectIdCopyWith<$Res>? get hostId;$MeetingPointCopyWith<$Res>? get meetingPoint;$InrCopyWith<$Res> get cartValueInr;$InrCopyWith<$Res> get remainingGapInr;$InrCopyWith<$Res>? get totalInr;

}
/// @nodoc
class _$GroupCopyWithImpl<$Res>
    implements $GroupCopyWith<$Res> {
  _$GroupCopyWithImpl(this._self, this._then);

  final Group _self;
  final $Res Function(Group) _then;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? version = null,Object? origin = null,Object? runId = freezed,Object? platform = null,Object? status = null,Object? closeReason = freezed,Object? hostId = freezed,Object? hostUpiId = freezed,Object? members = null,Object? meetingPoint = freezed,Object? freeDeliveryThresholdInr = freezed,Object? cartValueInr = null,Object? remainingGapInr = null,Object? totalInr = freezed,Object? hostNeededSince = freezed,Object? orderPlacedAt = freezed,Object? closedAt = freezed,Object? createdAt = freezed,Object? additionalProperties = null,}) {
  return _then(Group(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as GroupOrigin,runId: freezed == runId ? _self.runId : runId // ignore: cast_nullable_to_non_nullable
as ObjectId?,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus,closeReason: freezed == closeReason ? _self.closeReason : closeReason // ignore: cast_nullable_to_non_nullable
as GroupCloseReason?,hostId: freezed == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as ObjectId?,hostUpiId: freezed == hostUpiId ? _self.hostUpiId : hostUpiId // ignore: cast_nullable_to_non_nullable
as String?,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<GroupMember>,meetingPoint: freezed == meetingPoint ? _self.meetingPoint : meetingPoint // ignore: cast_nullable_to_non_nullable
as MeetingPoint?,freeDeliveryThresholdInr: freezed == freeDeliveryThresholdInr ? _self.freeDeliveryThresholdInr : freeDeliveryThresholdInr // ignore: cast_nullable_to_non_nullable
as int?,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as Inr,remainingGapInr: null == remainingGapInr ? _self.remainingGapInr : remainingGapInr // ignore: cast_nullable_to_non_nullable
as Inr,totalInr: freezed == totalInr ? _self.totalInr : totalInr // ignore: cast_nullable_to_non_nullable
as Inr?,hostNeededSince: freezed == hostNeededSince ? _self.hostNeededSince : hostNeededSince // ignore: cast_nullable_to_non_nullable
as DateTime?,orderPlacedAt: freezed == orderPlacedAt ? _self.orderPlacedAt : orderPlacedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of Group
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
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get hostId {
    if (_self.hostId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.hostId!, (value) {
    return _then(_self.copyWith(hostId: value));
  });
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MeetingPointCopyWith<$Res>? get meetingPoint {
    if (_self.meetingPoint == null) {
    return null;
  }

  return $MeetingPointCopyWith<$Res>(_self.meetingPoint!, (value) {
    return _then(_self.copyWith(meetingPoint: value));
  });
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get cartValueInr {
  
  return $InrCopyWith<$Res>(_self.cartValueInr, (value) {
    return _then(_self.copyWith(cartValueInr: value));
  });
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get remainingGapInr {
  
  return $InrCopyWith<$Res>(_self.remainingGapInr, (value) {
    return _then(_self.copyWith(remainingGapInr: value));
  });
}/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res>? get totalInr {
    if (_self.totalInr == null) {
    return null;
  }

  return $InrCopyWith<$Res>(_self.totalInr!, (value) {
    return _then(_self.copyWith(totalInr: value));
  });
}
}


/// Adds pattern-matching-related methods to [Group].
extension GroupPatterns on Group {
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
