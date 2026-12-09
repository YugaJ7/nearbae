// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'legal_acceptance_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LegalAcceptanceRequest {


/// Create a copy of LegalAcceptanceRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalAcceptanceRequestCopyWith<LegalAcceptanceRequest> get copyWith => _$LegalAcceptanceRequestCopyWithImpl<LegalAcceptanceRequest>(this as LegalAcceptanceRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LegalAcceptanceRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalAcceptanceRequest&&(identical(other.termsVersion, _this.termsVersion) || other.termsVersion == _this.termsVersion)&&(identical(other.privacyVersion, _this.privacyVersion) || other.privacyVersion == _this.privacyVersion)&&(identical(other.ageConfirmed, _this.ageConfirmed) || other.ageConfirmed == _this.ageConfirmed));
}


@override
int get hashCode {
  final _this = this as LegalAcceptanceRequest;
  return Object.hash(runtimeType,_this.termsVersion,_this.privacyVersion,_this.ageConfirmed);
}

@override
String toString() {
  final _this = this as LegalAcceptanceRequest;
  return 'LegalAcceptanceRequest(termsVersion: ${_this.termsVersion}, privacyVersion: ${_this.privacyVersion}, ageConfirmed: ${_this.ageConfirmed})';
}


}

/// @nodoc
abstract mixin class $LegalAcceptanceRequestCopyWith<$Res>  {
  factory $LegalAcceptanceRequestCopyWith(LegalAcceptanceRequest value, $Res Function(LegalAcceptanceRequest) _then) = _$LegalAcceptanceRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String termsVersion,@JsonKey(required: true, disallowNullValue: true) String privacyVersion,@JsonKey(required: true, disallowNullValue: true, fromJson: LegalAcceptanceRequest._read_ageConfirmed, toJson: LegalAcceptanceRequest._write_ageConfirmed) LegalAcceptanceRequestAgeConfirmed ageConfirmed
});




}
/// @nodoc
class _$LegalAcceptanceRequestCopyWithImpl<$Res>
    implements $LegalAcceptanceRequestCopyWith<$Res> {
  _$LegalAcceptanceRequestCopyWithImpl(this._self, this._then);

  final LegalAcceptanceRequest _self;
  final $Res Function(LegalAcceptanceRequest) _then;

/// Create a copy of LegalAcceptanceRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? termsVersion = null,Object? privacyVersion = null,Object? ageConfirmed = null,}) {
  return _then(LegalAcceptanceRequest(
termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as String,privacyVersion: null == privacyVersion ? _self.privacyVersion : privacyVersion // ignore: cast_nullable_to_non_nullable
as String,ageConfirmed: null == ageConfirmed ? _self.ageConfirmed : ageConfirmed // ignore: cast_nullable_to_non_nullable
as LegalAcceptanceRequestAgeConfirmed,
  ));
}

}


/// Adds pattern-matching-related methods to [LegalAcceptanceRequest].
extension LegalAcceptanceRequestPatterns on LegalAcceptanceRequest {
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
