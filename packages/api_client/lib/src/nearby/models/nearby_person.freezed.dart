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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyPerson&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.intentId, _this.intentId) || other.intentId == _this.intentId)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.freeDeliveryGapInr, _this.freeDeliveryGapInr) || other.freeDeliveryGapInr == _this.freeDeliveryGapInr)&&(identical(other.closesMyGap, _this.closesMyGap) || other.closesMyGap == _this.closesMyGap)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.circleName, _this.circleName) || other.circleName == _this.circleName)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount)&&const DeepCollectionEquality().equals(other.memberFirstNames, _this.memberFirstNames)&&(identical(other.hasHost, _this.hasHost) || other.hasHost == _this.hasHost)&&(identical(other.postedAt, _this.postedAt) || other.postedAt == _this.postedAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as NearbyPerson;
  return Object.hash(runtimeType,_this.kind,_this.intentId,_this.platform,_this.cartValueInr,_this.freeDeliveryGapInr,_this.closesMyGap,_this.distanceM,_this.user,_this.landmark,_this.circleName,_this.groupId,_this.memberCount,const DeepCollectionEquality().hash(_this.memberFirstNames),_this.hasHost,_this.postedAt,_this.expiresAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as NearbyPerson;
  return 'NearbyPerson(kind: ${_this.kind}, intentId: ${_this.intentId}, platform: ${_this.platform}, cartValueInr: ${_this.cartValueInr}, freeDeliveryGapInr: ${_this.freeDeliveryGapInr}, closesMyGap: ${_this.closesMyGap}, distanceM: ${_this.distanceM}, user: ${_this.user}, landmark: ${_this.landmark}, circleName: ${_this.circleName}, groupId: ${_this.groupId}, memberCount: ${_this.memberCount}, memberFirstNames: ${_this.memberFirstNames}, hasHost: ${_this.hasHost}, postedAt: ${_this.postedAt}, expiresAt: ${_this.expiresAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $NearbyPersonCopyWith<$Res>  {
  factory $NearbyPersonCopyWith(NearbyPerson value, $Res Function(NearbyPerson) _then) = _$NearbyPersonCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_kind, toJson: NearbyPerson._write_kind) NearbyPersonKind kind,@JsonKey(required: true, fromJson: NearbyPerson._read_intentId, toJson: NearbyPerson._write_intentId) ObjectId intentId,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_platform, toJson: NearbyPerson._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_cartValueInr, toJson: NearbyPerson._write_cartValueInr) int cartValueInr,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_freeDeliveryGapInr, toJson: NearbyPerson._write_freeDeliveryGapInr) int freeDeliveryGapInr,@JsonKey(required: true, disallowNullValue: true) bool closesMyGap,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_distanceM, toJson: NearbyPerson._write_distanceM) int distanceM,@JsonKey(required: true) PublicUser? user,@JsonKey(required: true) String? landmark,@JsonKey(required: true) String? circleName,@JsonKey(required: true, fromJson: NearbyPerson._read_groupId, toJson: NearbyPerson._write_groupId) ObjectId? groupId,@JsonKey(required: true, fromJson: NearbyPerson._read_memberCount, toJson: NearbyPerson._write_memberCount) int? memberCount,@JsonKey(required: true, disallowNullValue: true) List<String> memberFirstNames,@JsonKey(required: true, disallowNullValue: true) bool hasHost,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_postedAt, toJson: NearbyPerson._write_postedAt) DateTime postedAt,@JsonKey(required: true, disallowNullValue: true, fromJson: NearbyPerson._read_expiresAt, toJson: NearbyPerson._write_expiresAt) DateTime expiresAt,@JsonKey(readValue: NearbyPerson._extras, fromJson: NearbyPerson._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get intentId;$PublicUserCopyWith<$Res>? get user;$ObjectIdCopyWith<$Res>? get groupId;

}
/// @nodoc
class _$NearbyPersonCopyWithImpl<$Res>
    implements $NearbyPersonCopyWith<$Res> {
  _$NearbyPersonCopyWithImpl(this._self, this._then);

  final NearbyPerson _self;
  final $Res Function(NearbyPerson) _then;

/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? intentId = null,Object? platform = null,Object? cartValueInr = null,Object? freeDeliveryGapInr = null,Object? closesMyGap = null,Object? distanceM = null,Object? user = freezed,Object? landmark = freezed,Object? circleName = freezed,Object? groupId = freezed,Object? memberCount = freezed,Object? memberFirstNames = null,Object? hasHost = null,Object? postedAt = null,Object? expiresAt = null,Object? additionalProperties = null,}) {
  return _then(NearbyPerson(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NearbyPersonKind,intentId: null == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as ObjectId,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,freeDeliveryGapInr: null == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int,closesMyGap: null == closesMyGap ? _self.closesMyGap : closesMyGap // ignore: cast_nullable_to_non_nullable
as bool,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,circleName: freezed == circleName ? _self.circleName : circleName // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,memberFirstNames: null == memberFirstNames ? _self.memberFirstNames : memberFirstNames // ignore: cast_nullable_to_non_nullable
as List<String>,hasHost: null == hasHost ? _self.hasHost : hasHost // ignore: cast_nullable_to_non_nullable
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
$PublicUserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $PublicUserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of NearbyPerson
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
