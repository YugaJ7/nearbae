// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_history_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderHistoryEntry {

 String get id; DateTime get closedAt; DeliveryPlatform get platform; int get groupSize; OrderRole get role; int get cartValueInr; int get shareInr; int get feeSavedInr; List<String> get coMembers;
/// Create a copy of OrderHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderHistoryEntryCopyWith<OrderHistoryEntry> get copyWith => _$OrderHistoryEntryCopyWithImpl<OrderHistoryEntry>(this as OrderHistoryEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderHistoryEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.groupSize, _this.groupSize) || other.groupSize == _this.groupSize)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.shareInr, _this.shareInr) || other.shareInr == _this.shareInr)&&(identical(other.feeSavedInr, _this.feeSavedInr) || other.feeSavedInr == _this.feeSavedInr)&&const DeepCollectionEquality().equals(other.coMembers, _this.coMembers));
}


@override
int get hashCode {
  final _this = this as OrderHistoryEntry;
  return Object.hash(runtimeType,_this.id,_this.closedAt,_this.platform,_this.groupSize,_this.role,_this.cartValueInr,_this.shareInr,_this.feeSavedInr,const DeepCollectionEquality().hash(_this.coMembers));
}

@override
String toString() {
  final _this = this as OrderHistoryEntry;
  return 'OrderHistoryEntry(id: ${_this.id}, closedAt: ${_this.closedAt}, platform: ${_this.platform}, groupSize: ${_this.groupSize}, role: ${_this.role}, cartValueInr: ${_this.cartValueInr}, shareInr: ${_this.shareInr}, feeSavedInr: ${_this.feeSavedInr}, coMembers: ${_this.coMembers})';
}


}

/// @nodoc
abstract mixin class $OrderHistoryEntryCopyWith<$Res>  {
  factory $OrderHistoryEntryCopyWith(OrderHistoryEntry value, $Res Function(OrderHistoryEntry) _then) = _$OrderHistoryEntryCopyWithImpl;
@useResult
$Res call({
 String id, DateTime closedAt, DeliveryPlatform platform, int groupSize, OrderRole role, int cartValueInr, int shareInr, int feeSavedInr, List<String> coMembers
});




}
/// @nodoc
class _$OrderHistoryEntryCopyWithImpl<$Res>
    implements $OrderHistoryEntryCopyWith<$Res> {
  _$OrderHistoryEntryCopyWithImpl(this._self, this._then);

  final OrderHistoryEntry _self;
  final $Res Function(OrderHistoryEntry) _then;

/// Create a copy of OrderHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? closedAt = null,Object? platform = null,Object? groupSize = null,Object? role = null,Object? cartValueInr = null,Object? shareInr = null,Object? feeSavedInr = null,Object? coMembers = null,}) {
  return _then(OrderHistoryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,closedAt: null == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,groupSize: null == groupSize ? _self.groupSize : groupSize // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as OrderRole,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as int,feeSavedInr: null == feeSavedInr ? _self.feeSavedInr : feeSavedInr // ignore: cast_nullable_to_non_nullable
as int,coMembers: null == coMembers ? _self.coMembers : coMembers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderHistoryEntry].
extension OrderHistoryEntryPatterns on OrderHistoryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderHistoryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderHistoryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderHistoryEntry value)  $default,){
final _that = this;
switch (_that) {
case _OrderHistoryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderHistoryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _OrderHistoryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime closedAt,  DeliveryPlatform platform,  int groupSize,  OrderRole role,  int cartValueInr,  int shareInr,  int feeSavedInr,  List<String> coMembers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderHistoryEntry() when $default != null:
return $default(_that.id,_that.closedAt,_that.platform,_that.groupSize,_that.role,_that.cartValueInr,_that.shareInr,_that.feeSavedInr,_that.coMembers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime closedAt,  DeliveryPlatform platform,  int groupSize,  OrderRole role,  int cartValueInr,  int shareInr,  int feeSavedInr,  List<String> coMembers)  $default,) {final _that = this;
switch (_that) {
case _OrderHistoryEntry():
return $default(_that.id,_that.closedAt,_that.platform,_that.groupSize,_that.role,_that.cartValueInr,_that.shareInr,_that.feeSavedInr,_that.coMembers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime closedAt,  DeliveryPlatform platform,  int groupSize,  OrderRole role,  int cartValueInr,  int shareInr,  int feeSavedInr,  List<String> coMembers)?  $default,) {final _that = this;
switch (_that) {
case _OrderHistoryEntry() when $default != null:
return $default(_that.id,_that.closedAt,_that.platform,_that.groupSize,_that.role,_that.cartValueInr,_that.shareInr,_that.feeSavedInr,_that.coMembers);case _:
  return null;

}
}

}

/// @nodoc


class _OrderHistoryEntry implements OrderHistoryEntry {
  const _OrderHistoryEntry({required this.id, required this.closedAt, required this.platform, required this.groupSize, required this.role, required this.cartValueInr, required this.shareInr, required this.feeSavedInr, required  List<String> coMembers}): _coMembers = coMembers;
  

@override final  String id;
@override final  DateTime closedAt;
@override final  DeliveryPlatform platform;
@override final  int groupSize;
@override final  OrderRole role;
@override final  int cartValueInr;
@override final  int shareInr;
@override final  int feeSavedInr;
 final  List<String> _coMembers;
@override List<String> get coMembers {
  if (_coMembers is EqualUnmodifiableListView) return _coMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_coMembers);
}


/// Create a copy of OrderHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderHistoryEntryCopyWith<_OrderHistoryEntry> get copyWith => __$OrderHistoryEntryCopyWithImpl<_OrderHistoryEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderHistoryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.groupSize, groupSize) || other.groupSize == groupSize)&&(identical(other.role, role) || other.role == role)&&(identical(other.cartValueInr, cartValueInr) || other.cartValueInr == cartValueInr)&&(identical(other.shareInr, shareInr) || other.shareInr == shareInr)&&(identical(other.feeSavedInr, feeSavedInr) || other.feeSavedInr == feeSavedInr)&&const DeepCollectionEquality().equals(other.coMembers, _coMembers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,closedAt,platform,groupSize,role,cartValueInr,shareInr,feeSavedInr,const DeepCollectionEquality().hash(_coMembers));
}

@override
String toString() {
    return 'OrderHistoryEntry(id: $id, closedAt: $closedAt, platform: $platform, groupSize: $groupSize, role: $role, cartValueInr: $cartValueInr, shareInr: $shareInr, feeSavedInr: $feeSavedInr, coMembers: $coMembers)';
}


}

/// @nodoc
abstract mixin class _$OrderHistoryEntryCopyWith<$Res> implements $OrderHistoryEntryCopyWith<$Res> {
  factory _$OrderHistoryEntryCopyWith(_OrderHistoryEntry value, $Res Function(_OrderHistoryEntry) _then) = __$OrderHistoryEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime closedAt, DeliveryPlatform platform, int groupSize, OrderRole role, int cartValueInr, int shareInr, int feeSavedInr, List<String> coMembers
});




}
/// @nodoc
class __$OrderHistoryEntryCopyWithImpl<$Res>
    implements _$OrderHistoryEntryCopyWith<$Res> {
  __$OrderHistoryEntryCopyWithImpl(this._self, this._then);

  final _OrderHistoryEntry _self;
  final $Res Function(_OrderHistoryEntry) _then;

/// Create a copy of OrderHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? closedAt = null,Object? platform = null,Object? groupSize = null,Object? role = null,Object? cartValueInr = null,Object? shareInr = null,Object? feeSavedInr = null,Object? coMembers = null,}) {
  return _then(_OrderHistoryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,closedAt: null == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,groupSize: null == groupSize ? _self.groupSize : groupSize // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as OrderRole,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as int,feeSavedInr: null == feeSavedInr ? _self.feeSavedInr : feeSavedInr // ignore: cast_nullable_to_non_nullable
as int,coMembers: null == coMembers ? _self._coMembers : coMembers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$OrderHistoryTotals {

 int get ordersPooled; int get feesSavedInr;
/// Create a copy of OrderHistoryTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderHistoryTotalsCopyWith<OrderHistoryTotals> get copyWith => _$OrderHistoryTotalsCopyWithImpl<OrderHistoryTotals>(this as OrderHistoryTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderHistoryTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryTotals&&(identical(other.ordersPooled, _this.ordersPooled) || other.ordersPooled == _this.ordersPooled)&&(identical(other.feesSavedInr, _this.feesSavedInr) || other.feesSavedInr == _this.feesSavedInr));
}


@override
int get hashCode {
  final _this = this as OrderHistoryTotals;
  return Object.hash(runtimeType,_this.ordersPooled,_this.feesSavedInr);
}

@override
String toString() {
  final _this = this as OrderHistoryTotals;
  return 'OrderHistoryTotals(ordersPooled: ${_this.ordersPooled}, feesSavedInr: ${_this.feesSavedInr})';
}


}

/// @nodoc
abstract mixin class $OrderHistoryTotalsCopyWith<$Res>  {
  factory $OrderHistoryTotalsCopyWith(OrderHistoryTotals value, $Res Function(OrderHistoryTotals) _then) = _$OrderHistoryTotalsCopyWithImpl;
@useResult
$Res call({
 int ordersPooled, int feesSavedInr
});




}
/// @nodoc
class _$OrderHistoryTotalsCopyWithImpl<$Res>
    implements $OrderHistoryTotalsCopyWith<$Res> {
  _$OrderHistoryTotalsCopyWithImpl(this._self, this._then);

  final OrderHistoryTotals _self;
  final $Res Function(OrderHistoryTotals) _then;

/// Create a copy of OrderHistoryTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ordersPooled = null,Object? feesSavedInr = null,}) {
  return _then(OrderHistoryTotals(
ordersPooled: null == ordersPooled ? _self.ordersPooled : ordersPooled // ignore: cast_nullable_to_non_nullable
as int,feesSavedInr: null == feesSavedInr ? _self.feesSavedInr : feesSavedInr // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderHistoryTotals].
extension OrderHistoryTotalsPatterns on OrderHistoryTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderHistoryTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderHistoryTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderHistoryTotals value)  $default,){
final _that = this;
switch (_that) {
case _OrderHistoryTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderHistoryTotals value)?  $default,){
final _that = this;
switch (_that) {
case _OrderHistoryTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int ordersPooled,  int feesSavedInr)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderHistoryTotals() when $default != null:
return $default(_that.ordersPooled,_that.feesSavedInr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int ordersPooled,  int feesSavedInr)  $default,) {final _that = this;
switch (_that) {
case _OrderHistoryTotals():
return $default(_that.ordersPooled,_that.feesSavedInr);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int ordersPooled,  int feesSavedInr)?  $default,) {final _that = this;
switch (_that) {
case _OrderHistoryTotals() when $default != null:
return $default(_that.ordersPooled,_that.feesSavedInr);case _:
  return null;

}
}

}

/// @nodoc


class _OrderHistoryTotals implements OrderHistoryTotals {
  const _OrderHistoryTotals({required this.ordersPooled, required this.feesSavedInr});
  

@override final  int ordersPooled;
@override final  int feesSavedInr;

/// Create a copy of OrderHistoryTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderHistoryTotalsCopyWith<_OrderHistoryTotals> get copyWith => __$OrderHistoryTotalsCopyWithImpl<_OrderHistoryTotals>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderHistoryTotals&&(identical(other.ordersPooled, ordersPooled) || other.ordersPooled == ordersPooled)&&(identical(other.feesSavedInr, feesSavedInr) || other.feesSavedInr == feesSavedInr));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ordersPooled,feesSavedInr);
}

@override
String toString() {
    return 'OrderHistoryTotals(ordersPooled: $ordersPooled, feesSavedInr: $feesSavedInr)';
}


}

/// @nodoc
abstract mixin class _$OrderHistoryTotalsCopyWith<$Res> implements $OrderHistoryTotalsCopyWith<$Res> {
  factory _$OrderHistoryTotalsCopyWith(_OrderHistoryTotals value, $Res Function(_OrderHistoryTotals) _then) = __$OrderHistoryTotalsCopyWithImpl;
@override @useResult
$Res call({
 int ordersPooled, int feesSavedInr
});




}
/// @nodoc
class __$OrderHistoryTotalsCopyWithImpl<$Res>
    implements _$OrderHistoryTotalsCopyWith<$Res> {
  __$OrderHistoryTotalsCopyWithImpl(this._self, this._then);

  final _OrderHistoryTotals _self;
  final $Res Function(_OrderHistoryTotals) _then;

/// Create a copy of OrderHistoryTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ordersPooled = null,Object? feesSavedInr = null,}) {
  return _then(_OrderHistoryTotals(
ordersPooled: null == ordersPooled ? _self.ordersPooled : ordersPooled // ignore: cast_nullable_to_non_nullable
as int,feesSavedInr: null == feesSavedInr ? _self.feesSavedInr : feesSavedInr // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$OrderHistoryPageData {

 List<OrderHistoryEntry> get items; OrderHistoryTotals get totals; String? get nextBefore;
/// Create a copy of OrderHistoryPageData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderHistoryPageDataCopyWith<OrderHistoryPageData> get copyWith => _$OrderHistoryPageDataCopyWithImpl<OrderHistoryPageData>(this as OrderHistoryPageData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderHistoryPageData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryPageData&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&(identical(other.nextBefore, _this.nextBefore) || other.nextBefore == _this.nextBefore));
}


@override
int get hashCode {
  final _this = this as OrderHistoryPageData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.totals,_this.nextBefore);
}

@override
String toString() {
  final _this = this as OrderHistoryPageData;
  return 'OrderHistoryPageData(items: ${_this.items}, totals: ${_this.totals}, nextBefore: ${_this.nextBefore})';
}


}

/// @nodoc
abstract mixin class $OrderHistoryPageDataCopyWith<$Res>  {
  factory $OrderHistoryPageDataCopyWith(OrderHistoryPageData value, $Res Function(OrderHistoryPageData) _then) = _$OrderHistoryPageDataCopyWithImpl;
@useResult
$Res call({
 List<OrderHistoryEntry> items, OrderHistoryTotals totals, String? nextBefore
});


$OrderHistoryTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class _$OrderHistoryPageDataCopyWithImpl<$Res>
    implements $OrderHistoryPageDataCopyWith<$Res> {
  _$OrderHistoryPageDataCopyWithImpl(this._self, this._then);

  final OrderHistoryPageData _self;
  final $Res Function(OrderHistoryPageData) _then;

/// Create a copy of OrderHistoryPageData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? totals = null,Object? nextBefore = freezed,}) {
  return _then(OrderHistoryPageData(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderHistoryEntry>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as OrderHistoryTotals,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of OrderHistoryPageData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderHistoryTotalsCopyWith<$Res> get totals {
  
  return $OrderHistoryTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderHistoryPageData].
extension OrderHistoryPageDataPatterns on OrderHistoryPageData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderHistoryPageData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderHistoryPageData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderHistoryPageData value)  $default,){
final _that = this;
switch (_that) {
case _OrderHistoryPageData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderHistoryPageData value)?  $default,){
final _that = this;
switch (_that) {
case _OrderHistoryPageData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OrderHistoryEntry> items,  OrderHistoryTotals totals,  String? nextBefore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderHistoryPageData() when $default != null:
return $default(_that.items,_that.totals,_that.nextBefore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OrderHistoryEntry> items,  OrderHistoryTotals totals,  String? nextBefore)  $default,) {final _that = this;
switch (_that) {
case _OrderHistoryPageData():
return $default(_that.items,_that.totals,_that.nextBefore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OrderHistoryEntry> items,  OrderHistoryTotals totals,  String? nextBefore)?  $default,) {final _that = this;
switch (_that) {
case _OrderHistoryPageData() when $default != null:
return $default(_that.items,_that.totals,_that.nextBefore);case _:
  return null;

}
}

}

/// @nodoc


class _OrderHistoryPageData implements OrderHistoryPageData {
  const _OrderHistoryPageData({required  List<OrderHistoryEntry> items, required this.totals, this.nextBefore}): _items = items;
  

 final  List<OrderHistoryEntry> _items;
@override List<OrderHistoryEntry> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  OrderHistoryTotals totals;
@override final  String? nextBefore;

/// Create a copy of OrderHistoryPageData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderHistoryPageDataCopyWith<_OrderHistoryPageData> get copyWith => __$OrderHistoryPageDataCopyWithImpl<_OrderHistoryPageData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderHistoryPageData&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totals,nextBefore);
}

@override
String toString() {
    return 'OrderHistoryPageData(items: $items, totals: $totals, nextBefore: $nextBefore)';
}


}

/// @nodoc
abstract mixin class _$OrderHistoryPageDataCopyWith<$Res> implements $OrderHistoryPageDataCopyWith<$Res> {
  factory _$OrderHistoryPageDataCopyWith(_OrderHistoryPageData value, $Res Function(_OrderHistoryPageData) _then) = __$OrderHistoryPageDataCopyWithImpl;
@override @useResult
$Res call({
 List<OrderHistoryEntry> items, OrderHistoryTotals totals, String? nextBefore
});


@override $OrderHistoryTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class __$OrderHistoryPageDataCopyWithImpl<$Res>
    implements _$OrderHistoryPageDataCopyWith<$Res> {
  __$OrderHistoryPageDataCopyWithImpl(this._self, this._then);

  final _OrderHistoryPageData _self;
  final $Res Function(_OrderHistoryPageData) _then;

/// Create a copy of OrderHistoryPageData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totals = null,Object? nextBefore = freezed,}) {
  return _then(_OrderHistoryPageData(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderHistoryEntry>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as OrderHistoryTotals,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of OrderHistoryPageData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderHistoryTotalsCopyWith<$Res> get totals {
  
  return $OrderHistoryTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}

// dart format on
