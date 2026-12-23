// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_history_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderHistoryState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderHistoryState()';
}


}

/// @nodoc
class $OrderHistoryStateCopyWith<$Res>  {
$OrderHistoryStateCopyWith(OrderHistoryState _, $Res Function(OrderHistoryState) __);
}


/// Adds pattern-matching-related methods to [OrderHistoryState].
extension OrderHistoryStatePatterns on OrderHistoryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OrderHistoryInitial value)?  initial,TResult Function( OrderHistoryLoading value)?  loading,TResult Function( OrderHistoryEmpty value)?  empty,TResult Function( OrderHistoryLoaded value)?  loaded,TResult Function( OrderHistoryOffline value)?  offline,TResult Function( OrderHistoryError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OrderHistoryInitial() when initial != null:
return initial(_that);case OrderHistoryLoading() when loading != null:
return loading(_that);case OrderHistoryEmpty() when empty != null:
return empty(_that);case OrderHistoryLoaded() when loaded != null:
return loaded(_that);case OrderHistoryOffline() when offline != null:
return offline(_that);case OrderHistoryError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OrderHistoryInitial value)  initial,required TResult Function( OrderHistoryLoading value)  loading,required TResult Function( OrderHistoryEmpty value)  empty,required TResult Function( OrderHistoryLoaded value)  loaded,required TResult Function( OrderHistoryOffline value)  offline,required TResult Function( OrderHistoryError value)  error,}){
final _that = this;
switch (_that) {
case OrderHistoryInitial():
return initial(_that);case OrderHistoryLoading():
return loading(_that);case OrderHistoryEmpty():
return empty(_that);case OrderHistoryLoaded():
return loaded(_that);case OrderHistoryOffline():
return offline(_that);case OrderHistoryError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OrderHistoryInitial value)?  initial,TResult? Function( OrderHistoryLoading value)?  loading,TResult? Function( OrderHistoryEmpty value)?  empty,TResult? Function( OrderHistoryLoaded value)?  loaded,TResult? Function( OrderHistoryOffline value)?  offline,TResult? Function( OrderHistoryError value)?  error,}){
final _that = this;
switch (_that) {
case OrderHistoryInitial() when initial != null:
return initial(_that);case OrderHistoryLoading() when loading != null:
return loading(_that);case OrderHistoryEmpty() when empty != null:
return empty(_that);case OrderHistoryLoaded() when loaded != null:
return loaded(_that);case OrderHistoryOffline() when offline != null:
return offline(_that);case OrderHistoryError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  empty,TResult Function( List<OrderHistoryEntry> items,  OrderHistoryTotals totals,  String? nextBefore,  bool isLoadingMore,  AppFailure? loadMoreFailure)?  loaded,TResult Function()?  offline,TResult Function( AppFailure failure)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OrderHistoryInitial() when initial != null:
return initial();case OrderHistoryLoading() when loading != null:
return loading();case OrderHistoryEmpty() when empty != null:
return empty();case OrderHistoryLoaded() when loaded != null:
return loaded(_that.items,_that.totals,_that.nextBefore,_that.isLoadingMore,_that.loadMoreFailure);case OrderHistoryOffline() when offline != null:
return offline();case OrderHistoryError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  empty,required TResult Function( List<OrderHistoryEntry> items,  OrderHistoryTotals totals,  String? nextBefore,  bool isLoadingMore,  AppFailure? loadMoreFailure)  loaded,required TResult Function()  offline,required TResult Function( AppFailure failure)  error,}) {final _that = this;
switch (_that) {
case OrderHistoryInitial():
return initial();case OrderHistoryLoading():
return loading();case OrderHistoryEmpty():
return empty();case OrderHistoryLoaded():
return loaded(_that.items,_that.totals,_that.nextBefore,_that.isLoadingMore,_that.loadMoreFailure);case OrderHistoryOffline():
return offline();case OrderHistoryError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  empty,TResult? Function( List<OrderHistoryEntry> items,  OrderHistoryTotals totals,  String? nextBefore,  bool isLoadingMore,  AppFailure? loadMoreFailure)?  loaded,TResult? Function()?  offline,TResult? Function( AppFailure failure)?  error,}) {final _that = this;
switch (_that) {
case OrderHistoryInitial() when initial != null:
return initial();case OrderHistoryLoading() when loading != null:
return loading();case OrderHistoryEmpty() when empty != null:
return empty();case OrderHistoryLoaded() when loaded != null:
return loaded(_that.items,_that.totals,_that.nextBefore,_that.isLoadingMore,_that.loadMoreFailure);case OrderHistoryOffline() when offline != null:
return offline();case OrderHistoryError() when error != null:
return error(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class OrderHistoryInitial implements OrderHistoryState {
  const OrderHistoryInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderHistoryState.initial()';
}


}




/// @nodoc


class OrderHistoryLoading implements OrderHistoryState {
  const OrderHistoryLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderHistoryState.loading()';
}


}




/// @nodoc


class OrderHistoryEmpty implements OrderHistoryState {
  const OrderHistoryEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderHistoryState.empty()';
}


}




/// @nodoc


class OrderHistoryLoaded implements OrderHistoryState {
  const OrderHistoryLoaded({required  List<OrderHistoryEntry> items, required this.totals, this.nextBefore, this.isLoadingMore = false, this.loadMoreFailure}): _items = items;
  

 final  List<OrderHistoryEntry> _items;
 List<OrderHistoryEntry> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  OrderHistoryTotals totals;
 final  String? nextBefore;
@JsonKey() final  bool isLoadingMore;
 final  AppFailure? loadMoreFailure;

/// Create a copy of OrderHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderHistoryLoadedCopyWith<OrderHistoryLoaded> get copyWith => _$OrderHistoryLoadedCopyWithImpl<OrderHistoryLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryLoaded&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totals,nextBefore,isLoadingMore,loadMoreFailure);
}

@override
String toString() {
    return 'OrderHistoryState.loaded(items: $items, totals: $totals, nextBefore: $nextBefore, isLoadingMore: $isLoadingMore, loadMoreFailure: $loadMoreFailure)';
}


}

/// @nodoc
abstract mixin class $OrderHistoryLoadedCopyWith<$Res> implements $OrderHistoryStateCopyWith<$Res> {
  factory $OrderHistoryLoadedCopyWith(OrderHistoryLoaded value, $Res Function(OrderHistoryLoaded) _then) = _$OrderHistoryLoadedCopyWithImpl;
@useResult
$Res call({
 List<OrderHistoryEntry> items, OrderHistoryTotals totals, String? nextBefore, bool isLoadingMore, AppFailure? loadMoreFailure
});


$OrderHistoryTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class _$OrderHistoryLoadedCopyWithImpl<$Res>
    implements $OrderHistoryLoadedCopyWith<$Res> {
  _$OrderHistoryLoadedCopyWithImpl(this._self, this._then);

  final OrderHistoryLoaded _self;
  final $Res Function(OrderHistoryLoaded) _then;

/// Create a copy of OrderHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totals = null,Object? nextBefore = freezed,Object? isLoadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(OrderHistoryLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderHistoryEntry>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as OrderHistoryTotals,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of OrderHistoryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderHistoryTotalsCopyWith<$Res> get totals {
  
  return $OrderHistoryTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}

/// @nodoc


class OrderHistoryOffline implements OrderHistoryState {
  const OrderHistoryOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderHistoryState.offline()';
}


}




/// @nodoc


class OrderHistoryError implements OrderHistoryState {
  const OrderHistoryError(this.failure);
  

 final  AppFailure failure;

/// Create a copy of OrderHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderHistoryErrorCopyWith<OrderHistoryError> get copyWith => _$OrderHistoryErrorCopyWithImpl<OrderHistoryError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'OrderHistoryState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $OrderHistoryErrorCopyWith<$Res> implements $OrderHistoryStateCopyWith<$Res> {
  factory $OrderHistoryErrorCopyWith(OrderHistoryError value, $Res Function(OrderHistoryError) _then) = _$OrderHistoryErrorCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$OrderHistoryErrorCopyWithImpl<$Res>
    implements $OrderHistoryErrorCopyWith<$Res> {
  _$OrderHistoryErrorCopyWithImpl(this._self, this._then);

  final OrderHistoryError _self;
  final $Res Function(OrderHistoryError) _then;

/// Create a copy of OrderHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(OrderHistoryError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
