// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outgoing_requests_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutgoingRequestEntry {

 JoinRequest get request; Duration get remaining;
/// Create a copy of OutgoingRequestEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutgoingRequestEntryCopyWith<OutgoingRequestEntry> get copyWith => _$OutgoingRequestEntryCopyWithImpl<OutgoingRequestEntry>(this as OutgoingRequestEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutgoingRequestEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutgoingRequestEntry&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining));
}


@override
int get hashCode {
  final _this = this as OutgoingRequestEntry;
  return Object.hash(runtimeType,_this.request,_this.remaining);
}

@override
String toString() {
  final _this = this as OutgoingRequestEntry;
  return 'OutgoingRequestEntry(request: ${_this.request}, remaining: ${_this.remaining})';
}


}

/// @nodoc
abstract mixin class $OutgoingRequestEntryCopyWith<$Res>  {
  factory $OutgoingRequestEntryCopyWith(OutgoingRequestEntry value, $Res Function(OutgoingRequestEntry) _then) = _$OutgoingRequestEntryCopyWithImpl;
@useResult
$Res call({
 JoinRequest request, Duration remaining
});


$JoinRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$OutgoingRequestEntryCopyWithImpl<$Res>
    implements $OutgoingRequestEntryCopyWith<$Res> {
  _$OutgoingRequestEntryCopyWithImpl(this._self, this._then);

  final OutgoingRequestEntry _self;
  final $Res Function(OutgoingRequestEntry) _then;

/// Create a copy of OutgoingRequestEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? request = null,Object? remaining = null,}) {
  return _then(OutgoingRequestEntry(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as JoinRequest,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}
/// Create a copy of OutgoingRequestEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinRequestCopyWith<$Res> get request {
  
  return $JoinRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// Adds pattern-matching-related methods to [OutgoingRequestEntry].
extension OutgoingRequestEntryPatterns on OutgoingRequestEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutgoingRequestEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutgoingRequestEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutgoingRequestEntry value)  $default,){
final _that = this;
switch (_that) {
case _OutgoingRequestEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutgoingRequestEntry value)?  $default,){
final _that = this;
switch (_that) {
case _OutgoingRequestEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( JoinRequest request,  Duration remaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutgoingRequestEntry() when $default != null:
return $default(_that.request,_that.remaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( JoinRequest request,  Duration remaining)  $default,) {final _that = this;
switch (_that) {
case _OutgoingRequestEntry():
return $default(_that.request,_that.remaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( JoinRequest request,  Duration remaining)?  $default,) {final _that = this;
switch (_that) {
case _OutgoingRequestEntry() when $default != null:
return $default(_that.request,_that.remaining);case _:
  return null;

}
}

}

/// @nodoc


class _OutgoingRequestEntry implements OutgoingRequestEntry {
  const _OutgoingRequestEntry({required this.request, required this.remaining});
  

@override final  JoinRequest request;
@override final  Duration remaining;

/// Create a copy of OutgoingRequestEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutgoingRequestEntryCopyWith<_OutgoingRequestEntry> get copyWith => __$OutgoingRequestEntryCopyWithImpl<_OutgoingRequestEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutgoingRequestEntry&&(identical(other.request, request) || other.request == request)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}


@override
int get hashCode {
    return Object.hash(runtimeType,request,remaining);
}

@override
String toString() {
    return 'OutgoingRequestEntry(request: $request, remaining: $remaining)';
}


}

/// @nodoc
abstract mixin class _$OutgoingRequestEntryCopyWith<$Res> implements $OutgoingRequestEntryCopyWith<$Res> {
  factory _$OutgoingRequestEntryCopyWith(_OutgoingRequestEntry value, $Res Function(_OutgoingRequestEntry) _then) = __$OutgoingRequestEntryCopyWithImpl;
@override @useResult
$Res call({
 JoinRequest request, Duration remaining
});


@override $JoinRequestCopyWith<$Res> get request;

}
/// @nodoc
class __$OutgoingRequestEntryCopyWithImpl<$Res>
    implements _$OutgoingRequestEntryCopyWith<$Res> {
  __$OutgoingRequestEntryCopyWithImpl(this._self, this._then);

  final _OutgoingRequestEntry _self;
  final $Res Function(_OutgoingRequestEntry) _then;

/// Create a copy of OutgoingRequestEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? request = null,Object? remaining = null,}) {
  return _then(_OutgoingRequestEntry(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as JoinRequest,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

/// Create a copy of OutgoingRequestEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinRequestCopyWith<$Res> get request {
  
  return $JoinRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

/// @nodoc
mixin _$OutgoingRequestNotice {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutgoingRequestNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OutgoingRequestNotice()';
}


}

/// @nodoc
class $OutgoingRequestNoticeCopyWith<$Res>  {
$OutgoingRequestNoticeCopyWith(OutgoingRequestNotice _, $Res Function(OutgoingRequestNotice) __);
}


/// Adds pattern-matching-related methods to [OutgoingRequestNotice].
extension OutgoingRequestNoticePatterns on OutgoingRequestNotice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OutgoingSlotsFullNotice value)?  slotsFull,TResult Function( OutgoingJoinedGroupNotice value)?  joinedGroup,TResult Function( OutgoingDeclinedNotice value)?  declined,TResult Function( OutgoingExpiredNotice value)?  expired,TResult Function( OutgoingFailureNotice value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OutgoingSlotsFullNotice() when slotsFull != null:
return slotsFull(_that);case OutgoingJoinedGroupNotice() when joinedGroup != null:
return joinedGroup(_that);case OutgoingDeclinedNotice() when declined != null:
return declined(_that);case OutgoingExpiredNotice() when expired != null:
return expired(_that);case OutgoingFailureNotice() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OutgoingSlotsFullNotice value)  slotsFull,required TResult Function( OutgoingJoinedGroupNotice value)  joinedGroup,required TResult Function( OutgoingDeclinedNotice value)  declined,required TResult Function( OutgoingExpiredNotice value)  expired,required TResult Function( OutgoingFailureNotice value)  failure,}){
final _that = this;
switch (_that) {
case OutgoingSlotsFullNotice():
return slotsFull(_that);case OutgoingJoinedGroupNotice():
return joinedGroup(_that);case OutgoingDeclinedNotice():
return declined(_that);case OutgoingExpiredNotice():
return expired(_that);case OutgoingFailureNotice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OutgoingSlotsFullNotice value)?  slotsFull,TResult? Function( OutgoingJoinedGroupNotice value)?  joinedGroup,TResult? Function( OutgoingDeclinedNotice value)?  declined,TResult? Function( OutgoingExpiredNotice value)?  expired,TResult? Function( OutgoingFailureNotice value)?  failure,}){
final _that = this;
switch (_that) {
case OutgoingSlotsFullNotice() when slotsFull != null:
return slotsFull(_that);case OutgoingJoinedGroupNotice() when joinedGroup != null:
return joinedGroup(_that);case OutgoingDeclinedNotice() when declined != null:
return declined(_that);case OutgoingExpiredNotice() when expired != null:
return expired(_that);case OutgoingFailureNotice() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  slotsFull,TResult Function()?  joinedGroup,TResult Function( String name)?  declined,TResult Function( String name)?  expired,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OutgoingSlotsFullNotice() when slotsFull != null:
return slotsFull();case OutgoingJoinedGroupNotice() when joinedGroup != null:
return joinedGroup();case OutgoingDeclinedNotice() when declined != null:
return declined(_that.name);case OutgoingExpiredNotice() when expired != null:
return expired(_that.name);case OutgoingFailureNotice() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  slotsFull,required TResult Function()  joinedGroup,required TResult Function( String name)  declined,required TResult Function( String name)  expired,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case OutgoingSlotsFullNotice():
return slotsFull();case OutgoingJoinedGroupNotice():
return joinedGroup();case OutgoingDeclinedNotice():
return declined(_that.name);case OutgoingExpiredNotice():
return expired(_that.name);case OutgoingFailureNotice():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  slotsFull,TResult? Function()?  joinedGroup,TResult? Function( String name)?  declined,TResult? Function( String name)?  expired,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case OutgoingSlotsFullNotice() when slotsFull != null:
return slotsFull();case OutgoingJoinedGroupNotice() when joinedGroup != null:
return joinedGroup();case OutgoingDeclinedNotice() when declined != null:
return declined(_that.name);case OutgoingExpiredNotice() when expired != null:
return expired(_that.name);case OutgoingFailureNotice() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class OutgoingSlotsFullNotice implements OutgoingRequestNotice {
  const OutgoingSlotsFullNotice();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutgoingSlotsFullNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OutgoingRequestNotice.slotsFull()';
}


}




/// @nodoc


class OutgoingJoinedGroupNotice implements OutgoingRequestNotice {
  const OutgoingJoinedGroupNotice();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutgoingJoinedGroupNotice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OutgoingRequestNotice.joinedGroup()';
}


}




/// @nodoc


class OutgoingDeclinedNotice implements OutgoingRequestNotice {
  const OutgoingDeclinedNotice({required this.name});
  

 final  String name;

/// Create a copy of OutgoingRequestNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutgoingDeclinedNoticeCopyWith<OutgoingDeclinedNotice> get copyWith => _$OutgoingDeclinedNoticeCopyWithImpl<OutgoingDeclinedNotice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutgoingDeclinedNotice&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'OutgoingRequestNotice.declined(name: $name)';
}


}

/// @nodoc
abstract mixin class $OutgoingDeclinedNoticeCopyWith<$Res> implements $OutgoingRequestNoticeCopyWith<$Res> {
  factory $OutgoingDeclinedNoticeCopyWith(OutgoingDeclinedNotice value, $Res Function(OutgoingDeclinedNotice) _then) = _$OutgoingDeclinedNoticeCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$OutgoingDeclinedNoticeCopyWithImpl<$Res>
    implements $OutgoingDeclinedNoticeCopyWith<$Res> {
  _$OutgoingDeclinedNoticeCopyWithImpl(this._self, this._then);

  final OutgoingDeclinedNotice _self;
  final $Res Function(OutgoingDeclinedNotice) _then;

/// Create a copy of OutgoingRequestNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(OutgoingDeclinedNotice(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class OutgoingExpiredNotice implements OutgoingRequestNotice {
  const OutgoingExpiredNotice({required this.name});
  

 final  String name;

/// Create a copy of OutgoingRequestNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutgoingExpiredNoticeCopyWith<OutgoingExpiredNotice> get copyWith => _$OutgoingExpiredNoticeCopyWithImpl<OutgoingExpiredNotice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutgoingExpiredNotice&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'OutgoingRequestNotice.expired(name: $name)';
}


}

/// @nodoc
abstract mixin class $OutgoingExpiredNoticeCopyWith<$Res> implements $OutgoingRequestNoticeCopyWith<$Res> {
  factory $OutgoingExpiredNoticeCopyWith(OutgoingExpiredNotice value, $Res Function(OutgoingExpiredNotice) _then) = _$OutgoingExpiredNoticeCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$OutgoingExpiredNoticeCopyWithImpl<$Res>
    implements $OutgoingExpiredNoticeCopyWith<$Res> {
  _$OutgoingExpiredNoticeCopyWithImpl(this._self, this._then);

  final OutgoingExpiredNotice _self;
  final $Res Function(OutgoingExpiredNotice) _then;

/// Create a copy of OutgoingRequestNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(OutgoingExpiredNotice(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class OutgoingFailureNotice implements OutgoingRequestNotice {
  const OutgoingFailureNotice(this.failure);
  

 final  AppFailure failure;

/// Create a copy of OutgoingRequestNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutgoingFailureNoticeCopyWith<OutgoingFailureNotice> get copyWith => _$OutgoingFailureNoticeCopyWithImpl<OutgoingFailureNotice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutgoingFailureNotice&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'OutgoingRequestNotice.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $OutgoingFailureNoticeCopyWith<$Res> implements $OutgoingRequestNoticeCopyWith<$Res> {
  factory $OutgoingFailureNoticeCopyWith(OutgoingFailureNotice value, $Res Function(OutgoingFailureNotice) _then) = _$OutgoingFailureNoticeCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$OutgoingFailureNoticeCopyWithImpl<$Res>
    implements $OutgoingFailureNoticeCopyWith<$Res> {
  _$OutgoingFailureNoticeCopyWithImpl(this._self, this._then);

  final OutgoingFailureNotice _self;
  final $Res Function(OutgoingFailureNotice) _then;

/// Create a copy of OutgoingRequestNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(OutgoingFailureNotice(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc
mixin _$OutgoingRequestsState {

 List<OutgoingRequestEntry> get pending; bool get isSending; Set<String> get cancellingIds; String? get activeSheetRequestId; String? get matchedGroupId; OutgoingRequestNotice? get notice; bool get showRequestEnded;
/// Create a copy of OutgoingRequestsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutgoingRequestsStateCopyWith<OutgoingRequestsState> get copyWith => _$OutgoingRequestsStateCopyWithImpl<OutgoingRequestsState>(this as OutgoingRequestsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutgoingRequestsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutgoingRequestsState&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.isSending, _this.isSending) || other.isSending == _this.isSending)&&const DeepCollectionEquality().equals(other.cancellingIds, _this.cancellingIds)&&(identical(other.activeSheetRequestId, _this.activeSheetRequestId) || other.activeSheetRequestId == _this.activeSheetRequestId)&&(identical(other.matchedGroupId, _this.matchedGroupId) || other.matchedGroupId == _this.matchedGroupId)&&(identical(other.notice, _this.notice) || other.notice == _this.notice)&&(identical(other.showRequestEnded, _this.showRequestEnded) || other.showRequestEnded == _this.showRequestEnded));
}


@override
int get hashCode {
  final _this = this as OutgoingRequestsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.pending),_this.isSending,const DeepCollectionEquality().hash(_this.cancellingIds),_this.activeSheetRequestId,_this.matchedGroupId,_this.notice,_this.showRequestEnded);
}

@override
String toString() {
  final _this = this as OutgoingRequestsState;
  return 'OutgoingRequestsState(pending: ${_this.pending}, isSending: ${_this.isSending}, cancellingIds: ${_this.cancellingIds}, activeSheetRequestId: ${_this.activeSheetRequestId}, matchedGroupId: ${_this.matchedGroupId}, notice: ${_this.notice}, showRequestEnded: ${_this.showRequestEnded})';
}


}

/// @nodoc
abstract mixin class $OutgoingRequestsStateCopyWith<$Res>  {
  factory $OutgoingRequestsStateCopyWith(OutgoingRequestsState value, $Res Function(OutgoingRequestsState) _then) = _$OutgoingRequestsStateCopyWithImpl;
@useResult
$Res call({
 List<OutgoingRequestEntry> pending, bool isSending, Set<String> cancellingIds, String? activeSheetRequestId, String? matchedGroupId, OutgoingRequestNotice? notice, bool showRequestEnded
});


$OutgoingRequestNoticeCopyWith<$Res>? get notice;

}
/// @nodoc
class _$OutgoingRequestsStateCopyWithImpl<$Res>
    implements $OutgoingRequestsStateCopyWith<$Res> {
  _$OutgoingRequestsStateCopyWithImpl(this._self, this._then);

  final OutgoingRequestsState _self;
  final $Res Function(OutgoingRequestsState) _then;

/// Create a copy of OutgoingRequestsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pending = null,Object? isSending = null,Object? cancellingIds = null,Object? activeSheetRequestId = freezed,Object? matchedGroupId = freezed,Object? notice = freezed,Object? showRequestEnded = null,}) {
  return _then(OutgoingRequestsState(
pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as List<OutgoingRequestEntry>,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,cancellingIds: null == cancellingIds ? _self.cancellingIds : cancellingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,activeSheetRequestId: freezed == activeSheetRequestId ? _self.activeSheetRequestId : activeSheetRequestId // ignore: cast_nullable_to_non_nullable
as String?,matchedGroupId: freezed == matchedGroupId ? _self.matchedGroupId : matchedGroupId // ignore: cast_nullable_to_non_nullable
as String?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as OutgoingRequestNotice?,showRequestEnded: null == showRequestEnded ? _self.showRequestEnded : showRequestEnded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of OutgoingRequestsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutgoingRequestNoticeCopyWith<$Res>? get notice {
    if (_self.notice == null) {
    return null;
  }

  return $OutgoingRequestNoticeCopyWith<$Res>(_self.notice!, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}


/// Adds pattern-matching-related methods to [OutgoingRequestsState].
extension OutgoingRequestsStatePatterns on OutgoingRequestsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutgoingRequestsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutgoingRequestsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutgoingRequestsState value)  $default,){
final _that = this;
switch (_that) {
case _OutgoingRequestsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutgoingRequestsState value)?  $default,){
final _that = this;
switch (_that) {
case _OutgoingRequestsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OutgoingRequestEntry> pending,  bool isSending,  Set<String> cancellingIds,  String? activeSheetRequestId,  String? matchedGroupId,  OutgoingRequestNotice? notice,  bool showRequestEnded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutgoingRequestsState() when $default != null:
return $default(_that.pending,_that.isSending,_that.cancellingIds,_that.activeSheetRequestId,_that.matchedGroupId,_that.notice,_that.showRequestEnded);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OutgoingRequestEntry> pending,  bool isSending,  Set<String> cancellingIds,  String? activeSheetRequestId,  String? matchedGroupId,  OutgoingRequestNotice? notice,  bool showRequestEnded)  $default,) {final _that = this;
switch (_that) {
case _OutgoingRequestsState():
return $default(_that.pending,_that.isSending,_that.cancellingIds,_that.activeSheetRequestId,_that.matchedGroupId,_that.notice,_that.showRequestEnded);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OutgoingRequestEntry> pending,  bool isSending,  Set<String> cancellingIds,  String? activeSheetRequestId,  String? matchedGroupId,  OutgoingRequestNotice? notice,  bool showRequestEnded)?  $default,) {final _that = this;
switch (_that) {
case _OutgoingRequestsState() when $default != null:
return $default(_that.pending,_that.isSending,_that.cancellingIds,_that.activeSheetRequestId,_that.matchedGroupId,_that.notice,_that.showRequestEnded);case _:
  return null;

}
}

}

/// @nodoc


class _OutgoingRequestsState implements OutgoingRequestsState {
  const _OutgoingRequestsState({ List<OutgoingRequestEntry> pending = const <OutgoingRequestEntry>[], this.isSending = false,  Set<String> cancellingIds = const <String>{}, this.activeSheetRequestId, this.matchedGroupId, this.notice, this.showRequestEnded = false}): _pending = pending,_cancellingIds = cancellingIds;
  

 final  List<OutgoingRequestEntry> _pending;
@override@JsonKey() List<OutgoingRequestEntry> get pending {
  if (_pending is EqualUnmodifiableListView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pending);
}

@override@JsonKey() final  bool isSending;
 final  Set<String> _cancellingIds;
@override@JsonKey() Set<String> get cancellingIds {
  if (_cancellingIds is EqualUnmodifiableSetView) return _cancellingIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_cancellingIds);
}

@override final  String? activeSheetRequestId;
@override final  String? matchedGroupId;
@override final  OutgoingRequestNotice? notice;
@override@JsonKey() final  bool showRequestEnded;

/// Create a copy of OutgoingRequestsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutgoingRequestsStateCopyWith<_OutgoingRequestsState> get copyWith => __$OutgoingRequestsStateCopyWithImpl<_OutgoingRequestsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutgoingRequestsState&&const DeepCollectionEquality().equals(other.pending, _pending)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&const DeepCollectionEquality().equals(other.cancellingIds, _cancellingIds)&&(identical(other.activeSheetRequestId, activeSheetRequestId) || other.activeSheetRequestId == activeSheetRequestId)&&(identical(other.matchedGroupId, matchedGroupId) || other.matchedGroupId == matchedGroupId)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.showRequestEnded, showRequestEnded) || other.showRequestEnded == showRequestEnded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_pending),isSending,const DeepCollectionEquality().hash(_cancellingIds),activeSheetRequestId,matchedGroupId,notice,showRequestEnded);
}

@override
String toString() {
    return 'OutgoingRequestsState(pending: $pending, isSending: $isSending, cancellingIds: $cancellingIds, activeSheetRequestId: $activeSheetRequestId, matchedGroupId: $matchedGroupId, notice: $notice, showRequestEnded: $showRequestEnded)';
}


}

/// @nodoc
abstract mixin class _$OutgoingRequestsStateCopyWith<$Res> implements $OutgoingRequestsStateCopyWith<$Res> {
  factory _$OutgoingRequestsStateCopyWith(_OutgoingRequestsState value, $Res Function(_OutgoingRequestsState) _then) = __$OutgoingRequestsStateCopyWithImpl;
@override @useResult
$Res call({
 List<OutgoingRequestEntry> pending, bool isSending, Set<String> cancellingIds, String? activeSheetRequestId, String? matchedGroupId, OutgoingRequestNotice? notice, bool showRequestEnded
});


@override $OutgoingRequestNoticeCopyWith<$Res>? get notice;

}
/// @nodoc
class __$OutgoingRequestsStateCopyWithImpl<$Res>
    implements _$OutgoingRequestsStateCopyWith<$Res> {
  __$OutgoingRequestsStateCopyWithImpl(this._self, this._then);

  final _OutgoingRequestsState _self;
  final $Res Function(_OutgoingRequestsState) _then;

/// Create a copy of OutgoingRequestsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pending = null,Object? isSending = null,Object? cancellingIds = null,Object? activeSheetRequestId = freezed,Object? matchedGroupId = freezed,Object? notice = freezed,Object? showRequestEnded = null,}) {
  return _then(_OutgoingRequestsState(
pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as List<OutgoingRequestEntry>,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,cancellingIds: null == cancellingIds ? _self._cancellingIds : cancellingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,activeSheetRequestId: freezed == activeSheetRequestId ? _self.activeSheetRequestId : activeSheetRequestId // ignore: cast_nullable_to_non_nullable
as String?,matchedGroupId: freezed == matchedGroupId ? _self.matchedGroupId : matchedGroupId // ignore: cast_nullable_to_non_nullable
as String?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as OutgoingRequestNotice?,showRequestEnded: null == showRequestEnded ? _self.showRequestEnded : showRequestEnded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of OutgoingRequestsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutgoingRequestNoticeCopyWith<$Res>? get notice {
    if (_self.notice == null) {
    return null;
  }

  return $OutgoingRequestNoticeCopyWith<$Res>(_self.notice!, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}

// dart format on
