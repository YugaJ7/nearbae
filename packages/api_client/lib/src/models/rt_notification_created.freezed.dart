// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_notification_created.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtNotificationCreated {


/// Create a copy of RtNotificationCreated
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtNotificationCreatedCopyWith<RtNotificationCreated> get copyWith => _$RtNotificationCreatedCopyWithImpl<RtNotificationCreated>(this as RtNotificationCreated, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtNotificationCreated;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtNotificationCreated&&(identical(other.notification, _this.notification) || other.notification == _this.notification)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtNotificationCreated;
  return Object.hash(runtimeType,_this.notification,_this.unreadCount,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtNotificationCreated;
  return 'RtNotificationCreated(notification: ${_this.notification}, unreadCount: ${_this.unreadCount}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtNotificationCreatedCopyWith<$Res>  {
  factory $RtNotificationCreatedCopyWith(RtNotificationCreated value, $Res Function(RtNotificationCreated) _then) = _$RtNotificationCreatedCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) Notification notification,@JsonKey(required: true, disallowNullValue: true, fromJson: RtNotificationCreated._read_unreadCount, toJson: RtNotificationCreated._write_unreadCount) int unreadCount,@JsonKey(readValue: RtNotificationCreated._extras, fromJson: RtNotificationCreated._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$NotificationCopyWith<$Res> get notification;

}
/// @nodoc
class _$RtNotificationCreatedCopyWithImpl<$Res>
    implements $RtNotificationCreatedCopyWith<$Res> {
  _$RtNotificationCreatedCopyWithImpl(this._self, this._then);

  final RtNotificationCreated _self;
  final $Res Function(RtNotificationCreated) _then;

/// Create a copy of RtNotificationCreated
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notification = null,Object? unreadCount = null,Object? additionalProperties = null,}) {
  return _then(RtNotificationCreated(
notification: null == notification ? _self.notification : notification // ignore: cast_nullable_to_non_nullable
as Notification,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtNotificationCreated
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationCopyWith<$Res> get notification {
  
  return $NotificationCopyWith<$Res>(_self.notification, (value) {
    return _then(_self.copyWith(notification: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtNotificationCreated].
extension RtNotificationCreatedPatterns on RtNotificationCreated {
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
