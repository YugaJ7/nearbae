// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'location_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LocationStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationStatus()';
}


}

/// @nodoc
class $LocationStatusCopyWith<$Res>  {
$LocationStatusCopyWith(LocationStatus _, $Res Function(LocationStatus) __);
}


/// Adds pattern-matching-related methods to [LocationStatus].
extension LocationStatusPatterns on LocationStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LocationIdle value)?  idle,TResult Function( LocationFixing value)?  fixing,TResult Function( LocationStatusFixed value)?  fixed,TResult Function( LocationStatusSaved value)?  saved,TResult Function( LocationStatusServiceOff value)?  serviceOff,TResult Function( LocationStatusDenied value)?  denied,TResult Function( LocationStatusDeniedForever value)?  deniedForever,TResult Function( LocationStatusTimeout value)?  timeout,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LocationIdle() when idle != null:
return idle(_that);case LocationFixing() when fixing != null:
return fixing(_that);case LocationStatusFixed() when fixed != null:
return fixed(_that);case LocationStatusSaved() when saved != null:
return saved(_that);case LocationStatusServiceOff() when serviceOff != null:
return serviceOff(_that);case LocationStatusDenied() when denied != null:
return denied(_that);case LocationStatusDeniedForever() when deniedForever != null:
return deniedForever(_that);case LocationStatusTimeout() when timeout != null:
return timeout(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LocationIdle value)  idle,required TResult Function( LocationFixing value)  fixing,required TResult Function( LocationStatusFixed value)  fixed,required TResult Function( LocationStatusSaved value)  saved,required TResult Function( LocationStatusServiceOff value)  serviceOff,required TResult Function( LocationStatusDenied value)  denied,required TResult Function( LocationStatusDeniedForever value)  deniedForever,required TResult Function( LocationStatusTimeout value)  timeout,}){
final _that = this;
switch (_that) {
case LocationIdle():
return idle(_that);case LocationFixing():
return fixing(_that);case LocationStatusFixed():
return fixed(_that);case LocationStatusSaved():
return saved(_that);case LocationStatusServiceOff():
return serviceOff(_that);case LocationStatusDenied():
return denied(_that);case LocationStatusDeniedForever():
return deniedForever(_that);case LocationStatusTimeout():
return timeout(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LocationIdle value)?  idle,TResult? Function( LocationFixing value)?  fixing,TResult? Function( LocationStatusFixed value)?  fixed,TResult? Function( LocationStatusSaved value)?  saved,TResult? Function( LocationStatusServiceOff value)?  serviceOff,TResult? Function( LocationStatusDenied value)?  denied,TResult? Function( LocationStatusDeniedForever value)?  deniedForever,TResult? Function( LocationStatusTimeout value)?  timeout,}){
final _that = this;
switch (_that) {
case LocationIdle() when idle != null:
return idle(_that);case LocationFixing() when fixing != null:
return fixing(_that);case LocationStatusFixed() when fixed != null:
return fixed(_that);case LocationStatusSaved() when saved != null:
return saved(_that);case LocationStatusServiceOff() when serviceOff != null:
return serviceOff(_that);case LocationStatusDenied() when denied != null:
return denied(_that);case LocationStatusDeniedForever() when deniedForever != null:
return deniedForever(_that);case LocationStatusTimeout() when timeout != null:
return timeout(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  fixing,TResult Function( GeoPoint point)?  fixed,TResult Function( SavedLocation location)?  saved,TResult Function()?  serviceOff,TResult Function()?  denied,TResult Function()?  deniedForever,TResult Function()?  timeout,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LocationIdle() when idle != null:
return idle();case LocationFixing() when fixing != null:
return fixing();case LocationStatusFixed() when fixed != null:
return fixed(_that.point);case LocationStatusSaved() when saved != null:
return saved(_that.location);case LocationStatusServiceOff() when serviceOff != null:
return serviceOff();case LocationStatusDenied() when denied != null:
return denied();case LocationStatusDeniedForever() when deniedForever != null:
return deniedForever();case LocationStatusTimeout() when timeout != null:
return timeout();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  fixing,required TResult Function( GeoPoint point)  fixed,required TResult Function( SavedLocation location)  saved,required TResult Function()  serviceOff,required TResult Function()  denied,required TResult Function()  deniedForever,required TResult Function()  timeout,}) {final _that = this;
switch (_that) {
case LocationIdle():
return idle();case LocationFixing():
return fixing();case LocationStatusFixed():
return fixed(_that.point);case LocationStatusSaved():
return saved(_that.location);case LocationStatusServiceOff():
return serviceOff();case LocationStatusDenied():
return denied();case LocationStatusDeniedForever():
return deniedForever();case LocationStatusTimeout():
return timeout();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  fixing,TResult? Function( GeoPoint point)?  fixed,TResult? Function( SavedLocation location)?  saved,TResult? Function()?  serviceOff,TResult? Function()?  denied,TResult? Function()?  deniedForever,TResult? Function()?  timeout,}) {final _that = this;
switch (_that) {
case LocationIdle() when idle != null:
return idle();case LocationFixing() when fixing != null:
return fixing();case LocationStatusFixed() when fixed != null:
return fixed(_that.point);case LocationStatusSaved() when saved != null:
return saved(_that.location);case LocationStatusServiceOff() when serviceOff != null:
return serviceOff();case LocationStatusDenied() when denied != null:
return denied();case LocationStatusDeniedForever() when deniedForever != null:
return deniedForever();case LocationStatusTimeout() when timeout != null:
return timeout();case _:
  return null;

}
}

}

/// @nodoc


class LocationIdle implements LocationStatus {
  const LocationIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationStatus.idle()';
}


}




/// @nodoc


class LocationFixing implements LocationStatus {
  const LocationFixing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationFixing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationStatus.fixing()';
}


}




/// @nodoc


class LocationStatusFixed implements LocationStatus {
  const LocationStatusFixed(this.point);
  

 final  GeoPoint point;

/// Create a copy of LocationStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocationStatusFixedCopyWith<LocationStatusFixed> get copyWith => _$LocationStatusFixedCopyWithImpl<LocationStatusFixed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationStatusFixed&&(identical(other.point, point) || other.point == point));
}


@override
int get hashCode {
    return Object.hash(runtimeType,point);
}

@override
String toString() {
    return 'LocationStatus.fixed(point: $point)';
}


}

/// @nodoc
abstract mixin class $LocationStatusFixedCopyWith<$Res> implements $LocationStatusCopyWith<$Res> {
  factory $LocationStatusFixedCopyWith(LocationStatusFixed value, $Res Function(LocationStatusFixed) _then) = _$LocationStatusFixedCopyWithImpl;
@useResult
$Res call({
 GeoPoint point
});




}
/// @nodoc
class _$LocationStatusFixedCopyWithImpl<$Res>
    implements $LocationStatusFixedCopyWith<$Res> {
  _$LocationStatusFixedCopyWithImpl(this._self, this._then);

  final LocationStatusFixed _self;
  final $Res Function(LocationStatusFixed) _then;

/// Create a copy of LocationStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? point = null,}) {
  return _then(LocationStatusFixed(
null == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as GeoPoint,
  ));
}


}

/// @nodoc


class LocationStatusSaved implements LocationStatus {
  const LocationStatusSaved(this.location);
  

 final  SavedLocation location;

/// Create a copy of LocationStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocationStatusSavedCopyWith<LocationStatusSaved> get copyWith => _$LocationStatusSavedCopyWithImpl<LocationStatusSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationStatusSaved&&(identical(other.location, location) || other.location == location));
}


@override
int get hashCode {
    return Object.hash(runtimeType,location);
}

@override
String toString() {
    return 'LocationStatus.saved(location: $location)';
}


}

/// @nodoc
abstract mixin class $LocationStatusSavedCopyWith<$Res> implements $LocationStatusCopyWith<$Res> {
  factory $LocationStatusSavedCopyWith(LocationStatusSaved value, $Res Function(LocationStatusSaved) _then) = _$LocationStatusSavedCopyWithImpl;
@useResult
$Res call({
 SavedLocation location
});


$SavedLocationCopyWith<$Res> get location;

}
/// @nodoc
class _$LocationStatusSavedCopyWithImpl<$Res>
    implements $LocationStatusSavedCopyWith<$Res> {
  _$LocationStatusSavedCopyWithImpl(this._self, this._then);

  final LocationStatusSaved _self;
  final $Res Function(LocationStatusSaved) _then;

/// Create a copy of LocationStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? location = null,}) {
  return _then(LocationStatusSaved(
null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as SavedLocation,
  ));
}

/// Create a copy of LocationStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedLocationCopyWith<$Res> get location {
  
  return $SavedLocationCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}

/// @nodoc


class LocationStatusServiceOff implements LocationStatus {
  const LocationStatusServiceOff();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationStatusServiceOff);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationStatus.serviceOff()';
}


}




/// @nodoc


class LocationStatusDenied implements LocationStatus {
  const LocationStatusDenied();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationStatusDenied);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationStatus.denied()';
}


}




/// @nodoc


class LocationStatusDeniedForever implements LocationStatus {
  const LocationStatusDeniedForever();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationStatusDeniedForever);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationStatus.deniedForever()';
}


}




/// @nodoc


class LocationStatusTimeout implements LocationStatus {
  const LocationStatusTimeout();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationStatusTimeout);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocationStatus.timeout()';
}


}




/// @nodoc
mixin _$LocationState {

 SavedLocation? get savedLocation; GeoPoint? get pendingPoint; String get landmark; bool get skipped; LocationStatus get status;
/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocationStateCopyWith<LocationState> get copyWith => _$LocationStateCopyWithImpl<LocationState>(this as LocationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LocationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationState&&(identical(other.savedLocation, _this.savedLocation) || other.savedLocation == _this.savedLocation)&&(identical(other.pendingPoint, _this.pendingPoint) || other.pendingPoint == _this.pendingPoint)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.skipped, _this.skipped) || other.skipped == _this.skipped)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as LocationState;
  return Object.hash(runtimeType,_this.savedLocation,_this.pendingPoint,_this.landmark,_this.skipped,_this.status);
}



}

/// @nodoc
abstract mixin class $LocationStateCopyWith<$Res>  {
  factory $LocationStateCopyWith(LocationState value, $Res Function(LocationState) _then) = _$LocationStateCopyWithImpl;
@useResult
$Res call({
 SavedLocation? savedLocation, GeoPoint? pendingPoint, String landmark, bool skipped, LocationStatus status
});


$SavedLocationCopyWith<$Res>? get savedLocation;$LocationStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$LocationStateCopyWithImpl<$Res>
    implements $LocationStateCopyWith<$Res> {
  _$LocationStateCopyWithImpl(this._self, this._then);

  final LocationState _self;
  final $Res Function(LocationState) _then;

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? savedLocation = freezed,Object? pendingPoint = freezed,Object? landmark = null,Object? skipped = null,Object? status = null,}) {
  return _then(LocationState(
savedLocation: freezed == savedLocation ? _self.savedLocation : savedLocation // ignore: cast_nullable_to_non_nullable
as SavedLocation?,pendingPoint: freezed == pendingPoint ? _self.pendingPoint : pendingPoint // ignore: cast_nullable_to_non_nullable
as GeoPoint?,landmark: null == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LocationStatus,
  ));
}
/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedLocationCopyWith<$Res>? get savedLocation {
    if (_self.savedLocation == null) {
    return null;
  }

  return $SavedLocationCopyWith<$Res>(_self.savedLocation!, (value) {
    return _then(_self.copyWith(savedLocation: value));
  });
}/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocationStatusCopyWith<$Res> get status {
  
  return $LocationStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// Adds pattern-matching-related methods to [LocationState].
extension LocationStatePatterns on LocationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LocationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LocationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LocationState value)  $default,){
final _that = this;
switch (_that) {
case _LocationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LocationState value)?  $default,){
final _that = this;
switch (_that) {
case _LocationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SavedLocation? savedLocation,  GeoPoint? pendingPoint,  String landmark,  bool skipped,  LocationStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LocationState() when $default != null:
return $default(_that.savedLocation,_that.pendingPoint,_that.landmark,_that.skipped,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SavedLocation? savedLocation,  GeoPoint? pendingPoint,  String landmark,  bool skipped,  LocationStatus status)  $default,) {final _that = this;
switch (_that) {
case _LocationState():
return $default(_that.savedLocation,_that.pendingPoint,_that.landmark,_that.skipped,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SavedLocation? savedLocation,  GeoPoint? pendingPoint,  String landmark,  bool skipped,  LocationStatus status)?  $default,) {final _that = this;
switch (_that) {
case _LocationState() when $default != null:
return $default(_that.savedLocation,_that.pendingPoint,_that.landmark,_that.skipped,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _LocationState extends LocationState {
  const _LocationState({this.savedLocation, this.pendingPoint, this.landmark = '', this.skipped = false, this.status = const LocationStatus.idle()}): super._();
  

@override final  SavedLocation? savedLocation;
@override final  GeoPoint? pendingPoint;
@override@JsonKey() final  String landmark;
@override@JsonKey() final  bool skipped;
@override@JsonKey() final  LocationStatus status;

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocationStateCopyWith<_LocationState> get copyWith => __$LocationStateCopyWithImpl<_LocationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationState&&(identical(other.savedLocation, savedLocation) || other.savedLocation == savedLocation)&&(identical(other.pendingPoint, pendingPoint) || other.pendingPoint == pendingPoint)&&(identical(other.landmark, landmark) || other.landmark == landmark)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,savedLocation,pendingPoint,landmark,skipped,status);
}



}

/// @nodoc
abstract mixin class _$LocationStateCopyWith<$Res> implements $LocationStateCopyWith<$Res> {
  factory _$LocationStateCopyWith(_LocationState value, $Res Function(_LocationState) _then) = __$LocationStateCopyWithImpl;
@override @useResult
$Res call({
 SavedLocation? savedLocation, GeoPoint? pendingPoint, String landmark, bool skipped, LocationStatus status
});


@override $SavedLocationCopyWith<$Res>? get savedLocation;@override $LocationStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$LocationStateCopyWithImpl<$Res>
    implements _$LocationStateCopyWith<$Res> {
  __$LocationStateCopyWithImpl(this._self, this._then);

  final _LocationState _self;
  final $Res Function(_LocationState) _then;

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? savedLocation = freezed,Object? pendingPoint = freezed,Object? landmark = null,Object? skipped = null,Object? status = null,}) {
  return _then(_LocationState(
savedLocation: freezed == savedLocation ? _self.savedLocation : savedLocation // ignore: cast_nullable_to_non_nullable
as SavedLocation?,pendingPoint: freezed == pendingPoint ? _self.pendingPoint : pendingPoint // ignore: cast_nullable_to_non_nullable
as GeoPoint?,landmark: null == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LocationStatus,
  ));
}

/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedLocationCopyWith<$Res>? get savedLocation {
    if (_self.savedLocation == null) {
    return null;
  }

  return $SavedLocationCopyWith<$Res>(_self.savedLocation!, (value) {
    return _then(_self.copyWith(savedLocation: value));
  });
}/// Create a copy of LocationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocationStatusCopyWith<$Res> get status {
  
  return $LocationStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

// dart format on
