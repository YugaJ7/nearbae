// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mark_read_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MarkReadRequest {


/// Create a copy of MarkReadRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkReadRequestCopyWith<MarkReadRequest> get copyWith => _$MarkReadRequestCopyWithImpl<MarkReadRequest>(this as MarkReadRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MarkReadRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkReadRequest&&const DeepCollectionEquality().equals(other.ids, _this.ids)&&(identical(other.all, _this.all) || other.all == _this.all));
}


@override
int get hashCode {
  final _this = this as MarkReadRequest;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.ids),_this.all);
}

@override
String toString() {
  final _this = this as MarkReadRequest;
  return 'MarkReadRequest(ids: ${_this.ids}, all: ${_this.all})';
}


}

/// @nodoc
abstract mixin class $MarkReadRequestCopyWith<$Res>  {
  factory $MarkReadRequestCopyWith(MarkReadRequest value, $Res Function(MarkReadRequest) _then) = _$MarkReadRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: MarkReadRequest._read_ids, toJson: MarkReadRequest._write_ids) List<ObjectId>? ids,@JsonKey(disallowNullValue: true, includeIfNull: false) bool? all
});




}
/// @nodoc
class _$MarkReadRequestCopyWithImpl<$Res>
    implements $MarkReadRequestCopyWith<$Res> {
  _$MarkReadRequestCopyWithImpl(this._self, this._then);

  final MarkReadRequest _self;
  final $Res Function(MarkReadRequest) _then;

/// Create a copy of MarkReadRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ids = freezed,Object? all = freezed,}) {
  return _then(MarkReadRequest(
ids: freezed == ids ? _self.ids : ids // ignore: cast_nullable_to_non_nullable
as List<ObjectId>?,all: freezed == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [MarkReadRequest].
extension MarkReadRequestPatterns on MarkReadRequest {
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
