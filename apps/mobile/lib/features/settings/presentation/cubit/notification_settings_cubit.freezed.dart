// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_settings_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationSettingsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationSettingsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationSettingsState()';
}


}

/// @nodoc
class $NotificationSettingsStateCopyWith<$Res>  {
$NotificationSettingsStateCopyWith(NotificationSettingsState _, $Res Function(NotificationSettingsState) __);
}


/// Adds pattern-matching-related methods to [NotificationSettingsState].
extension NotificationSettingsStatePatterns on NotificationSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotificationSettingsLoading value)?  loading,TResult Function( NotificationSettingsLoaded value)?  loaded,TResult Function( NotificationSettingsOffline value)?  offline,TResult Function( NotificationSettingsError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotificationSettingsLoading() when loading != null:
return loading(_that);case NotificationSettingsLoaded() when loaded != null:
return loaded(_that);case NotificationSettingsOffline() when offline != null:
return offline(_that);case NotificationSettingsError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotificationSettingsLoading value)  loading,required TResult Function( NotificationSettingsLoaded value)  loaded,required TResult Function( NotificationSettingsOffline value)  offline,required TResult Function( NotificationSettingsError value)  error,}){
final _that = this;
switch (_that) {
case NotificationSettingsLoading():
return loading(_that);case NotificationSettingsLoaded():
return loaded(_that);case NotificationSettingsOffline():
return offline(_that);case NotificationSettingsError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotificationSettingsLoading value)?  loading,TResult? Function( NotificationSettingsLoaded value)?  loaded,TResult? Function( NotificationSettingsOffline value)?  offline,TResult? Function( NotificationSettingsError value)?  error,}){
final _that = this;
switch (_that) {
case NotificationSettingsLoading() when loading != null:
return loading(_that);case NotificationSettingsLoaded() when loaded != null:
return loaded(_that);case NotificationSettingsOffline() when offline != null:
return offline(_that);case NotificationSettingsError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AccountSettings settings,  AppFailure? saveFailure)?  loaded,TResult Function()?  offline,TResult Function( AppFailure failure)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotificationSettingsLoading() when loading != null:
return loading();case NotificationSettingsLoaded() when loaded != null:
return loaded(_that.settings,_that.saveFailure);case NotificationSettingsOffline() when offline != null:
return offline();case NotificationSettingsError() when error != null:
return error(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AccountSettings settings,  AppFailure? saveFailure)  loaded,required TResult Function()  offline,required TResult Function( AppFailure failure)  error,}) {final _that = this;
switch (_that) {
case NotificationSettingsLoading():
return loading();case NotificationSettingsLoaded():
return loaded(_that.settings,_that.saveFailure);case NotificationSettingsOffline():
return offline();case NotificationSettingsError():
return error(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AccountSettings settings,  AppFailure? saveFailure)?  loaded,TResult? Function()?  offline,TResult? Function( AppFailure failure)?  error,}) {final _that = this;
switch (_that) {
case NotificationSettingsLoading() when loading != null:
return loading();case NotificationSettingsLoaded() when loaded != null:
return loaded(_that.settings,_that.saveFailure);case NotificationSettingsOffline() when offline != null:
return offline();case NotificationSettingsError() when error != null:
return error(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class NotificationSettingsLoading implements NotificationSettingsState {
  const NotificationSettingsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationSettingsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationSettingsState.loading()';
}


}




/// @nodoc


class NotificationSettingsLoaded implements NotificationSettingsState {
  const NotificationSettingsLoaded({required this.settings, this.saveFailure});
  

 final  AccountSettings settings;
 final  AppFailure? saveFailure;

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationSettingsLoadedCopyWith<NotificationSettingsLoaded> get copyWith => _$NotificationSettingsLoadedCopyWithImpl<NotificationSettingsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationSettingsLoaded&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.saveFailure, saveFailure) || other.saveFailure == saveFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,settings,saveFailure);
}

@override
String toString() {
    return 'NotificationSettingsState.loaded(settings: $settings, saveFailure: $saveFailure)';
}


}

/// @nodoc
abstract mixin class $NotificationSettingsLoadedCopyWith<$Res> implements $NotificationSettingsStateCopyWith<$Res> {
  factory $NotificationSettingsLoadedCopyWith(NotificationSettingsLoaded value, $Res Function(NotificationSettingsLoaded) _then) = _$NotificationSettingsLoadedCopyWithImpl;
@useResult
$Res call({
 AccountSettings settings, AppFailure? saveFailure
});


$AccountSettingsCopyWith<$Res> get settings;

}
/// @nodoc
class _$NotificationSettingsLoadedCopyWithImpl<$Res>
    implements $NotificationSettingsLoadedCopyWith<$Res> {
  _$NotificationSettingsLoadedCopyWithImpl(this._self, this._then);

  final NotificationSettingsLoaded _self;
  final $Res Function(NotificationSettingsLoaded) _then;

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? settings = null,Object? saveFailure = freezed,}) {
  return _then(NotificationSettingsLoaded(
settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as AccountSettings,saveFailure: freezed == saveFailure ? _self.saveFailure : saveFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountSettingsCopyWith<$Res> get settings {
  
  return $AccountSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}

/// @nodoc


class NotificationSettingsOffline implements NotificationSettingsState {
  const NotificationSettingsOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationSettingsOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationSettingsState.offline()';
}


}




/// @nodoc


class NotificationSettingsError implements NotificationSettingsState {
  const NotificationSettingsError(this.failure);
  

 final  AppFailure failure;

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationSettingsErrorCopyWith<NotificationSettingsError> get copyWith => _$NotificationSettingsErrorCopyWithImpl<NotificationSettingsError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationSettingsError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'NotificationSettingsState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $NotificationSettingsErrorCopyWith<$Res> implements $NotificationSettingsStateCopyWith<$Res> {
  factory $NotificationSettingsErrorCopyWith(NotificationSettingsError value, $Res Function(NotificationSettingsError) _then) = _$NotificationSettingsErrorCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$NotificationSettingsErrorCopyWithImpl<$Res>
    implements $NotificationSettingsErrorCopyWith<$Res> {
  _$NotificationSettingsErrorCopyWithImpl(this._self, this._then);

  final NotificationSettingsError _self;
  final $Res Function(NotificationSettingsError) _then;

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(NotificationSettingsError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
