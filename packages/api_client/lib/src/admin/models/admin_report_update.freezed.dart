// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_report_update.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminReportUpdate {


/// Create a copy of AdminReportUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminReportUpdateCopyWith<AdminReportUpdate> get copyWith => _$AdminReportUpdateCopyWithImpl<AdminReportUpdate>(this as AdminReportUpdate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminReportUpdate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminReportUpdate&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as AdminReportUpdate;
  return Object.hash(runtimeType,_this.status,_this.action,_this.note);
}

@override
String toString() {
  final _this = this as AdminReportUpdate;
  return 'AdminReportUpdate(status: ${_this.status}, action: ${_this.action}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $AdminReportUpdateCopyWith<$Res>  {
  factory $AdminReportUpdateCopyWith(AdminReportUpdate value, $Res Function(AdminReportUpdate) _then) = _$AdminReportUpdateCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: AdminReportUpdate._read_status, toJson: AdminReportUpdate._write_status) AdminReportUpdateStatus status,@JsonKey(required: true, disallowNullValue: true, fromJson: AdminReportUpdate._read_action, toJson: AdminReportUpdate._write_action) ReportAction action,@JsonKey(disallowNullValue: true, includeIfNull: false) String? note
});




}
/// @nodoc
class _$AdminReportUpdateCopyWithImpl<$Res>
    implements $AdminReportUpdateCopyWith<$Res> {
  _$AdminReportUpdateCopyWithImpl(this._self, this._then);

  final AdminReportUpdate _self;
  final $Res Function(AdminReportUpdate) _then;

/// Create a copy of AdminReportUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? action = null,Object? note = freezed,}) {
  return _then(AdminReportUpdate(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminReportUpdateStatus,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ReportAction,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminReportUpdate].
extension AdminReportUpdatePatterns on AdminReportUpdate {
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
