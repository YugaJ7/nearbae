// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_item_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MemberItemRequest {


/// Create a copy of MemberItemRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberItemRequestCopyWith<MemberItemRequest> get copyWith => _$MemberItemRequestCopyWithImpl<MemberItemRequest>(this as MemberItemRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MemberItemRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberItemRequest&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.shareInr, _this.shareInr) || other.shareInr == _this.shareInr));
}


@override
int get hashCode {
  final _this = this as MemberItemRequest;
  return Object.hash(runtimeType,_this.item,_this.shareInr);
}

@override
String toString() {
  final _this = this as MemberItemRequest;
  return 'MemberItemRequest(item: ${_this.item}, shareInr: ${_this.shareInr})';
}


}

/// @nodoc
abstract mixin class $MemberItemRequestCopyWith<$Res>  {
  factory $MemberItemRequestCopyWith(MemberItemRequest value, $Res Function(MemberItemRequest) _then) = _$MemberItemRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) ItemSnapshot item,@JsonKey(required: true, disallowNullValue: true, fromJson: MemberItemRequest._read_shareInr, toJson: MemberItemRequest._write_shareInr) int shareInr
});


$ItemSnapshotCopyWith<$Res> get item;

}
/// @nodoc
class _$MemberItemRequestCopyWithImpl<$Res>
    implements $MemberItemRequestCopyWith<$Res> {
  _$MemberItemRequestCopyWithImpl(this._self, this._then);

  final MemberItemRequest _self;
  final $Res Function(MemberItemRequest) _then;

/// Create a copy of MemberItemRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? shareInr = null,}) {
  return _then(MemberItemRequest(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemSnapshot,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of MemberItemRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSnapshotCopyWith<$Res> get item {
  
  return $ItemSnapshotCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// Adds pattern-matching-related methods to [MemberItemRequest].
extension MemberItemRequestPatterns on MemberItemRequest {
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
