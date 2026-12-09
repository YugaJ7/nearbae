// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminReport {


/// Create a copy of AdminReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminReportCopyWith<AdminReport> get copyWith => _$AdminReportCopyWithImpl<AdminReport>(this as AdminReport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminReport&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.reporterId, _this.reporterId) || other.reporterId == _this.reporterId)&&(identical(other.targetUserId, _this.targetUserId) || other.targetUserId == _this.targetUserId)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.evidence, _this.evidence) || other.evidence == _this.evidence)&&(identical(other.targetOpenReportCount, _this.targetOpenReportCount) || other.targetOpenReportCount == _this.targetOpenReportCount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.resolution, _this.resolution) || other.resolution == _this.resolution)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as AdminReport;
  return Object.hash(runtimeType,_this.id,_this.reporterId,_this.targetUserId,_this.groupId,_this.reason,_this.details,_this.evidence,_this.targetOpenReportCount,_this.status,_this.resolution,_this.createdAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as AdminReport;
  return 'AdminReport(id: ${_this.id}, reporterId: ${_this.reporterId}, targetUserId: ${_this.targetUserId}, groupId: ${_this.groupId}, reason: ${_this.reason}, details: ${_this.details}, evidence: ${_this.evidence}, targetOpenReportCount: ${_this.targetOpenReportCount}, status: ${_this.status}, resolution: ${_this.resolution}, createdAt: ${_this.createdAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $AdminReportCopyWith<$Res>  {
  factory $AdminReportCopyWith(AdminReport value, $Res Function(AdminReport) _then) = _$AdminReportCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: AdminReport._read_id, toJson: AdminReport._write_id) ObjectId id,@JsonKey(required: true, fromJson: AdminReport._read_reporterId, toJson: AdminReport._write_reporterId) ObjectId reporterId,@JsonKey(required: true, fromJson: AdminReport._read_targetUserId, toJson: AdminReport._write_targetUserId) ObjectId targetUserId,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: AdminReport._read_groupId, toJson: AdminReport._write_groupId) ObjectId? groupId,@JsonKey(required: true, disallowNullValue: true, fromJson: AdminReport._read_reason, toJson: AdminReport._write_reason) ReportReason reason,@JsonKey(includeIfNull: false) String? details,@JsonKey(includeIfNull: false) AdminReportEvidence? evidence,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: AdminReport._read_targetOpenReportCount, toJson: AdminReport._write_targetOpenReportCount) int? targetOpenReportCount,@JsonKey(required: true, disallowNullValue: true, fromJson: AdminReport._read_status, toJson: AdminReport._write_status) ReportStatus status,@JsonKey(includeIfNull: false) AdminReportResolution? resolution,@JsonKey(required: true, disallowNullValue: true, fromJson: AdminReport._read_createdAt, toJson: AdminReport._write_createdAt) DateTime createdAt,@JsonKey(readValue: AdminReport._extras, fromJson: AdminReport._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$ObjectIdCopyWith<$Res> get reporterId;$ObjectIdCopyWith<$Res> get targetUserId;$ObjectIdCopyWith<$Res>? get groupId;$AdminReportEvidenceCopyWith<$Res>? get evidence;$AdminReportResolutionCopyWith<$Res>? get resolution;

}
/// @nodoc
class _$AdminReportCopyWithImpl<$Res>
    implements $AdminReportCopyWith<$Res> {
  _$AdminReportCopyWithImpl(this._self, this._then);

  final AdminReport _self;
  final $Res Function(AdminReport) _then;

/// Create a copy of AdminReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? reporterId = null,Object? targetUserId = null,Object? groupId = freezed,Object? reason = null,Object? details = freezed,Object? evidence = freezed,Object? targetOpenReportCount = freezed,Object? status = null,Object? resolution = freezed,Object? createdAt = null,Object? additionalProperties = null,}) {
  return _then(AdminReport(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,reporterId: null == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as ObjectId,targetUserId: null == targetUserId ? _self.targetUserId : targetUserId // ignore: cast_nullable_to_non_nullable
as ObjectId,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ReportReason,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,evidence: freezed == evidence ? _self.evidence : evidence // ignore: cast_nullable_to_non_nullable
as AdminReportEvidence?,targetOpenReportCount: freezed == targetOpenReportCount ? _self.targetOpenReportCount : targetOpenReportCount // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReportStatus,resolution: freezed == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as AdminReportResolution?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of AdminReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of AdminReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get reporterId {
  
  return $ObjectIdCopyWith<$Res>(_self.reporterId, (value) {
    return _then(_self.copyWith(reporterId: value));
  });
}/// Create a copy of AdminReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get targetUserId {
  
  return $ObjectIdCopyWith<$Res>(_self.targetUserId, (value) {
    return _then(_self.copyWith(targetUserId: value));
  });
}/// Create a copy of AdminReport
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
}/// Create a copy of AdminReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminReportEvidenceCopyWith<$Res>? get evidence {
    if (_self.evidence == null) {
    return null;
  }

  return $AdminReportEvidenceCopyWith<$Res>(_self.evidence!, (value) {
    return _then(_self.copyWith(evidence: value));
  });
}/// Create a copy of AdminReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminReportResolutionCopyWith<$Res>? get resolution {
    if (_self.resolution == null) {
    return null;
  }

  return $AdminReportResolutionCopyWith<$Res>(_self.resolution!, (value) {
    return _then(_self.copyWith(resolution: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminReport].
extension AdminReportPatterns on AdminReport {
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
