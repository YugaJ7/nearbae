// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_circle_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestCircleStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCircleStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestCircleStatus()';
}


}

/// @nodoc
class $RequestCircleStatusCopyWith<$Res>  {
$RequestCircleStatusCopyWith(RequestCircleStatus _, $Res Function(RequestCircleStatus) __);
}


/// Adds pattern-matching-related methods to [RequestCircleStatus].
extension RequestCircleStatusPatterns on RequestCircleStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RequestCircleEditing value)?  editing,TResult Function( RequestCircleFixingLocation value)?  fixingLocation,TResult Function( RequestCircleSubmitting value)?  submitting,TResult Function( RequestCircleCreated value)?  created,TResult Function( RequestCircleThrottled value)?  throttled,TResult Function( RequestCircleFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RequestCircleEditing() when editing != null:
return editing(_that);case RequestCircleFixingLocation() when fixingLocation != null:
return fixingLocation(_that);case RequestCircleSubmitting() when submitting != null:
return submitting(_that);case RequestCircleCreated() when created != null:
return created(_that);case RequestCircleThrottled() when throttled != null:
return throttled(_that);case RequestCircleFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RequestCircleEditing value)  editing,required TResult Function( RequestCircleFixingLocation value)  fixingLocation,required TResult Function( RequestCircleSubmitting value)  submitting,required TResult Function( RequestCircleCreated value)  created,required TResult Function( RequestCircleThrottled value)  throttled,required TResult Function( RequestCircleFailure value)  failure,}){
final _that = this;
switch (_that) {
case RequestCircleEditing():
return editing(_that);case RequestCircleFixingLocation():
return fixingLocation(_that);case RequestCircleSubmitting():
return submitting(_that);case RequestCircleCreated():
return created(_that);case RequestCircleThrottled():
return throttled(_that);case RequestCircleFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RequestCircleEditing value)?  editing,TResult? Function( RequestCircleFixingLocation value)?  fixingLocation,TResult? Function( RequestCircleSubmitting value)?  submitting,TResult? Function( RequestCircleCreated value)?  created,TResult? Function( RequestCircleThrottled value)?  throttled,TResult? Function( RequestCircleFailure value)?  failure,}){
final _that = this;
switch (_that) {
case RequestCircleEditing() when editing != null:
return editing(_that);case RequestCircleFixingLocation() when fixingLocation != null:
return fixingLocation(_that);case RequestCircleSubmitting() when submitting != null:
return submitting(_that);case RequestCircleCreated() when created != null:
return created(_that);case RequestCircleThrottled() when throttled != null:
return throttled(_that);case RequestCircleFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  editing,TResult Function()?  fixingLocation,TResult Function()?  submitting,TResult Function( MyCircle circle)?  created,TResult Function( AppFailure failure)?  throttled,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RequestCircleEditing() when editing != null:
return editing();case RequestCircleFixingLocation() when fixingLocation != null:
return fixingLocation();case RequestCircleSubmitting() when submitting != null:
return submitting();case RequestCircleCreated() when created != null:
return created(_that.circle);case RequestCircleThrottled() when throttled != null:
return throttled(_that.failure);case RequestCircleFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  editing,required TResult Function()  fixingLocation,required TResult Function()  submitting,required TResult Function( MyCircle circle)  created,required TResult Function( AppFailure failure)  throttled,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case RequestCircleEditing():
return editing();case RequestCircleFixingLocation():
return fixingLocation();case RequestCircleSubmitting():
return submitting();case RequestCircleCreated():
return created(_that.circle);case RequestCircleThrottled():
return throttled(_that.failure);case RequestCircleFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  editing,TResult? Function()?  fixingLocation,TResult? Function()?  submitting,TResult? Function( MyCircle circle)?  created,TResult? Function( AppFailure failure)?  throttled,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case RequestCircleEditing() when editing != null:
return editing();case RequestCircleFixingLocation() when fixingLocation != null:
return fixingLocation();case RequestCircleSubmitting() when submitting != null:
return submitting();case RequestCircleCreated() when created != null:
return created(_that.circle);case RequestCircleThrottled() when throttled != null:
return throttled(_that.failure);case RequestCircleFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class RequestCircleEditing implements RequestCircleStatus {
  const RequestCircleEditing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCircleEditing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestCircleStatus.editing()';
}


}




/// @nodoc


class RequestCircleFixingLocation implements RequestCircleStatus {
  const RequestCircleFixingLocation();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCircleFixingLocation);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestCircleStatus.fixingLocation()';
}


}




/// @nodoc


class RequestCircleSubmitting implements RequestCircleStatus {
  const RequestCircleSubmitting();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCircleSubmitting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestCircleStatus.submitting()';
}


}




/// @nodoc


class RequestCircleCreated implements RequestCircleStatus {
  const RequestCircleCreated(this.circle);
  

 final  MyCircle circle;

/// Create a copy of RequestCircleStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestCircleCreatedCopyWith<RequestCircleCreated> get copyWith => _$RequestCircleCreatedCopyWithImpl<RequestCircleCreated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCircleCreated&&(identical(other.circle, circle) || other.circle == circle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,circle);
}

@override
String toString() {
    return 'RequestCircleStatus.created(circle: $circle)';
}


}

/// @nodoc
abstract mixin class $RequestCircleCreatedCopyWith<$Res> implements $RequestCircleStatusCopyWith<$Res> {
  factory $RequestCircleCreatedCopyWith(RequestCircleCreated value, $Res Function(RequestCircleCreated) _then) = _$RequestCircleCreatedCopyWithImpl;
@useResult
$Res call({
 MyCircle circle
});


$MyCircleCopyWith<$Res> get circle;

}
/// @nodoc
class _$RequestCircleCreatedCopyWithImpl<$Res>
    implements $RequestCircleCreatedCopyWith<$Res> {
  _$RequestCircleCreatedCopyWithImpl(this._self, this._then);

  final RequestCircleCreated _self;
  final $Res Function(RequestCircleCreated) _then;

/// Create a copy of RequestCircleStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? circle = null,}) {
  return _then(RequestCircleCreated(
null == circle ? _self.circle : circle // ignore: cast_nullable_to_non_nullable
as MyCircle,
  ));
}

/// Create a copy of RequestCircleStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyCircleCopyWith<$Res> get circle {
  
  return $MyCircleCopyWith<$Res>(_self.circle, (value) {
    return _then(_self.copyWith(circle: value));
  });
}
}

/// @nodoc


class RequestCircleThrottled implements RequestCircleStatus {
  const RequestCircleThrottled(this.failure);
  

 final  AppFailure failure;

/// Create a copy of RequestCircleStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestCircleThrottledCopyWith<RequestCircleThrottled> get copyWith => _$RequestCircleThrottledCopyWithImpl<RequestCircleThrottled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCircleThrottled&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'RequestCircleStatus.throttled(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RequestCircleThrottledCopyWith<$Res> implements $RequestCircleStatusCopyWith<$Res> {
  factory $RequestCircleThrottledCopyWith(RequestCircleThrottled value, $Res Function(RequestCircleThrottled) _then) = _$RequestCircleThrottledCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$RequestCircleThrottledCopyWithImpl<$Res>
    implements $RequestCircleThrottledCopyWith<$Res> {
  _$RequestCircleThrottledCopyWithImpl(this._self, this._then);

  final RequestCircleThrottled _self;
  final $Res Function(RequestCircleThrottled) _then;

/// Create a copy of RequestCircleStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(RequestCircleThrottled(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class RequestCircleFailure implements RequestCircleStatus {
  const RequestCircleFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of RequestCircleStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestCircleFailureCopyWith<RequestCircleFailure> get copyWith => _$RequestCircleFailureCopyWithImpl<RequestCircleFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCircleFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'RequestCircleStatus.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RequestCircleFailureCopyWith<$Res> implements $RequestCircleStatusCopyWith<$Res> {
  factory $RequestCircleFailureCopyWith(RequestCircleFailure value, $Res Function(RequestCircleFailure) _then) = _$RequestCircleFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$RequestCircleFailureCopyWithImpl<$Res>
    implements $RequestCircleFailureCopyWith<$Res> {
  _$RequestCircleFailureCopyWithImpl(this._self, this._then);

  final RequestCircleFailure _self;
  final $Res Function(RequestCircleFailure) _then;

/// Create a copy of RequestCircleStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(RequestCircleFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc
mixin _$RequestCircleState {

 String get name; CircleType get type; String get city; String get landmark; bool get womenOnly; GeoPoint? get point; LocationFix? get locationIssue; bool get showErrors; RequestCircleStatus get status;
/// Create a copy of RequestCircleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestCircleStateCopyWith<RequestCircleState> get copyWith => _$RequestCircleStateCopyWithImpl<RequestCircleState>(this as RequestCircleState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestCircleState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCircleState&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly)&&(identical(other.point, _this.point) || other.point == _this.point)&&(identical(other.locationIssue, _this.locationIssue) || other.locationIssue == _this.locationIssue)&&(identical(other.showErrors, _this.showErrors) || other.showErrors == _this.showErrors)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as RequestCircleState;
  return Object.hash(runtimeType,_this.name,_this.type,_this.city,_this.landmark,_this.womenOnly,_this.point,_this.locationIssue,_this.showErrors,_this.status);
}

@override
String toString() {
  final _this = this as RequestCircleState;
  return 'RequestCircleState(name: ${_this.name}, type: ${_this.type}, city: ${_this.city}, landmark: ${_this.landmark}, womenOnly: ${_this.womenOnly}, point: ${_this.point}, locationIssue: ${_this.locationIssue}, showErrors: ${_this.showErrors}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $RequestCircleStateCopyWith<$Res>  {
  factory $RequestCircleStateCopyWith(RequestCircleState value, $Res Function(RequestCircleState) _then) = _$RequestCircleStateCopyWithImpl;
@useResult
$Res call({
 String name, CircleType type, String city, String landmark, bool womenOnly, GeoPoint? point, LocationFix? locationIssue, bool showErrors, RequestCircleStatus status
});


$RequestCircleStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$RequestCircleStateCopyWithImpl<$Res>
    implements $RequestCircleStateCopyWith<$Res> {
  _$RequestCircleStateCopyWithImpl(this._self, this._then);

  final RequestCircleState _self;
  final $Res Function(RequestCircleState) _then;

/// Create a copy of RequestCircleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? type = null,Object? city = null,Object? landmark = null,Object? womenOnly = null,Object? point = freezed,Object? locationIssue = freezed,Object? showErrors = null,Object? status = null,}) {
  return _then(RequestCircleState(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CircleType,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,landmark: null == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,point: freezed == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as GeoPoint?,locationIssue: freezed == locationIssue ? _self.locationIssue : locationIssue // ignore: cast_nullable_to_non_nullable
as LocationFix?,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestCircleStatus,
  ));
}
/// Create a copy of RequestCircleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestCircleStatusCopyWith<$Res> get status {
  
  return $RequestCircleStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// Adds pattern-matching-related methods to [RequestCircleState].
extension RequestCircleStatePatterns on RequestCircleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestCircleState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestCircleState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestCircleState value)  $default,){
final _that = this;
switch (_that) {
case _RequestCircleState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestCircleState value)?  $default,){
final _that = this;
switch (_that) {
case _RequestCircleState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  CircleType type,  String city,  String landmark,  bool womenOnly,  GeoPoint? point,  LocationFix? locationIssue,  bool showErrors,  RequestCircleStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestCircleState() when $default != null:
return $default(_that.name,_that.type,_that.city,_that.landmark,_that.womenOnly,_that.point,_that.locationIssue,_that.showErrors,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  CircleType type,  String city,  String landmark,  bool womenOnly,  GeoPoint? point,  LocationFix? locationIssue,  bool showErrors,  RequestCircleStatus status)  $default,) {final _that = this;
switch (_that) {
case _RequestCircleState():
return $default(_that.name,_that.type,_that.city,_that.landmark,_that.womenOnly,_that.point,_that.locationIssue,_that.showErrors,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  CircleType type,  String city,  String landmark,  bool womenOnly,  GeoPoint? point,  LocationFix? locationIssue,  bool showErrors,  RequestCircleStatus status)?  $default,) {final _that = this;
switch (_that) {
case _RequestCircleState() when $default != null:
return $default(_that.name,_that.type,_that.city,_that.landmark,_that.womenOnly,_that.point,_that.locationIssue,_that.showErrors,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _RequestCircleState extends RequestCircleState {
  const _RequestCircleState({this.name = '', this.type = CircleType.hostel, this.city = '', this.landmark = '', this.womenOnly = false, this.point, this.locationIssue, this.showErrors = false, this.status = const RequestCircleStatus.editing()}): super._();
  

@override@JsonKey() final  String name;
@override@JsonKey() final  CircleType type;
@override@JsonKey() final  String city;
@override@JsonKey() final  String landmark;
@override@JsonKey() final  bool womenOnly;
@override final  GeoPoint? point;
@override final  LocationFix? locationIssue;
@override@JsonKey() final  bool showErrors;
@override@JsonKey() final  RequestCircleStatus status;

/// Create a copy of RequestCircleState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestCircleStateCopyWith<_RequestCircleState> get copyWith => __$RequestCircleStateCopyWithImpl<_RequestCircleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestCircleState&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.city, city) || other.city == city)&&(identical(other.landmark, landmark) || other.landmark == landmark)&&(identical(other.womenOnly, womenOnly) || other.womenOnly == womenOnly)&&(identical(other.point, point) || other.point == point)&&(identical(other.locationIssue, locationIssue) || other.locationIssue == locationIssue)&&(identical(other.showErrors, showErrors) || other.showErrors == showErrors)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,type,city,landmark,womenOnly,point,locationIssue,showErrors,status);
}

@override
String toString() {
    return 'RequestCircleState(name: $name, type: $type, city: $city, landmark: $landmark, womenOnly: $womenOnly, point: $point, locationIssue: $locationIssue, showErrors: $showErrors, status: $status)';
}


}

/// @nodoc
abstract mixin class _$RequestCircleStateCopyWith<$Res> implements $RequestCircleStateCopyWith<$Res> {
  factory _$RequestCircleStateCopyWith(_RequestCircleState value, $Res Function(_RequestCircleState) _then) = __$RequestCircleStateCopyWithImpl;
@override @useResult
$Res call({
 String name, CircleType type, String city, String landmark, bool womenOnly, GeoPoint? point, LocationFix? locationIssue, bool showErrors, RequestCircleStatus status
});


@override $RequestCircleStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$RequestCircleStateCopyWithImpl<$Res>
    implements _$RequestCircleStateCopyWith<$Res> {
  __$RequestCircleStateCopyWithImpl(this._self, this._then);

  final _RequestCircleState _self;
  final $Res Function(_RequestCircleState) _then;

/// Create a copy of RequestCircleState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? type = null,Object? city = null,Object? landmark = null,Object? womenOnly = null,Object? point = freezed,Object? locationIssue = freezed,Object? showErrors = null,Object? status = null,}) {
  return _then(_RequestCircleState(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CircleType,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,landmark: null == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,point: freezed == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as GeoPoint?,locationIssue: freezed == locationIssue ? _self.locationIssue : locationIssue // ignore: cast_nullable_to_non_nullable
as LocationFix?,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestCircleStatus,
  ));
}

/// Create a copy of RequestCircleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestCircleStatusCopyWith<$Res> get status {
  
  return $RequestCircleStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

// dart format on
