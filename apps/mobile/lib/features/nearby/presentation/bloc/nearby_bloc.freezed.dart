// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nearby_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NearbyEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyEvent()';
}


}




/// Adds pattern-matching-related methods to [NearbyEvent].
extension NearbyEventPatterns on NearbyEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NearbyStarted value)?  started,TResult Function( NearbyRefreshed value)?  refreshed,TResult Function( NearbyRealtimeReceived value)?  realtimeReceived,TResult Function( NearbyWidenTriggered value)?  widenTriggered,TResult Function( NearbyConnectionChanged value)?  connectionChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NearbyStarted() when started != null:
return started(_that);case NearbyRefreshed() when refreshed != null:
return refreshed(_that);case NearbyRealtimeReceived() when realtimeReceived != null:
return realtimeReceived(_that);case NearbyWidenTriggered() when widenTriggered != null:
return widenTriggered(_that);case NearbyConnectionChanged() when connectionChanged != null:
return connectionChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NearbyStarted value)  started,required TResult Function( NearbyRefreshed value)  refreshed,required TResult Function( NearbyRealtimeReceived value)  realtimeReceived,required TResult Function( NearbyWidenTriggered value)  widenTriggered,required TResult Function( NearbyConnectionChanged value)  connectionChanged,}){
final _that = this;
switch (_that) {
case NearbyStarted():
return started(_that);case NearbyRefreshed():
return refreshed(_that);case NearbyRealtimeReceived():
return realtimeReceived(_that);case NearbyWidenTriggered():
return widenTriggered(_that);case NearbyConnectionChanged():
return connectionChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NearbyStarted value)?  started,TResult? Function( NearbyRefreshed value)?  refreshed,TResult? Function( NearbyRealtimeReceived value)?  realtimeReceived,TResult? Function( NearbyWidenTriggered value)?  widenTriggered,TResult? Function( NearbyConnectionChanged value)?  connectionChanged,}){
final _that = this;
switch (_that) {
case NearbyStarted() when started != null:
return started(_that);case NearbyRefreshed() when refreshed != null:
return refreshed(_that);case NearbyRealtimeReceived() when realtimeReceived != null:
return realtimeReceived(_that);case NearbyWidenTriggered() when widenTriggered != null:
return widenTriggered(_that);case NearbyConnectionChanged() when connectionChanged != null:
return connectionChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String intentId,  RadiusM initialRadius,  GeoPoint at)?  started,TResult Function()?  refreshed,TResult Function( NearbyChangedEvent event)?  realtimeReceived,TResult Function()?  widenTriggered,TResult Function( RealtimeConnectionState state)?  connectionChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NearbyStarted() when started != null:
return started(_that.intentId,_that.initialRadius,_that.at);case NearbyRefreshed() when refreshed != null:
return refreshed();case NearbyRealtimeReceived() when realtimeReceived != null:
return realtimeReceived(_that.event);case NearbyWidenTriggered() when widenTriggered != null:
return widenTriggered();case NearbyConnectionChanged() when connectionChanged != null:
return connectionChanged(_that.state);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String intentId,  RadiusM initialRadius,  GeoPoint at)  started,required TResult Function()  refreshed,required TResult Function( NearbyChangedEvent event)  realtimeReceived,required TResult Function()  widenTriggered,required TResult Function( RealtimeConnectionState state)  connectionChanged,}) {final _that = this;
switch (_that) {
case NearbyStarted():
return started(_that.intentId,_that.initialRadius,_that.at);case NearbyRefreshed():
return refreshed();case NearbyRealtimeReceived():
return realtimeReceived(_that.event);case NearbyWidenTriggered():
return widenTriggered();case NearbyConnectionChanged():
return connectionChanged(_that.state);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String intentId,  RadiusM initialRadius,  GeoPoint at)?  started,TResult? Function()?  refreshed,TResult? Function( NearbyChangedEvent event)?  realtimeReceived,TResult? Function()?  widenTriggered,TResult? Function( RealtimeConnectionState state)?  connectionChanged,}) {final _that = this;
switch (_that) {
case NearbyStarted() when started != null:
return started(_that.intentId,_that.initialRadius,_that.at);case NearbyRefreshed() when refreshed != null:
return refreshed();case NearbyRealtimeReceived() when realtimeReceived != null:
return realtimeReceived(_that.event);case NearbyWidenTriggered() when widenTriggered != null:
return widenTriggered();case NearbyConnectionChanged() when connectionChanged != null:
return connectionChanged(_that.state);case _:
  return null;

}
}

}

/// @nodoc


class NearbyStarted implements NearbyEvent {
  const NearbyStarted({required this.intentId, this.initialRadius = RadiusM.m50, this.at = const GeoPoint(lat: 0, lng: 0)});
  

 final  String intentId;
@JsonKey() final  RadiusM initialRadius;
@JsonKey() final  GeoPoint at;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyStarted&&(identical(other.intentId, intentId) || other.intentId == intentId)&&(identical(other.initialRadius, initialRadius) || other.initialRadius == initialRadius)&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode {
    return Object.hash(runtimeType,intentId,initialRadius,at);
}

@override
String toString() {
    return 'NearbyEvent.started(intentId: $intentId, initialRadius: $initialRadius, at: $at)';
}


}




/// @nodoc


class NearbyRefreshed implements NearbyEvent {
  const NearbyRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyEvent.refreshed()';
}


}




/// @nodoc


class NearbyRealtimeReceived implements NearbyEvent {
  const NearbyRealtimeReceived(this.event);
  

 final  NearbyChangedEvent event;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyRealtimeReceived&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,event);
}

@override
String toString() {
    return 'NearbyEvent.realtimeReceived(event: $event)';
}


}




/// @nodoc


class NearbyWidenTriggered implements NearbyEvent {
  const NearbyWidenTriggered();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyWidenTriggered);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyEvent.widenTriggered()';
}


}




/// @nodoc


class NearbyConnectionChanged implements NearbyEvent {
  const NearbyConnectionChanged(this.state);
  

 final  RealtimeConnectionState state;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyConnectionChanged&&(identical(other.state, state) || other.state == state));
}


@override
int get hashCode {
    return Object.hash(runtimeType,state);
}

@override
String toString() {
    return 'NearbyEvent.connectionChanged(state: $state)';
}


}




/// @nodoc
mixin _$NearbyState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyState()';
}


}

/// @nodoc
class $NearbyStateCopyWith<$Res>  {
$NearbyStateCopyWith(NearbyState _, $Res Function(NearbyState) __);
}


/// Adds pattern-matching-related methods to [NearbyState].
extension NearbyStatePatterns on NearbyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NearbyInitial value)?  initial,TResult Function( NearbyLoading value)?  loading,TResult Function( NearbyScanning value)?  scanning,TResult Function( NearbyNobodyNearby value)?  nobodyNearby,TResult Function( NearbyLoaded value)?  loaded,TResult Function( NearbyIntentRequired value)?  intentRequired,TResult Function( NearbyOffline value)?  offline,TResult Function( NearbyServerWaking value)?  serverWaking,TResult Function( NearbyBlocked value)?  blocked,TResult Function( NearbyFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NearbyInitial() when initial != null:
return initial(_that);case NearbyLoading() when loading != null:
return loading(_that);case NearbyScanning() when scanning != null:
return scanning(_that);case NearbyNobodyNearby() when nobodyNearby != null:
return nobodyNearby(_that);case NearbyLoaded() when loaded != null:
return loaded(_that);case NearbyIntentRequired() when intentRequired != null:
return intentRequired(_that);case NearbyOffline() when offline != null:
return offline(_that);case NearbyServerWaking() when serverWaking != null:
return serverWaking(_that);case NearbyBlocked() when blocked != null:
return blocked(_that);case NearbyFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NearbyInitial value)  initial,required TResult Function( NearbyLoading value)  loading,required TResult Function( NearbyScanning value)  scanning,required TResult Function( NearbyNobodyNearby value)  nobodyNearby,required TResult Function( NearbyLoaded value)  loaded,required TResult Function( NearbyIntentRequired value)  intentRequired,required TResult Function( NearbyOffline value)  offline,required TResult Function( NearbyServerWaking value)  serverWaking,required TResult Function( NearbyBlocked value)  blocked,required TResult Function( NearbyFailure value)  failure,}){
final _that = this;
switch (_that) {
case NearbyInitial():
return initial(_that);case NearbyLoading():
return loading(_that);case NearbyScanning():
return scanning(_that);case NearbyNobodyNearby():
return nobodyNearby(_that);case NearbyLoaded():
return loaded(_that);case NearbyIntentRequired():
return intentRequired(_that);case NearbyOffline():
return offline(_that);case NearbyServerWaking():
return serverWaking(_that);case NearbyBlocked():
return blocked(_that);case NearbyFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NearbyInitial value)?  initial,TResult? Function( NearbyLoading value)?  loading,TResult? Function( NearbyScanning value)?  scanning,TResult? Function( NearbyNobodyNearby value)?  nobodyNearby,TResult? Function( NearbyLoaded value)?  loaded,TResult? Function( NearbyIntentRequired value)?  intentRequired,TResult? Function( NearbyOffline value)?  offline,TResult? Function( NearbyServerWaking value)?  serverWaking,TResult? Function( NearbyBlocked value)?  blocked,TResult? Function( NearbyFailure value)?  failure,}){
final _that = this;
switch (_that) {
case NearbyInitial() when initial != null:
return initial(_that);case NearbyLoading() when loading != null:
return loading(_that);case NearbyScanning() when scanning != null:
return scanning(_that);case NearbyNobodyNearby() when nobodyNearby != null:
return nobodyNearby(_that);case NearbyLoaded() when loaded != null:
return loaded(_that);case NearbyIntentRequired() when intentRequired != null:
return intentRequired(_that);case NearbyOffline() when offline != null:
return offline(_that);case NearbyServerWaking() when serverWaking != null:
return serverWaking(_that);case NearbyBlocked() when blocked != null:
return blocked(_that);case NearbyFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( RadiusM radiusM)?  loading,TResult Function( RadiusM radiusM)?  scanning,TResult Function()?  nobodyNearby,TResult Function( List<NearbyPerson> people,  RadiusM radiusM)?  loaded,TResult Function()?  intentRequired,TResult Function()?  offline,TResult Function()?  serverWaking,TResult Function( NearbyBlockedReason reason)?  blocked,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NearbyInitial() when initial != null:
return initial();case NearbyLoading() when loading != null:
return loading(_that.radiusM);case NearbyScanning() when scanning != null:
return scanning(_that.radiusM);case NearbyNobodyNearby() when nobodyNearby != null:
return nobodyNearby();case NearbyLoaded() when loaded != null:
return loaded(_that.people,_that.radiusM);case NearbyIntentRequired() when intentRequired != null:
return intentRequired();case NearbyOffline() when offline != null:
return offline();case NearbyServerWaking() when serverWaking != null:
return serverWaking();case NearbyBlocked() when blocked != null:
return blocked(_that.reason);case NearbyFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( RadiusM radiusM)  loading,required TResult Function( RadiusM radiusM)  scanning,required TResult Function()  nobodyNearby,required TResult Function( List<NearbyPerson> people,  RadiusM radiusM)  loaded,required TResult Function()  intentRequired,required TResult Function()  offline,required TResult Function()  serverWaking,required TResult Function( NearbyBlockedReason reason)  blocked,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case NearbyInitial():
return initial();case NearbyLoading():
return loading(_that.radiusM);case NearbyScanning():
return scanning(_that.radiusM);case NearbyNobodyNearby():
return nobodyNearby();case NearbyLoaded():
return loaded(_that.people,_that.radiusM);case NearbyIntentRequired():
return intentRequired();case NearbyOffline():
return offline();case NearbyServerWaking():
return serverWaking();case NearbyBlocked():
return blocked(_that.reason);case NearbyFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( RadiusM radiusM)?  loading,TResult? Function( RadiusM radiusM)?  scanning,TResult? Function()?  nobodyNearby,TResult? Function( List<NearbyPerson> people,  RadiusM radiusM)?  loaded,TResult? Function()?  intentRequired,TResult? Function()?  offline,TResult? Function()?  serverWaking,TResult? Function( NearbyBlockedReason reason)?  blocked,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case NearbyInitial() when initial != null:
return initial();case NearbyLoading() when loading != null:
return loading(_that.radiusM);case NearbyScanning() when scanning != null:
return scanning(_that.radiusM);case NearbyNobodyNearby() when nobodyNearby != null:
return nobodyNearby();case NearbyLoaded() when loaded != null:
return loaded(_that.people,_that.radiusM);case NearbyIntentRequired() when intentRequired != null:
return intentRequired();case NearbyOffline() when offline != null:
return offline();case NearbyServerWaking() when serverWaking != null:
return serverWaking();case NearbyBlocked() when blocked != null:
return blocked(_that.reason);case NearbyFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class NearbyInitial implements NearbyState {
  const NearbyInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyState.initial()';
}


}




/// @nodoc


class NearbyLoading implements NearbyState {
  const NearbyLoading({required this.radiusM});
  

 final  RadiusM radiusM;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyLoadingCopyWith<NearbyLoading> get copyWith => _$NearbyLoadingCopyWithImpl<NearbyLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyLoading&&(identical(other.radiusM, radiusM) || other.radiusM == radiusM));
}


@override
int get hashCode {
    return Object.hash(runtimeType,radiusM);
}

@override
String toString() {
    return 'NearbyState.loading(radiusM: $radiusM)';
}


}

/// @nodoc
abstract mixin class $NearbyLoadingCopyWith<$Res> implements $NearbyStateCopyWith<$Res> {
  factory $NearbyLoadingCopyWith(NearbyLoading value, $Res Function(NearbyLoading) _then) = _$NearbyLoadingCopyWithImpl;
@useResult
$Res call({
 RadiusM radiusM
});




}
/// @nodoc
class _$NearbyLoadingCopyWithImpl<$Res>
    implements $NearbyLoadingCopyWith<$Res> {
  _$NearbyLoadingCopyWithImpl(this._self, this._then);

  final NearbyLoading _self;
  final $Res Function(NearbyLoading) _then;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? radiusM = null,}) {
  return _then(NearbyLoading(
radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,
  ));
}


}

/// @nodoc


class NearbyScanning implements NearbyState {
  const NearbyScanning({required this.radiusM});
  

 final  RadiusM radiusM;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyScanningCopyWith<NearbyScanning> get copyWith => _$NearbyScanningCopyWithImpl<NearbyScanning>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyScanning&&(identical(other.radiusM, radiusM) || other.radiusM == radiusM));
}


@override
int get hashCode {
    return Object.hash(runtimeType,radiusM);
}

@override
String toString() {
    return 'NearbyState.scanning(radiusM: $radiusM)';
}


}

/// @nodoc
abstract mixin class $NearbyScanningCopyWith<$Res> implements $NearbyStateCopyWith<$Res> {
  factory $NearbyScanningCopyWith(NearbyScanning value, $Res Function(NearbyScanning) _then) = _$NearbyScanningCopyWithImpl;
@useResult
$Res call({
 RadiusM radiusM
});




}
/// @nodoc
class _$NearbyScanningCopyWithImpl<$Res>
    implements $NearbyScanningCopyWith<$Res> {
  _$NearbyScanningCopyWithImpl(this._self, this._then);

  final NearbyScanning _self;
  final $Res Function(NearbyScanning) _then;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? radiusM = null,}) {
  return _then(NearbyScanning(
radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,
  ));
}


}

/// @nodoc


class NearbyNobodyNearby implements NearbyState {
  const NearbyNobodyNearby();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyNobodyNearby);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyState.nobodyNearby()';
}


}




/// @nodoc


class NearbyLoaded implements NearbyState {
  const NearbyLoaded({required  List<NearbyPerson> people, required this.radiusM}): _people = people;
  

 final  List<NearbyPerson> _people;
 List<NearbyPerson> get people {
  if (_people is EqualUnmodifiableListView) return _people;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_people);
}

 final  RadiusM radiusM;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyLoadedCopyWith<NearbyLoaded> get copyWith => _$NearbyLoadedCopyWithImpl<NearbyLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyLoaded&&const DeepCollectionEquality().equals(other.people, _people)&&(identical(other.radiusM, radiusM) || other.radiusM == radiusM));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_people),radiusM);
}

@override
String toString() {
    return 'NearbyState.loaded(people: $people, radiusM: $radiusM)';
}


}

/// @nodoc
abstract mixin class $NearbyLoadedCopyWith<$Res> implements $NearbyStateCopyWith<$Res> {
  factory $NearbyLoadedCopyWith(NearbyLoaded value, $Res Function(NearbyLoaded) _then) = _$NearbyLoadedCopyWithImpl;
@useResult
$Res call({
 List<NearbyPerson> people, RadiusM radiusM
});




}
/// @nodoc
class _$NearbyLoadedCopyWithImpl<$Res>
    implements $NearbyLoadedCopyWith<$Res> {
  _$NearbyLoadedCopyWithImpl(this._self, this._then);

  final NearbyLoaded _self;
  final $Res Function(NearbyLoaded) _then;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? people = null,Object? radiusM = null,}) {
  return _then(NearbyLoaded(
people: null == people ? _self._people : people // ignore: cast_nullable_to_non_nullable
as List<NearbyPerson>,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,
  ));
}


}

/// @nodoc


class NearbyIntentRequired implements NearbyState {
  const NearbyIntentRequired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyIntentRequired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyState.intentRequired()';
}


}




/// @nodoc


class NearbyOffline implements NearbyState {
  const NearbyOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyState.offline()';
}


}




/// @nodoc


class NearbyServerWaking implements NearbyState {
  const NearbyServerWaking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyServerWaking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NearbyState.serverWaking()';
}


}




/// @nodoc


class NearbyBlocked implements NearbyState {
  const NearbyBlocked(this.reason);
  

 final  NearbyBlockedReason reason;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyBlockedCopyWith<NearbyBlocked> get copyWith => _$NearbyBlockedCopyWithImpl<NearbyBlocked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyBlocked&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'NearbyState.blocked(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $NearbyBlockedCopyWith<$Res> implements $NearbyStateCopyWith<$Res> {
  factory $NearbyBlockedCopyWith(NearbyBlocked value, $Res Function(NearbyBlocked) _then) = _$NearbyBlockedCopyWithImpl;
@useResult
$Res call({
 NearbyBlockedReason reason
});




}
/// @nodoc
class _$NearbyBlockedCopyWithImpl<$Res>
    implements $NearbyBlockedCopyWith<$Res> {
  _$NearbyBlockedCopyWithImpl(this._self, this._then);

  final NearbyBlocked _self;
  final $Res Function(NearbyBlocked) _then;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(NearbyBlocked(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as NearbyBlockedReason,
  ));
}


}

/// @nodoc


class NearbyFailure implements NearbyState {
  const NearbyFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyFailureCopyWith<NearbyFailure> get copyWith => _$NearbyFailureCopyWithImpl<NearbyFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'NearbyState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $NearbyFailureCopyWith<$Res> implements $NearbyStateCopyWith<$Res> {
  factory $NearbyFailureCopyWith(NearbyFailure value, $Res Function(NearbyFailure) _then) = _$NearbyFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$NearbyFailureCopyWithImpl<$Res>
    implements $NearbyFailureCopyWith<$Res> {
  _$NearbyFailureCopyWithImpl(this._self, this._then);

  final NearbyFailure _self;
  final $Res Function(NearbyFailure) _then;

/// Create a copy of NearbyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(NearbyFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
