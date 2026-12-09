// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppConfig {


/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppConfigCopyWith<AppConfig> get copyWith => _$AppConfigCopyWithImpl<AppConfig>(this as AppConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppConfig&&(identical(other.minSupportedVersion, _this.minSupportedVersion) || other.minSupportedVersion == _this.minSupportedVersion)&&(identical(other.latestVersion, _this.latestVersion) || other.latestVersion == _this.latestVersion)&&const DeepCollectionEquality().equals(other.featureFlags, _this.featureFlags)&&const DeepCollectionEquality().equals(other.platforms, _this.platforms)&&(identical(other.defaultFeeSavedInr, _this.defaultFeeSavedInr) || other.defaultFeeSavedInr == _this.defaultFeeSavedInr)&&(identical(other.webBaseUrl, _this.webBaseUrl) || other.webBaseUrl == _this.webBaseUrl)&&(identical(other.legal, _this.legal) || other.legal == _this.legal)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as AppConfig;
  return Object.hash(runtimeType,_this.minSupportedVersion,_this.latestVersion,const DeepCollectionEquality().hash(_this.featureFlags),const DeepCollectionEquality().hash(_this.platforms),_this.defaultFeeSavedInr,_this.webBaseUrl,_this.legal,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as AppConfig;
  return 'AppConfig(minSupportedVersion: ${_this.minSupportedVersion}, latestVersion: ${_this.latestVersion}, featureFlags: ${_this.featureFlags}, platforms: ${_this.platforms}, defaultFeeSavedInr: ${_this.defaultFeeSavedInr}, webBaseUrl: ${_this.webBaseUrl}, legal: ${_this.legal}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $AppConfigCopyWith<$Res>  {
  factory $AppConfigCopyWith(AppConfig value, $Res Function(AppConfig) _then) = _$AppConfigCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) PlatformVersions minSupportedVersion,@JsonKey(required: true, disallowNullValue: true) PlatformVersions latestVersion,@JsonKey(required: true, disallowNullValue: true) Map<String, bool> featureFlags,@JsonKey(required: true, disallowNullValue: true) List<PlatformConfig> platforms,@JsonKey(required: true, fromJson: AppConfig._read_defaultFeeSavedInr, toJson: AppConfig._write_defaultFeeSavedInr) Inr defaultFeeSavedInr,@JsonKey(required: true, disallowNullValue: true) String webBaseUrl,@JsonKey(required: true, disallowNullValue: true) LegalCurrent legal,@JsonKey(readValue: AppConfig._extras, fromJson: AppConfig._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$PlatformVersionsCopyWith<$Res> get minSupportedVersion;$PlatformVersionsCopyWith<$Res> get latestVersion;$InrCopyWith<$Res> get defaultFeeSavedInr;$LegalCurrentCopyWith<$Res> get legal;

}
/// @nodoc
class _$AppConfigCopyWithImpl<$Res>
    implements $AppConfigCopyWith<$Res> {
  _$AppConfigCopyWithImpl(this._self, this._then);

  final AppConfig _self;
  final $Res Function(AppConfig) _then;

/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minSupportedVersion = null,Object? latestVersion = null,Object? featureFlags = null,Object? platforms = null,Object? defaultFeeSavedInr = null,Object? webBaseUrl = null,Object? legal = null,Object? additionalProperties = null,}) {
  return _then(AppConfig(
minSupportedVersion: null == minSupportedVersion ? _self.minSupportedVersion : minSupportedVersion // ignore: cast_nullable_to_non_nullable
as PlatformVersions,latestVersion: null == latestVersion ? _self.latestVersion : latestVersion // ignore: cast_nullable_to_non_nullable
as PlatformVersions,featureFlags: null == featureFlags ? _self.featureFlags : featureFlags // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,platforms: null == platforms ? _self.platforms : platforms // ignore: cast_nullable_to_non_nullable
as List<PlatformConfig>,defaultFeeSavedInr: null == defaultFeeSavedInr ? _self.defaultFeeSavedInr : defaultFeeSavedInr // ignore: cast_nullable_to_non_nullable
as Inr,webBaseUrl: null == webBaseUrl ? _self.webBaseUrl : webBaseUrl // ignore: cast_nullable_to_non_nullable
as String,legal: null == legal ? _self.legal : legal // ignore: cast_nullable_to_non_nullable
as LegalCurrent,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlatformVersionsCopyWith<$Res> get minSupportedVersion {
  
  return $PlatformVersionsCopyWith<$Res>(_self.minSupportedVersion, (value) {
    return _then(_self.copyWith(minSupportedVersion: value));
  });
}/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlatformVersionsCopyWith<$Res> get latestVersion {
  
  return $PlatformVersionsCopyWith<$Res>(_self.latestVersion, (value) {
    return _then(_self.copyWith(latestVersion: value));
  });
}/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get defaultFeeSavedInr {
  
  return $InrCopyWith<$Res>(_self.defaultFeeSavedInr, (value) {
    return _then(_self.copyWith(defaultFeeSavedInr: value));
  });
}/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegalCurrentCopyWith<$Res> get legal {
  
  return $LegalCurrentCopyWith<$Res>(_self.legal, (value) {
    return _then(_self.copyWith(legal: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppConfig].
extension AppConfigPatterns on AppConfig {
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
