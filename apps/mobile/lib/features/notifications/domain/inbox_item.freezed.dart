// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inbox_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InboxItem {

 String get id; InboxItemKind get kind;/// Text rendered by the server.
 String get body;/// Deep link as sent by the server; not yet checked against the allow-list.
 String get route; DateTime get createdAt; bool get isRead;
/// Create a copy of InboxItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxItemCopyWith<InboxItem> get copyWith => _$InboxItemCopyWithImpl<InboxItem>(this as InboxItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InboxItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.route, _this.route) || other.route == _this.route)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead));
}


@override
int get hashCode {
  final _this = this as InboxItem;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.body,_this.route,_this.createdAt,_this.isRead);
}

@override
String toString() {
  final _this = this as InboxItem;
  return 'InboxItem(id: ${_this.id}, kind: ${_this.kind}, body: ${_this.body}, route: ${_this.route}, createdAt: ${_this.createdAt}, isRead: ${_this.isRead})';
}


}

/// @nodoc
abstract mixin class $InboxItemCopyWith<$Res>  {
  factory $InboxItemCopyWith(InboxItem value, $Res Function(InboxItem) _then) = _$InboxItemCopyWithImpl;
@useResult
$Res call({
 String id, InboxItemKind kind, String body, String route, DateTime createdAt, bool isRead
});




}
/// @nodoc
class _$InboxItemCopyWithImpl<$Res>
    implements $InboxItemCopyWith<$Res> {
  _$InboxItemCopyWithImpl(this._self, this._then);

  final InboxItem _self;
  final $Res Function(InboxItem) _then;

/// Create a copy of InboxItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? body = null,Object? route = null,Object? createdAt = null,Object? isRead = null,}) {
  return _then(InboxItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as InboxItemKind,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [InboxItem].
extension InboxItemPatterns on InboxItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxItem value)  $default,){
final _that = this;
switch (_that) {
case _InboxItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxItem value)?  $default,){
final _that = this;
switch (_that) {
case _InboxItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  InboxItemKind kind,  String body,  String route,  DateTime createdAt,  bool isRead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxItem() when $default != null:
return $default(_that.id,_that.kind,_that.body,_that.route,_that.createdAt,_that.isRead);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  InboxItemKind kind,  String body,  String route,  DateTime createdAt,  bool isRead)  $default,) {final _that = this;
switch (_that) {
case _InboxItem():
return $default(_that.id,_that.kind,_that.body,_that.route,_that.createdAt,_that.isRead);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  InboxItemKind kind,  String body,  String route,  DateTime createdAt,  bool isRead)?  $default,) {final _that = this;
switch (_that) {
case _InboxItem() when $default != null:
return $default(_that.id,_that.kind,_that.body,_that.route,_that.createdAt,_that.isRead);case _:
  return null;

}
}

}

/// @nodoc


class _InboxItem implements InboxItem {
  const _InboxItem({required this.id, required this.kind, required this.body, required this.route, required this.createdAt, required this.isRead});
  

@override final  String id;
@override final  InboxItemKind kind;
/// Text rendered by the server.
@override final  String body;
/// Deep link as sent by the server; not yet checked against the allow-list.
@override final  String route;
@override final  DateTime createdAt;
@override final  bool isRead;

/// Create a copy of InboxItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxItemCopyWith<_InboxItem> get copyWith => __$InboxItemCopyWithImpl<_InboxItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxItem&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.body, body) || other.body == body)&&(identical(other.route, route) || other.route == route)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isRead, isRead) || other.isRead == isRead));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,body,route,createdAt,isRead);
}

@override
String toString() {
    return 'InboxItem(id: $id, kind: $kind, body: $body, route: $route, createdAt: $createdAt, isRead: $isRead)';
}


}

/// @nodoc
abstract mixin class _$InboxItemCopyWith<$Res> implements $InboxItemCopyWith<$Res> {
  factory _$InboxItemCopyWith(_InboxItem value, $Res Function(_InboxItem) _then) = __$InboxItemCopyWithImpl;
@override @useResult
$Res call({
 String id, InboxItemKind kind, String body, String route, DateTime createdAt, bool isRead
});




}
/// @nodoc
class __$InboxItemCopyWithImpl<$Res>
    implements _$InboxItemCopyWith<$Res> {
  __$InboxItemCopyWithImpl(this._self, this._then);

  final _InboxItem _self;
  final $Res Function(_InboxItem) _then;

/// Create a copy of InboxItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? body = null,Object? route = null,Object? createdAt = null,Object? isRead = null,}) {
  return _then(_InboxItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as InboxItemKind,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$InboxPageData {

 List<InboxItem> get items; int get unreadCount; String? get nextBefore;
/// Create a copy of InboxPageData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxPageDataCopyWith<InboxPageData> get copyWith => _$InboxPageDataCopyWithImpl<InboxPageData>(this as InboxPageData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InboxPageData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxPageData&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&(identical(other.nextBefore, _this.nextBefore) || other.nextBefore == _this.nextBefore));
}


@override
int get hashCode {
  final _this = this as InboxPageData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.unreadCount,_this.nextBefore);
}

@override
String toString() {
  final _this = this as InboxPageData;
  return 'InboxPageData(items: ${_this.items}, unreadCount: ${_this.unreadCount}, nextBefore: ${_this.nextBefore})';
}


}

/// @nodoc
abstract mixin class $InboxPageDataCopyWith<$Res>  {
  factory $InboxPageDataCopyWith(InboxPageData value, $Res Function(InboxPageData) _then) = _$InboxPageDataCopyWithImpl;
@useResult
$Res call({
 List<InboxItem> items, int unreadCount, String? nextBefore
});




}
/// @nodoc
class _$InboxPageDataCopyWithImpl<$Res>
    implements $InboxPageDataCopyWith<$Res> {
  _$InboxPageDataCopyWithImpl(this._self, this._then);

  final InboxPageData _self;
  final $Res Function(InboxPageData) _then;

/// Create a copy of InboxPageData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? unreadCount = null,Object? nextBefore = freezed,}) {
  return _then(InboxPageData(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<InboxItem>,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [InboxPageData].
extension InboxPageDataPatterns on InboxPageData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxPageData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxPageData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxPageData value)  $default,){
final _that = this;
switch (_that) {
case _InboxPageData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxPageData value)?  $default,){
final _that = this;
switch (_that) {
case _InboxPageData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<InboxItem> items,  int unreadCount,  String? nextBefore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxPageData() when $default != null:
return $default(_that.items,_that.unreadCount,_that.nextBefore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<InboxItem> items,  int unreadCount,  String? nextBefore)  $default,) {final _that = this;
switch (_that) {
case _InboxPageData():
return $default(_that.items,_that.unreadCount,_that.nextBefore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<InboxItem> items,  int unreadCount,  String? nextBefore)?  $default,) {final _that = this;
switch (_that) {
case _InboxPageData() when $default != null:
return $default(_that.items,_that.unreadCount,_that.nextBefore);case _:
  return null;

}
}

}

/// @nodoc


class _InboxPageData implements InboxPageData {
  const _InboxPageData({required  List<InboxItem> items, required this.unreadCount, this.nextBefore}): _items = items;
  

 final  List<InboxItem> _items;
@override List<InboxItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int unreadCount;
@override final  String? nextBefore;

/// Create a copy of InboxPageData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxPageDataCopyWith<_InboxPageData> get copyWith => __$InboxPageDataCopyWithImpl<_InboxPageData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxPageData&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),unreadCount,nextBefore);
}

@override
String toString() {
    return 'InboxPageData(items: $items, unreadCount: $unreadCount, nextBefore: $nextBefore)';
}


}

/// @nodoc
abstract mixin class _$InboxPageDataCopyWith<$Res> implements $InboxPageDataCopyWith<$Res> {
  factory _$InboxPageDataCopyWith(_InboxPageData value, $Res Function(_InboxPageData) _then) = __$InboxPageDataCopyWithImpl;
@override @useResult
$Res call({
 List<InboxItem> items, int unreadCount, String? nextBefore
});




}
/// @nodoc
class __$InboxPageDataCopyWithImpl<$Res>
    implements _$InboxPageDataCopyWith<$Res> {
  __$InboxPageDataCopyWithImpl(this._self, this._then);

  final _InboxPageData _self;
  final $Res Function(_InboxPageData) _then;

/// Create a copy of InboxPageData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? unreadCount = null,Object? nextBefore = freezed,}) {
  return _then(_InboxPageData(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<InboxItem>,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
