// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_circle_update.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminCircleUpdate {


/// Create a copy of AdminCircleUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminCircleUpdateCopyWith<AdminCircleUpdate> get copyWith => _$AdminCircleUpdateCopyWithImpl<AdminCircleUpdate>(this as AdminCircleUpdate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminCircleUpdate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminCircleUpdate&&const DeepCollectionEquality().equals(other.emailDomains, _this.emailDomains));
}


@override
int get hashCode {
  final _this = this as AdminCircleUpdate;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.emailDomains));
}

@override
String toString() {
  final _this = this as AdminCircleUpdate;
  return 'AdminCircleUpdate(emailDomains: ${_this.emailDomains})';
}


}

/// @nodoc
abstract mixin class $AdminCircleUpdateCopyWith<$Res>  {
  factory $AdminCircleUpdateCopyWith(AdminCircleUpdate value, $Res Function(AdminCircleUpdate) _then) = _$AdminCircleUpdateCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) List<String> emailDomains
});




}
/// @nodoc
class _$AdminCircleUpdateCopyWithImpl<$Res>
    implements $AdminCircleUpdateCopyWith<$Res> {
  _$AdminCircleUpdateCopyWithImpl(this._self, this._then);

  final AdminCircleUpdate _self;
  final $Res Function(AdminCircleUpdate) _then;

/// Create a copy of AdminCircleUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? emailDomains = null,}) {
  return _then(AdminCircleUpdate(
emailDomains: null == emailDomains ? _self.emailDomains : emailDomains // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminCircleUpdate].
extension AdminCircleUpdatePatterns on AdminCircleUpdate {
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
