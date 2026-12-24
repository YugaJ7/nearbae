// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountSettings {

 bool get nearbyOrders; bool get requests; bool get orderUpdates; bool get messages;/// Order runs are v2: kept, but not shown.
 bool get orderRuns;/// Server-side theme value; the app keeps its theme on the device.
 String get theme;
/// Create a copy of AccountSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountSettingsCopyWith<AccountSettings> get copyWith => _$AccountSettingsCopyWithImpl<AccountSettings>(this as AccountSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountSettings&&(identical(other.nearbyOrders, _this.nearbyOrders) || other.nearbyOrders == _this.nearbyOrders)&&(identical(other.requests, _this.requests) || other.requests == _this.requests)&&(identical(other.orderUpdates, _this.orderUpdates) || other.orderUpdates == _this.orderUpdates)&&(identical(other.messages, _this.messages) || other.messages == _this.messages)&&(identical(other.orderRuns, _this.orderRuns) || other.orderRuns == _this.orderRuns)&&(identical(other.theme, _this.theme) || other.theme == _this.theme));
}


@override
int get hashCode {
  final _this = this as AccountSettings;
  return Object.hash(runtimeType,_this.nearbyOrders,_this.requests,_this.orderUpdates,_this.messages,_this.orderRuns,_this.theme);
}

@override
String toString() {
  final _this = this as AccountSettings;
  return 'AccountSettings(nearbyOrders: ${_this.nearbyOrders}, requests: ${_this.requests}, orderUpdates: ${_this.orderUpdates}, messages: ${_this.messages}, orderRuns: ${_this.orderRuns}, theme: ${_this.theme})';
}


}

/// @nodoc
abstract mixin class $AccountSettingsCopyWith<$Res>  {
  factory $AccountSettingsCopyWith(AccountSettings value, $Res Function(AccountSettings) _then) = _$AccountSettingsCopyWithImpl;
@useResult
$Res call({
 bool nearbyOrders, bool requests, bool orderUpdates, bool messages, bool orderRuns, String theme
});




}
/// @nodoc
class _$AccountSettingsCopyWithImpl<$Res>
    implements $AccountSettingsCopyWith<$Res> {
  _$AccountSettingsCopyWithImpl(this._self, this._then);

  final AccountSettings _self;
  final $Res Function(AccountSettings) _then;

/// Create a copy of AccountSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nearbyOrders = null,Object? requests = null,Object? orderUpdates = null,Object? messages = null,Object? orderRuns = null,Object? theme = null,}) {
  return _then(AccountSettings(
nearbyOrders: null == nearbyOrders ? _self.nearbyOrders : nearbyOrders // ignore: cast_nullable_to_non_nullable
as bool,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as bool,orderUpdates: null == orderUpdates ? _self.orderUpdates : orderUpdates // ignore: cast_nullable_to_non_nullable
as bool,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as bool,orderRuns: null == orderRuns ? _self.orderRuns : orderRuns // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountSettings].
extension AccountSettingsPatterns on AccountSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountSettings value)  $default,){
final _that = this;
switch (_that) {
case _AccountSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AccountSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool nearbyOrders,  bool requests,  bool orderUpdates,  bool messages,  bool orderRuns,  String theme)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountSettings() when $default != null:
return $default(_that.nearbyOrders,_that.requests,_that.orderUpdates,_that.messages,_that.orderRuns,_that.theme);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool nearbyOrders,  bool requests,  bool orderUpdates,  bool messages,  bool orderRuns,  String theme)  $default,) {final _that = this;
switch (_that) {
case _AccountSettings():
return $default(_that.nearbyOrders,_that.requests,_that.orderUpdates,_that.messages,_that.orderRuns,_that.theme);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool nearbyOrders,  bool requests,  bool orderUpdates,  bool messages,  bool orderRuns,  String theme)?  $default,) {final _that = this;
switch (_that) {
case _AccountSettings() when $default != null:
return $default(_that.nearbyOrders,_that.requests,_that.orderUpdates,_that.messages,_that.orderRuns,_that.theme);case _:
  return null;

}
}

}

/// @nodoc


class _AccountSettings extends AccountSettings {
  const _AccountSettings({required this.nearbyOrders, required this.requests, required this.orderUpdates, required this.messages, required this.orderRuns, required this.theme}): super._();
  

@override final  bool nearbyOrders;
@override final  bool requests;
@override final  bool orderUpdates;
@override final  bool messages;
/// Order runs are v2: kept, but not shown.
@override final  bool orderRuns;
/// Server-side theme value; the app keeps its theme on the device.
@override final  String theme;

/// Create a copy of AccountSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountSettingsCopyWith<_AccountSettings> get copyWith => __$AccountSettingsCopyWithImpl<_AccountSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountSettings&&(identical(other.nearbyOrders, nearbyOrders) || other.nearbyOrders == nearbyOrders)&&(identical(other.requests, requests) || other.requests == requests)&&(identical(other.orderUpdates, orderUpdates) || other.orderUpdates == orderUpdates)&&(identical(other.messages, messages) || other.messages == messages)&&(identical(other.orderRuns, orderRuns) || other.orderRuns == orderRuns)&&(identical(other.theme, theme) || other.theme == theme));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nearbyOrders,requests,orderUpdates,messages,orderRuns,theme);
}

@override
String toString() {
    return 'AccountSettings(nearbyOrders: $nearbyOrders, requests: $requests, orderUpdates: $orderUpdates, messages: $messages, orderRuns: $orderRuns, theme: $theme)';
}


}

/// @nodoc
abstract mixin class _$AccountSettingsCopyWith<$Res> implements $AccountSettingsCopyWith<$Res> {
  factory _$AccountSettingsCopyWith(_AccountSettings value, $Res Function(_AccountSettings) _then) = __$AccountSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool nearbyOrders, bool requests, bool orderUpdates, bool messages, bool orderRuns, String theme
});




}
/// @nodoc
class __$AccountSettingsCopyWithImpl<$Res>
    implements _$AccountSettingsCopyWith<$Res> {
  __$AccountSettingsCopyWithImpl(this._self, this._then);

  final _AccountSettings _self;
  final $Res Function(_AccountSettings) _then;

/// Create a copy of AccountSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nearbyOrders = null,Object? requests = null,Object? orderUpdates = null,Object? messages = null,Object? orderRuns = null,Object? theme = null,}) {
  return _then(_AccountSettings(
nearbyOrders: null == nearbyOrders ? _self.nearbyOrders : nearbyOrders // ignore: cast_nullable_to_non_nullable
as bool,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as bool,orderUpdates: null == orderUpdates ? _self.orderUpdates : orderUpdates // ignore: cast_nullable_to_non_nullable
as bool,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as bool,orderRuns: null == orderRuns ? _self.orderRuns : orderRuns // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
