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
mixin _$LiveIntent {

 String get id; DeliveryPlatform get platform; int get cartValueInr; int get freeDeliveryGapInr; RadiusM get radiusM; IntentStatus get status; int get renewCount; DateTime get expiresAt; DateTime get createdAt; String? get groupId; String? get landmark;
/// Create a copy of LiveIntent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveIntentCopyWith<LiveIntent> get copyWith => _$LiveIntentCopyWithImpl<LiveIntent>(this as LiveIntent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveIntent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.freeDeliveryGapInr, _this.freeDeliveryGapInr) || other.freeDeliveryGapInr == _this.freeDeliveryGapInr)&&(identical(other.radiusM, _this.radiusM) || other.radiusM == _this.radiusM)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.renewCount, _this.renewCount) || other.renewCount == _this.renewCount)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark));
}


@override
int get hashCode {
  final _this = this as LiveIntent;
  return Object.hash(runtimeType,_this.id,_this.platform,_this.cartValueInr,_this.freeDeliveryGapInr,_this.radiusM,_this.status,_this.renewCount,_this.expiresAt,_this.createdAt,_this.groupId,_this.landmark);
}

@override
String toString() {
  final _this = this as LiveIntent;
  return 'LiveIntent(id: ${_this.id}, platform: ${_this.platform}, cartValueInr: ${_this.cartValueInr}, freeDeliveryGapInr: ${_this.freeDeliveryGapInr}, radiusM: ${_this.radiusM}, status: ${_this.status}, renewCount: ${_this.renewCount}, expiresAt: ${_this.expiresAt}, createdAt: ${_this.createdAt}, groupId: ${_this.groupId}, landmark: ${_this.landmark})';
}


}

/// @nodoc
abstract mixin class $LiveIntentCopyWith<$Res>  {
  factory $LiveIntentCopyWith(LiveIntent value, $Res Function(LiveIntent) _then) = _$LiveIntentCopyWithImpl;
@useResult
$Res call({
 String id, DeliveryPlatform platform, int cartValueInr, int freeDeliveryGapInr, RadiusM radiusM, IntentStatus status, int renewCount, DateTime expiresAt, DateTime createdAt, String? groupId, String? landmark
});




}
/// @nodoc
class _$LiveIntentCopyWithImpl<$Res>
    implements $LiveIntentCopyWith<$Res> {
  _$LiveIntentCopyWithImpl(this._self, this._then);

  final LiveIntent _self;
  final $Res Function(LiveIntent) _then;

/// Create a copy of LiveIntent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? platform = null,Object? cartValueInr = null,Object? freeDeliveryGapInr = null,Object? radiusM = null,Object? status = null,Object? renewCount = null,Object? expiresAt = null,Object? createdAt = null,Object? groupId = freezed,Object? landmark = freezed,}) {
  return _then(LiveIntent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,freeDeliveryGapInr: null == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IntentStatus,renewCount: null == renewCount ? _self.renewCount : renewCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveIntent].
extension LiveIntentPatterns on LiveIntent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveIntent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveIntent() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveIntent value)  $default,){
final _that = this;
switch (_that) {
case _LiveIntent():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveIntent value)?  $default,){
final _that = this;
switch (_that) {
case _LiveIntent() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  RadiusM radiusM,  IntentStatus status,  int renewCount,  DateTime expiresAt,  DateTime createdAt,  String? groupId,  String? landmark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveIntent() when $default != null:
return $default(_that.id,_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.radiusM,_that.status,_that.renewCount,_that.expiresAt,_that.createdAt,_that.groupId,_that.landmark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  RadiusM radiusM,  IntentStatus status,  int renewCount,  DateTime expiresAt,  DateTime createdAt,  String? groupId,  String? landmark)  $default,) {final _that = this;
switch (_that) {
case _LiveIntent():
return $default(_that.id,_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.radiusM,_that.status,_that.renewCount,_that.expiresAt,_that.createdAt,_that.groupId,_that.landmark);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  RadiusM radiusM,  IntentStatus status,  int renewCount,  DateTime expiresAt,  DateTime createdAt,  String? groupId,  String? landmark)?  $default,) {final _that = this;
switch (_that) {
case _LiveIntent() when $default != null:
return $default(_that.id,_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.radiusM,_that.status,_that.renewCount,_that.expiresAt,_that.createdAt,_that.groupId,_that.landmark);case _:
  return null;

}
}

}

/// @nodoc


class _LiveIntent implements LiveIntent {
  const _LiveIntent({required this.id, required this.platform, required this.cartValueInr, required this.freeDeliveryGapInr, required this.radiusM, required this.status, required this.renewCount, required this.expiresAt, required this.createdAt, this.groupId, this.landmark});
  

@override final  String id;
@override final  DeliveryPlatform platform;
@override final  int cartValueInr;
@override final  int freeDeliveryGapInr;
@override final  RadiusM radiusM;
@override final  IntentStatus status;
@override final  int renewCount;
@override final  DateTime expiresAt;
@override final  DateTime createdAt;
@override final  String? groupId;
@override final  String? landmark;

/// Create a copy of LiveIntent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveIntentCopyWith<_LiveIntent> get copyWith => __$LiveIntentCopyWithImpl<_LiveIntent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveIntent&&(identical(other.id, id) || other.id == id)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.cartValueInr, cartValueInr) || other.cartValueInr == cartValueInr)&&(identical(other.freeDeliveryGapInr, freeDeliveryGapInr) || other.freeDeliveryGapInr == freeDeliveryGapInr)&&(identical(other.radiusM, radiusM) || other.radiusM == radiusM)&&(identical(other.status, status) || other.status == status)&&(identical(other.renewCount, renewCount) || other.renewCount == renewCount)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.landmark, landmark) || other.landmark == landmark));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,platform,cartValueInr,freeDeliveryGapInr,radiusM,status,renewCount,expiresAt,createdAt,groupId,landmark);
}

@override
String toString() {
    return 'LiveIntent(id: $id, platform: $platform, cartValueInr: $cartValueInr, freeDeliveryGapInr: $freeDeliveryGapInr, radiusM: $radiusM, status: $status, renewCount: $renewCount, expiresAt: $expiresAt, createdAt: $createdAt, groupId: $groupId, landmark: $landmark)';
}


}

/// @nodoc
abstract mixin class _$LiveIntentCopyWith<$Res> implements $LiveIntentCopyWith<$Res> {
  factory _$LiveIntentCopyWith(_LiveIntent value, $Res Function(_LiveIntent) _then) = __$LiveIntentCopyWithImpl;
@override @useResult
$Res call({
 String id, DeliveryPlatform platform, int cartValueInr, int freeDeliveryGapInr, RadiusM radiusM, IntentStatus status, int renewCount, DateTime expiresAt, DateTime createdAt, String? groupId, String? landmark
});




}
/// @nodoc
class __$LiveIntentCopyWithImpl<$Res>
    implements _$LiveIntentCopyWith<$Res> {
  __$LiveIntentCopyWithImpl(this._self, this._then);

  final _LiveIntent _self;
  final $Res Function(_LiveIntent) _then;

/// Create a copy of LiveIntent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? platform = null,Object? cartValueInr = null,Object? freeDeliveryGapInr = null,Object? radiusM = null,Object? status = null,Object? renewCount = null,Object? expiresAt = null,Object? createdAt = null,Object? groupId = freezed,Object? landmark = freezed,}) {
  return _then(_LiveIntent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,freeDeliveryGapInr: null == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IntentStatus,renewCount: null == renewCount ? _self.renewCount : renewCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$IntentDraft {

 DeliveryPlatform get platform; int get cartValueInr; int get freeDeliveryGapInr; RadiusM get radiusM; GeoPoint get location; String? get landmark;
/// Create a copy of IntentDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IntentDraftCopyWith<IntentDraft> get copyWith => _$IntentDraftCopyWithImpl<IntentDraft>(this as IntentDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IntentDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IntentDraft&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.freeDeliveryGapInr, _this.freeDeliveryGapInr) || other.freeDeliveryGapInr == _this.freeDeliveryGapInr)&&(identical(other.radiusM, _this.radiusM) || other.radiusM == _this.radiusM)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark));
}


@override
int get hashCode {
  final _this = this as IntentDraft;
  return Object.hash(runtimeType,_this.platform,_this.cartValueInr,_this.freeDeliveryGapInr,_this.radiusM,_this.location,_this.landmark);
}

@override
String toString() {
  final _this = this as IntentDraft;
  return 'IntentDraft(platform: ${_this.platform}, cartValueInr: ${_this.cartValueInr}, freeDeliveryGapInr: ${_this.freeDeliveryGapInr}, radiusM: ${_this.radiusM}, location: ${_this.location}, landmark: ${_this.landmark})';
}


}

/// @nodoc
abstract mixin class $IntentDraftCopyWith<$Res>  {
  factory $IntentDraftCopyWith(IntentDraft value, $Res Function(IntentDraft) _then) = _$IntentDraftCopyWithImpl;
@useResult
$Res call({
 DeliveryPlatform platform, int cartValueInr, int freeDeliveryGapInr, RadiusM radiusM, GeoPoint location, String? landmark
});




}
/// @nodoc
class _$IntentDraftCopyWithImpl<$Res>
    implements $IntentDraftCopyWith<$Res> {
  _$IntentDraftCopyWithImpl(this._self, this._then);

  final IntentDraft _self;
  final $Res Function(IntentDraft) _then;

/// Create a copy of IntentDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? platform = null,Object? cartValueInr = null,Object? freeDeliveryGapInr = null,Object? radiusM = null,Object? location = null,Object? landmark = freezed,}) {
  return _then(IntentDraft(
platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,freeDeliveryGapInr: null == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPoint,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [IntentDraft].
extension IntentDraftPatterns on IntentDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IntentDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IntentDraft() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IntentDraft value)  $default,){
final _that = this;
switch (_that) {
case _IntentDraft():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IntentDraft value)?  $default,){
final _that = this;
switch (_that) {
case _IntentDraft() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  RadiusM radiusM,  GeoPoint location,  String? landmark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IntentDraft() when $default != null:
return $default(_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.radiusM,_that.location,_that.landmark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  RadiusM radiusM,  GeoPoint location,  String? landmark)  $default,) {final _that = this;
switch (_that) {
case _IntentDraft():
return $default(_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.radiusM,_that.location,_that.landmark);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  RadiusM radiusM,  GeoPoint location,  String? landmark)?  $default,) {final _that = this;
switch (_that) {
case _IntentDraft() when $default != null:
return $default(_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.radiusM,_that.location,_that.landmark);case _:
  return null;

}
}

}

/// @nodoc


class _IntentDraft implements IntentDraft {
  const _IntentDraft({required this.platform, required this.cartValueInr, required this.freeDeliveryGapInr, required this.radiusM, required this.location, this.landmark});
  

@override final  DeliveryPlatform platform;
@override final  int cartValueInr;
@override final  int freeDeliveryGapInr;
@override final  RadiusM radiusM;
@override final  GeoPoint location;
@override final  String? landmark;

/// Create a copy of IntentDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IntentDraftCopyWith<_IntentDraft> get copyWith => __$IntentDraftCopyWithImpl<_IntentDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IntentDraft&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.cartValueInr, cartValueInr) || other.cartValueInr == cartValueInr)&&(identical(other.freeDeliveryGapInr, freeDeliveryGapInr) || other.freeDeliveryGapInr == freeDeliveryGapInr)&&(identical(other.radiusM, radiusM) || other.radiusM == radiusM)&&(identical(other.location, location) || other.location == location)&&(identical(other.landmark, landmark) || other.landmark == landmark));
}


@override
int get hashCode {
    return Object.hash(runtimeType,platform,cartValueInr,freeDeliveryGapInr,radiusM,location,landmark);
}

@override
String toString() {
    return 'IntentDraft(platform: $platform, cartValueInr: $cartValueInr, freeDeliveryGapInr: $freeDeliveryGapInr, radiusM: $radiusM, location: $location, landmark: $landmark)';
}


}

/// @nodoc
abstract mixin class _$IntentDraftCopyWith<$Res> implements $IntentDraftCopyWith<$Res> {
  factory _$IntentDraftCopyWith(_IntentDraft value, $Res Function(_IntentDraft) _then) = __$IntentDraftCopyWithImpl;
@override @useResult
$Res call({
 DeliveryPlatform platform, int cartValueInr, int freeDeliveryGapInr, RadiusM radiusM, GeoPoint location, String? landmark
});




}
/// @nodoc
class __$IntentDraftCopyWithImpl<$Res>
    implements _$IntentDraftCopyWith<$Res> {
  __$IntentDraftCopyWithImpl(this._self, this._then);

  final _IntentDraft _self;
  final $Res Function(_IntentDraft) _then;

/// Create a copy of IntentDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? platform = null,Object? cartValueInr = null,Object? freeDeliveryGapInr = null,Object? radiusM = null,Object? location = null,Object? landmark = freezed,}) {
  return _then(_IntentDraft(
platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,freeDeliveryGapInr: null == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPoint,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
