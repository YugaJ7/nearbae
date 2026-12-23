// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_history_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderHistoryItem {


/// Create a copy of OrderHistoryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderHistoryItemCopyWith<OrderHistoryItem> get copyWith => _$OrderHistoryItemCopyWithImpl<OrderHistoryItem>(this as OrderHistoryItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderHistoryItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.groupSize, _this.groupSize) || other.groupSize == _this.groupSize)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.shareInr, _this.shareInr) || other.shareInr == _this.shareInr)&&(identical(other.feeSavedInr, _this.feeSavedInr) || other.feeSavedInr == _this.feeSavedInr)&&const DeepCollectionEquality().equals(other.coMembers, _this.coMembers)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as OrderHistoryItem;
  return Object.hash(runtimeType,_this.id,_this.closedAt,_this.platform,_this.origin,_this.groupSize,_this.role,_this.cartValueInr,_this.shareInr,_this.feeSavedInr,const DeepCollectionEquality().hash(_this.coMembers),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as OrderHistoryItem;
  return 'OrderHistoryItem(id: ${_this.id}, closedAt: ${_this.closedAt}, platform: ${_this.platform}, origin: ${_this.origin}, groupSize: ${_this.groupSize}, role: ${_this.role}, cartValueInr: ${_this.cartValueInr}, shareInr: ${_this.shareInr}, feeSavedInr: ${_this.feeSavedInr}, coMembers: ${_this.coMembers}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $OrderHistoryItemCopyWith<$Res>  {
  factory $OrderHistoryItemCopyWith(OrderHistoryItem value, $Res Function(OrderHistoryItem) _then) = _$OrderHistoryItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: OrderHistoryItem._read_id, toJson: OrderHistoryItem._write_id) ObjectId id,@JsonKey(required: true, disallowNullValue: true, fromJson: OrderHistoryItem._read_closedAt, toJson: OrderHistoryItem._write_closedAt) DateTime closedAt,@JsonKey(required: true, disallowNullValue: true, fromJson: OrderHistoryItem._read_platform, toJson: OrderHistoryItem._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true, fromJson: OrderHistoryItem._read_origin, toJson: OrderHistoryItem._write_origin) GroupOrigin origin,@JsonKey(required: true, disallowNullValue: true, fromJson: OrderHistoryItem._read_groupSize, toJson: OrderHistoryItem._write_groupSize) int groupSize,@JsonKey(required: true, disallowNullValue: true, fromJson: OrderHistoryItem._read_role, toJson: OrderHistoryItem._write_role) MemberRole role,@JsonKey(required: true, fromJson: OrderHistoryItem._read_cartValueInr, toJson: OrderHistoryItem._write_cartValueInr) Inr cartValueInr,@JsonKey(required: true, fromJson: OrderHistoryItem._read_shareInr, toJson: OrderHistoryItem._write_shareInr) Inr shareInr,@JsonKey(required: true, fromJson: OrderHistoryItem._read_feeSavedInr, toJson: OrderHistoryItem._write_feeSavedInr) Inr feeSavedInr,@JsonKey(required: true, disallowNullValue: true) List<String> coMembers,@JsonKey(readValue: OrderHistoryItem._extras, fromJson: OrderHistoryItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$InrCopyWith<$Res> get cartValueInr;$InrCopyWith<$Res> get shareInr;$InrCopyWith<$Res> get feeSavedInr;

}
/// @nodoc
class _$OrderHistoryItemCopyWithImpl<$Res>
    implements $OrderHistoryItemCopyWith<$Res> {
  _$OrderHistoryItemCopyWithImpl(this._self, this._then);

  final OrderHistoryItem _self;
  final $Res Function(OrderHistoryItem) _then;

/// Create a copy of OrderHistoryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? closedAt = null,Object? platform = null,Object? origin = null,Object? groupSize = null,Object? role = null,Object? cartValueInr = null,Object? shareInr = null,Object? feeSavedInr = null,Object? coMembers = null,Object? additionalProperties = null,}) {
  return _then(OrderHistoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,closedAt: null == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as GroupOrigin,groupSize: null == groupSize ? _self.groupSize : groupSize // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as Inr,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as Inr,feeSavedInr: null == feeSavedInr ? _self.feeSavedInr : feeSavedInr // ignore: cast_nullable_to_non_nullable
as Inr,coMembers: null == coMembers ? _self.coMembers : coMembers // ignore: cast_nullable_to_non_nullable
as List<String>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of OrderHistoryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of OrderHistoryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get cartValueInr {
  
  return $InrCopyWith<$Res>(_self.cartValueInr, (value) {
    return _then(_self.copyWith(cartValueInr: value));
  });
}/// Create a copy of OrderHistoryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get shareInr {
  
  return $InrCopyWith<$Res>(_self.shareInr, (value) {
    return _then(_self.copyWith(shareInr: value));
  });
}/// Create a copy of OrderHistoryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get feeSavedInr {
  
  return $InrCopyWith<$Res>(_self.feeSavedInr, (value) {
    return _then(_self.copyWith(feeSavedInr: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderHistoryItem].
extension OrderHistoryItemPatterns on OrderHistoryItem {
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
