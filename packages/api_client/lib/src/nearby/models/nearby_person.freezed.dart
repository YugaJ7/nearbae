// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nearby_person.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NearbyPerson {


/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyPersonCopyWith<NearbyPerson> get copyWith => _$NearbyPersonCopyWithImpl<NearbyPerson>(this as NearbyPerson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NearbyPerson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyPerson&&(identical(other.intentId, _this.intentId) || other.intentId == _this.intentId)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.samePlatform, _this.samePlatform) || other.samePlatform == _this.samePlatform)&&(identical(other.itemName, _this.itemName) || other.itemName == _this.itemName)&&(identical(other.amountInr, _this.amountInr) || other.amountInr == _this.amountInr)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.freeDeliveryGapInr, _this.freeDeliveryGapInr) || other.freeDeliveryGapInr == _this.freeDeliveryGapInr)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.circleName, _this.circleName) || other.circleName == _this.circleName)&&(identical(other.circleOnly, _this.circleOnly) || other.circleOnly == _this.circleOnly)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly)&&(identical(other.postedAt, _this.postedAt) || other.postedAt == _this.postedAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as NearbyPerson;
  return Object.hash(runtimeType,_this.intentId,_this.user,_this.mode,_this.platform,_this.samePlatform,_this.itemName,_this.amountInr,_this.cartValueInr,_this.freeDeliveryGapInr,_this.distanceM,_this.landmark,_this.circleName,_this.circleOnly,_this.womenOnly,_this.postedAt,_this.expiresAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as NearbyPerson;
  return 'NearbyPerson(intentId: ${_this.intentId}, user: ${_this.user}, mode: ${_this.mode}, platform: ${_this.platform}, samePlatform: ${_this.samePlatform}, itemName: ${_this.itemName}, amountInr: ${_this.amountInr}, cartValueInr: ${_this.cartValueInr}, freeDeliveryGapInr: ${_this.freeDeliveryGapInr}, distanceM: ${_this.distanceM}, landmark: ${_this.landmark}, circleName: ${_this.circleName}, circleOnly: ${_this.circleOnly}, womenOnly: ${_this.womenOnly}, postedAt: ${_this.postedAt}, expiresAt: ${_this.expiresAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $NearbyPersonCopyWith<$Res>  {
  factory $NearbyPersonCopyWith(NearbyPerson value, $Res Function(NearbyPerson) _then) = _$NearbyPersonCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: NearbyPerson._read_intentId, toJson: NearbyPerson._write_intentId) ObjectId intentId,@JsonKey(required: true, disallowNullValue: true) PublicUser user,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_mode, toJson: NearbyPerson._write_mode) IntentMode mode,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_platform, toJson: NearbyPerson._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true) bool samePlatform,@JsonKey(required: true, disallowNullValue: true) String itemName,@JsonKey(required: true, fromJson: NearbyPerson._read_amountInr, toJson: NearbyPerson._write_amountInr) Inr amountInr,@JsonKey(required: true, fromJson: NearbyPerson._read_cartValueInr, toJson: NearbyPerson._write_cartValueInr) int? cartValueInr,@JsonKey(required: true, fromJson: NearbyPerson._read_freeDeliveryGapInr, toJson: NearbyPerson._write_freeDeliveryGapInr) int? freeDeliveryGapInr,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_distanceM, toJson: NearbyPerson._write_distanceM) int distanceM,@JsonKey(required: true) String? landmark,@JsonKey(required: true) String? circleName,@JsonKey(required: true, disallowNullValue: true) bool circleOnly,@JsonKey(required: true, disallowNullValue: true) bool womenOnly,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_postedAt, toJson: NearbyPerson._write_postedAt) DateTime postedAt,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_expiresAt, toJson: NearbyPerson._write_expiresAt) DateTime expiresAt,@JsonKey(readValue: NearbyPerson._extras, fromJson: NearbyPerson._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get intentId;$PublicUserCopyWith<$Res> get user;$InrCopyWith<$Res> get amountInr;

}
/// @nodoc
class _$NearbyPersonCopyWithImpl<$Res>
    implements $NearbyPersonCopyWith<$Res> {
  _$NearbyPersonCopyWithImpl(this._self, this._then);

  final NearbyPerson _self;
  final $Res Function(NearbyPerson) _then;

/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? intentId = null,Object? user = null,Object? mode = null,Object? platform = null,Object? samePlatform = null,Object? itemName = null,Object? amountInr = null,Object? cartValueInr = freezed,Object? freeDeliveryGapInr = freezed,Object? distanceM = null,Object? landmark = freezed,Object? circleName = freezed,Object? circleOnly = null,Object? womenOnly = null,Object? postedAt = null,Object? expiresAt = null,Object? additionalProperties = null,}) {
  return _then(NearbyPerson(
intentId: null == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as ObjectId,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,samePlatform: null == samePlatform ? _self.samePlatform : samePlatform // ignore: cast_nullable_to_non_nullable
as bool,itemName: null == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as Inr,cartValueInr: freezed == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int?,freeDeliveryGapInr: freezed == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int?,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,circleName: freezed == circleName ? _self.circleName : circleName // ignore: cast_nullable_to_non_nullable
as String?,circleOnly: null == circleOnly ? _self.circleOnly : circleOnly // ignore: cast_nullable_to_non_nullable
as bool,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,postedAt: null == postedAt ? _self.postedAt : postedAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get intentId {
  
  return $ObjectIdCopyWith<$Res>(_self.intentId, (value) {
    return _then(_self.copyWith(intentId: value));
  });
}/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicUserCopyWith<$Res> get user {
  
  return $PublicUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get amountInr {
  
  return $InrCopyWith<$Res>(_self.amountInr, (value) {
    return _then(_self.copyWith(amountInr: value));
  });
}
}


/// Adds pattern-matching-related methods to [NearbyPerson].
extension NearbyPersonPatterns on NearbyPerson {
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
