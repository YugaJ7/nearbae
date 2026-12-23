// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupItem {


/// Create a copy of GroupItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupItemCopyWith<GroupItem> get copyWith => _$GroupItemCopyWithImpl<GroupItem>(this as GroupItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupItem&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.amountInr, _this.amountInr) || other.amountInr == _this.amountInr));
}


@override
int get hashCode {
  final _this = this as GroupItem;
  return Object.hash(runtimeType,_this.name,_this.quantity,_this.amountInr);
}

@override
String toString() {
  final _this = this as GroupItem;
  return 'GroupItem(name: ${_this.name}, quantity: ${_this.quantity}, amountInr: ${_this.amountInr})';
}


}

/// @nodoc
abstract mixin class $GroupItemCopyWith<$Res>  {
  factory $GroupItemCopyWith(GroupItem value, $Res Function(GroupItem) _then) = _$GroupItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String name,@JsonKey(required: true, disallowNullValue: true, fromJson: GroupItem._read_quantity, toJson: GroupItem._write_quantity) int quantity,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: GroupItem._read_amountInr, toJson: GroupItem._write_amountInr) Inr? amountInr
});


$InrCopyWith<$Res>? get amountInr;

}
/// @nodoc
class _$GroupItemCopyWithImpl<$Res>
    implements $GroupItemCopyWith<$Res> {
  _$GroupItemCopyWithImpl(this._self, this._then);

  final GroupItem _self;
  final $Res Function(GroupItem) _then;

/// Create a copy of GroupItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? quantity = null,Object? amountInr = freezed,}) {
  return _then(GroupItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,amountInr: freezed == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as Inr?,
  ));
}
/// Create a copy of GroupItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res>? get amountInr {
    if (_self.amountInr == null) {
    return null;
  }

  return $InrCopyWith<$Res>(_self.amountInr!, (value) {
    return _then(_self.copyWith(amountInr: value));
  });
}
}


/// Adds pattern-matching-related methods to [GroupItem].
extension GroupItemPatterns on GroupItem {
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
