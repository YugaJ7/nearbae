// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_report_resolution.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminReportResolution {


/// Create a copy of AdminReportResolution
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminReportResolutionCopyWith<AdminReportResolution> get copyWith => _$AdminReportResolutionCopyWithImpl<AdminReportResolution>(this as AdminReportResolution, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminReportResolution;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminReportResolution&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.adminId, _this.adminId) || other.adminId == _this.adminId)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as AdminReportResolution;
  return Object.hash(runtimeType,_this.action,_this.note,_this.adminId,_this.resolvedAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as AdminReportResolution;
  return 'AdminReportResolution(action: ${_this.action}, note: ${_this.note}, adminId: ${_this.adminId}, resolvedAt: ${_this.resolvedAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $AdminReportResolutionCopyWith<$Res>  {
  factory $AdminReportResolutionCopyWith(AdminReportResolution value, $Res Function(AdminReportResolution) _then) = _$AdminReportResolutionCopyWithImpl;
@useResult
$Res call({
@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: AdminReportResolution._read_action, toJson: AdminReportResolution._write_action) ReportAction? action,@JsonKey(disallowNullValue: true, includeIfNull: false) String? note,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: AdminReportResolution._read_adminId, toJson: AdminReportResolution._write_adminId) ObjectId? adminId,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: AdminReportResolution._read_resolvedAt, toJson: AdminReportResolution._write_resolvedAt) DateTime? resolvedAt,@JsonKey(readValue: AdminReportResolution._extras, fromJson: AdminReportResolution._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res>? get adminId;

}
/// @nodoc
class _$AdminReportResolutionCopyWithImpl<$Res>
    implements $AdminReportResolutionCopyWith<$Res> {
  _$AdminReportResolutionCopyWithImpl(this._self, this._then);

  final AdminReportResolution _self;
  final $Res Function(AdminReportResolution) _then;

/// Create a copy of AdminReportResolution
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? action = freezed,Object? note = freezed,Object? adminId = freezed,Object? resolvedAt = freezed,Object? additionalProperties = null,}) {
  return _then(AdminReportResolution(
action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ReportAction?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,adminId: freezed == adminId ? _self.adminId : adminId // ignore: cast_nullable_to_non_nullable
as ObjectId?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of AdminReportResolution
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get adminId {
    if (_self.adminId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.adminId!, (value) {
    return _then(_self.copyWith(adminId: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminReportResolution].
extension AdminReportResolutionPatterns on AdminReportResolution {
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
