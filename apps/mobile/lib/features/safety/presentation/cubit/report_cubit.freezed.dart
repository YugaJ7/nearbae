// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportState {

 ReportReason? get reason; String get details;/// Set when Report was tapped without a reason.
 bool get showReasonError; ReportAction? get busy;/// The report was sent; the sheet then only offers to block.
 bool get isReported;/// The person already had an open report from this user.
 bool get wasAlreadyReported;/// Blocking succeeded; the sheet closes.
 bool get isBlocked; AppFailure? get failure;
/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportStateCopyWith<ReportState> get copyWith => _$ReportStateCopyWithImpl<ReportState>(this as ReportState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportState&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.showReasonError, _this.showReasonError) || other.showReasonError == _this.showReasonError)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.isReported, _this.isReported) || other.isReported == _this.isReported)&&(identical(other.wasAlreadyReported, _this.wasAlreadyReported) || other.wasAlreadyReported == _this.wasAlreadyReported)&&(identical(other.isBlocked, _this.isBlocked) || other.isBlocked == _this.isBlocked)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ReportState;
  return Object.hash(runtimeType,_this.reason,_this.details,_this.showReasonError,_this.busy,_this.isReported,_this.wasAlreadyReported,_this.isBlocked,_this.failure);
}

@override
String toString() {
  final _this = this as ReportState;
  return 'ReportState(reason: ${_this.reason}, details: ${_this.details}, showReasonError: ${_this.showReasonError}, busy: ${_this.busy}, isReported: ${_this.isReported}, wasAlreadyReported: ${_this.wasAlreadyReported}, isBlocked: ${_this.isBlocked}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ReportStateCopyWith<$Res>  {
  factory $ReportStateCopyWith(ReportState value, $Res Function(ReportState) _then) = _$ReportStateCopyWithImpl;
@useResult
$Res call({
 ReportReason? reason, String details, bool showReasonError, ReportAction? busy, bool isReported, bool wasAlreadyReported, bool isBlocked, AppFailure? failure
});




}
/// @nodoc
class _$ReportStateCopyWithImpl<$Res>
    implements $ReportStateCopyWith<$Res> {
  _$ReportStateCopyWithImpl(this._self, this._then);

  final ReportState _self;
  final $Res Function(ReportState) _then;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = freezed,Object? details = null,Object? showReasonError = null,Object? busy = freezed,Object? isReported = null,Object? wasAlreadyReported = null,Object? isBlocked = null,Object? failure = freezed,}) {
  return _then(ReportState(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ReportReason?,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,showReasonError: null == showReasonError ? _self.showReasonError : showReasonError // ignore: cast_nullable_to_non_nullable
as bool,busy: freezed == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as ReportAction?,isReported: null == isReported ? _self.isReported : isReported // ignore: cast_nullable_to_non_nullable
as bool,wasAlreadyReported: null == wasAlreadyReported ? _self.wasAlreadyReported : wasAlreadyReported // ignore: cast_nullable_to_non_nullable
as bool,isBlocked: null == isBlocked ? _self.isBlocked : isBlocked // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportState].
extension ReportStatePatterns on ReportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportState value)  $default,){
final _that = this;
switch (_that) {
case _ReportState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportState value)?  $default,){
final _that = this;
switch (_that) {
case _ReportState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReportReason? reason,  String details,  bool showReasonError,  ReportAction? busy,  bool isReported,  bool wasAlreadyReported,  bool isBlocked,  AppFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportState() when $default != null:
return $default(_that.reason,_that.details,_that.showReasonError,_that.busy,_that.isReported,_that.wasAlreadyReported,_that.isBlocked,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReportReason? reason,  String details,  bool showReasonError,  ReportAction? busy,  bool isReported,  bool wasAlreadyReported,  bool isBlocked,  AppFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ReportState():
return $default(_that.reason,_that.details,_that.showReasonError,_that.busy,_that.isReported,_that.wasAlreadyReported,_that.isBlocked,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReportReason? reason,  String details,  bool showReasonError,  ReportAction? busy,  bool isReported,  bool wasAlreadyReported,  bool isBlocked,  AppFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ReportState() when $default != null:
return $default(_that.reason,_that.details,_that.showReasonError,_that.busy,_that.isReported,_that.wasAlreadyReported,_that.isBlocked,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ReportState implements ReportState {
  const _ReportState({this.reason, this.details = '', this.showReasonError = false, this.busy, this.isReported = false, this.wasAlreadyReported = false, this.isBlocked = false, this.failure});
  

@override final  ReportReason? reason;
@override@JsonKey() final  String details;
/// Set when Report was tapped without a reason.
@override@JsonKey() final  bool showReasonError;
@override final  ReportAction? busy;
/// The report was sent; the sheet then only offers to block.
@override@JsonKey() final  bool isReported;
/// The person already had an open report from this user.
@override@JsonKey() final  bool wasAlreadyReported;
/// Blocking succeeded; the sheet closes.
@override@JsonKey() final  bool isBlocked;
@override final  AppFailure? failure;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportStateCopyWith<_ReportState> get copyWith => __$ReportStateCopyWithImpl<_ReportState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportState&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.details, details) || other.details == details)&&(identical(other.showReasonError, showReasonError) || other.showReasonError == showReasonError)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.isReported, isReported) || other.isReported == isReported)&&(identical(other.wasAlreadyReported, wasAlreadyReported) || other.wasAlreadyReported == wasAlreadyReported)&&(identical(other.isBlocked, isBlocked) || other.isBlocked == isBlocked)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,details,showReasonError,busy,isReported,wasAlreadyReported,isBlocked,failure);
}

@override
String toString() {
    return 'ReportState(reason: $reason, details: $details, showReasonError: $showReasonError, busy: $busy, isReported: $isReported, wasAlreadyReported: $wasAlreadyReported, isBlocked: $isBlocked, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ReportStateCopyWith<$Res> implements $ReportStateCopyWith<$Res> {
  factory _$ReportStateCopyWith(_ReportState value, $Res Function(_ReportState) _then) = __$ReportStateCopyWithImpl;
@override @useResult
$Res call({
 ReportReason? reason, String details, bool showReasonError, ReportAction? busy, bool isReported, bool wasAlreadyReported, bool isBlocked, AppFailure? failure
});




}
/// @nodoc
class __$ReportStateCopyWithImpl<$Res>
    implements _$ReportStateCopyWith<$Res> {
  __$ReportStateCopyWithImpl(this._self, this._then);

  final _ReportState _self;
  final $Res Function(_ReportState) _then;

/// Create a copy of ReportState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = freezed,Object? details = null,Object? showReasonError = null,Object? busy = freezed,Object? isReported = null,Object? wasAlreadyReported = null,Object? isBlocked = null,Object? failure = freezed,}) {
  return _then(_ReportState(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ReportReason?,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,showReasonError: null == showReasonError ? _self.showReasonError : showReasonError // ignore: cast_nullable_to_non_nullable
as bool,busy: freezed == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as ReportAction?,isReported: null == isReported ? _self.isReported : isReported // ignore: cast_nullable_to_non_nullable
as bool,wasAlreadyReported: null == wasAlreadyReported ? _self.wasAlreadyReported : wasAlreadyReported // ignore: cast_nullable_to_non_nullable
as bool,isBlocked: null == isBlocked ? _self.isBlocked : isBlocked // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
