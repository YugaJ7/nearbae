// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_report_evidence_messages_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminReportEvidenceMessagesItem {


/// Create a copy of AdminReportEvidenceMessagesItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminReportEvidenceMessagesItemCopyWith<AdminReportEvidenceMessagesItem> get copyWith => _$AdminReportEvidenceMessagesItemCopyWithImpl<AdminReportEvidenceMessagesItem>(this as AdminReportEvidenceMessagesItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminReportEvidenceMessagesItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminReportEvidenceMessagesItem&&(identical(other.senderId, _this.senderId) || other.senderId == _this.senderId)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as AdminReportEvidenceMessagesItem;
  return Object.hash(runtimeType,_this.senderId,_this.body,_this.createdAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as AdminReportEvidenceMessagesItem;
  return 'AdminReportEvidenceMessagesItem(senderId: ${_this.senderId}, body: ${_this.body}, createdAt: ${_this.createdAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $AdminReportEvidenceMessagesItemCopyWith<$Res>  {
  factory $AdminReportEvidenceMessagesItemCopyWith(AdminReportEvidenceMessagesItem value, $Res Function(AdminReportEvidenceMessagesItem) _then) = _$AdminReportEvidenceMessagesItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: AdminReportEvidenceMessagesItem._read_senderId, toJson: AdminReportEvidenceMessagesItem._write_senderId) ObjectId? senderId,@JsonKey(disallowNullValue: true, includeIfNull: false) String? body,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: AdminReportEvidenceMessagesItem._read_createdAt, toJson: AdminReportEvidenceMessagesItem._write_createdAt) DateTime? createdAt,@JsonKey(readValue: AdminReportEvidenceMessagesItem._extras, fromJson: AdminReportEvidenceMessagesItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res>? get senderId;

}
/// @nodoc
class _$AdminReportEvidenceMessagesItemCopyWithImpl<$Res>
    implements $AdminReportEvidenceMessagesItemCopyWith<$Res> {
  _$AdminReportEvidenceMessagesItemCopyWithImpl(this._self, this._then);

  final AdminReportEvidenceMessagesItem _self;
  final $Res Function(AdminReportEvidenceMessagesItem) _then;

/// Create a copy of AdminReportEvidenceMessagesItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? senderId = freezed,Object? body = freezed,Object? createdAt = freezed,Object? additionalProperties = null,}) {
  return _then(AdminReportEvidenceMessagesItem(
senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as ObjectId?,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of AdminReportEvidenceMessagesItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get senderId {
    if (_self.senderId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.senderId!, (value) {
    return _then(_self.copyWith(senderId: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminReportEvidenceMessagesItem].
extension AdminReportEvidenceMessagesItemPatterns on AdminReportEvidenceMessagesItem {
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
