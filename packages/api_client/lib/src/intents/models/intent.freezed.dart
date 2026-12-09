// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'intent.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Intent {


/// Create a copy of Intent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IntentCopyWith<Intent> get copyWith => _$IntentCopyWithImpl<Intent>(this as Intent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Intent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Intent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.itemName, _this.itemName) || other.itemName == _this.itemName)&&(identical(other.amountInr, _this.amountInr) || other.amountInr == _this.amountInr)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.freeDeliveryThresholdInr, _this.freeDeliveryThresholdInr) || other.freeDeliveryThresholdInr == _this.freeDeliveryThresholdInr)&&(identical(other.deliveryFeeInr, _this.deliveryFeeInr) || other.deliveryFeeInr == _this.deliveryFeeInr)&&(identical(other.radiusM, _this.radiusM) || other.radiusM == _this.radiusM)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.circleOnly, _this.circleOnly) || other.circleOnly == _this.circleOnly)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.renewCount, _this.renewCount) || other.renewCount == _this.renewCount)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as Intent;
  return Object.hash(runtimeType,_this.id,_this.groupId,_this.mode,_this.platform,_this.itemName,_this.amountInr,_this.cartValueInr,_this.freeDeliveryThresholdInr,_this.deliveryFeeInr,_this.radiusM,_this.landmark,_this.circleOnly,_this.womenOnly,_this.status,_this.renewCount,_this.expiresAt,_this.createdAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as Intent;
  return 'Intent(id: ${_this.id}, groupId: ${_this.groupId}, mode: ${_this.mode}, platform: ${_this.platform}, itemName: ${_this.itemName}, amountInr: ${_this.amountInr}, cartValueInr: ${_this.cartValueInr}, freeDeliveryThresholdInr: ${_this.freeDeliveryThresholdInr}, deliveryFeeInr: ${_this.deliveryFeeInr}, radiusM: ${_this.radiusM}, landmark: ${_this.landmark}, circleOnly: ${_this.circleOnly}, womenOnly: ${_this.womenOnly}, status: ${_this.status}, renewCount: ${_this.renewCount}, expiresAt: ${_this.expiresAt}, createdAt: ${_this.createdAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $IntentCopyWith<$Res>  {
  factory $IntentCopyWith(Intent value, $Res Function(Intent) _then) = _$IntentCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: Intent._read_id, toJson: Intent._write_id) ObjectId id,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: Intent._read_groupId, toJson: Intent._write_groupId) ObjectId? groupId,@JsonKey(required: true, disallowNullValue: true, fromJson: Intent._read_mode, toJson: Intent._write_mode) IntentMode mode,@JsonKey(required: true, disallowNullValue: true, fromJson: Intent._read_platform, toJson: Intent._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true) String itemName,@JsonKey(required: true, fromJson: Intent._read_amountInr, toJson: Intent._write_amountInr) Inr amountInr,@JsonKey(includeIfNull: false, fromJson: Intent._read_cartValueInr, toJson: Intent._write_cartValueInr) int? cartValueInr,@JsonKey(includeIfNull: false, fromJson: Intent._read_freeDeliveryThresholdInr, toJson: Intent._write_freeDeliveryThresholdInr) int? freeDeliveryThresholdInr,@JsonKey(includeIfNull: false, fromJson: Intent._read_deliveryFeeInr, toJson: Intent._write_deliveryFeeInr) int? deliveryFeeInr,@JsonKey(required: true, disallowNullValue: true, fromJson: Intent._read_radiusM, toJson: Intent._write_radiusM) RadiusM radiusM,@JsonKey(includeIfNull: false) String? landmark,@JsonKey(required: true, disallowNullValue: true) bool circleOnly,@JsonKey(required: true, disallowNullValue: true) bool womenOnly,@JsonKey(required: true, disallowNullValue: true, fromJson: Intent._read_status, toJson: Intent._write_status) IntentStatus status,@JsonKey(required: true, disallowNullValue: true, fromJson: Intent._read_renewCount, toJson: Intent._write_renewCount) int renewCount,@JsonKey(required: true, disallowNullValue: true, fromJson: Intent._read_expiresAt, toJson: Intent._write_expiresAt) DateTime expiresAt,@JsonKey(required: true, disallowNullValue: true, fromJson: Intent._read_createdAt, toJson: Intent._write_createdAt) DateTime createdAt,@JsonKey(readValue: Intent._extras, fromJson: Intent._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$ObjectIdCopyWith<$Res>? get groupId;$InrCopyWith<$Res> get amountInr;

}
/// @nodoc
class _$IntentCopyWithImpl<$Res>
    implements $IntentCopyWith<$Res> {
  _$IntentCopyWithImpl(this._self, this._then);

  final Intent _self;
  final $Res Function(Intent) _then;

/// Create a copy of Intent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? groupId = freezed,Object? mode = null,Object? platform = null,Object? itemName = null,Object? amountInr = null,Object? cartValueInr = freezed,Object? freeDeliveryThresholdInr = freezed,Object? deliveryFeeInr = freezed,Object? radiusM = null,Object? landmark = freezed,Object? circleOnly = null,Object? womenOnly = null,Object? status = null,Object? renewCount = null,Object? expiresAt = null,Object? createdAt = null,Object? additionalProperties = null,}) {
  return _then(Intent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,itemName: null == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as Inr,cartValueInr: freezed == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int?,freeDeliveryThresholdInr: freezed == freeDeliveryThresholdInr ? _self.freeDeliveryThresholdInr : freeDeliveryThresholdInr // ignore: cast_nullable_to_non_nullable
as int?,deliveryFeeInr: freezed == deliveryFeeInr ? _self.deliveryFeeInr : deliveryFeeInr // ignore: cast_nullable_to_non_nullable
as int?,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,circleOnly: null == circleOnly ? _self.circleOnly : circleOnly // ignore: cast_nullable_to_non_nullable
as bool,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IntentStatus,renewCount: null == renewCount ? _self.renewCount : renewCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of Intent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of Intent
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
}/// Create a copy of Intent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get amountInr {
  
  return $InrCopyWith<$Res>(_self.amountInr, (value) {
    return _then(_self.copyWith(amountInr: value));
  });
}
}


/// Adds pattern-matching-related methods to [Intent].
extension IntentPatterns on Intent {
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
