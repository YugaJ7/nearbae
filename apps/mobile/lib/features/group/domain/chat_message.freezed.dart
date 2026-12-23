// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatMessage {

 String get id; ChatMessageType get type; String get body; DateTime get createdAt; String? get clientMessageId; String? get senderId; String? get systemCode; Map<String, Object?> get params; ChatMessageDelivery get delivery;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChatMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.clientMessageId, _this.clientMessageId) || other.clientMessageId == _this.clientMessageId)&&(identical(other.senderId, _this.senderId) || other.senderId == _this.senderId)&&(identical(other.systemCode, _this.systemCode) || other.systemCode == _this.systemCode)&&const DeepCollectionEquality().equals(other.params, _this.params)&&(identical(other.delivery, _this.delivery) || other.delivery == _this.delivery));
}


@override
int get hashCode {
  final _this = this as ChatMessage;
  return Object.hash(runtimeType,_this.id,_this.type,_this.body,_this.createdAt,_this.clientMessageId,_this.senderId,_this.systemCode,const DeepCollectionEquality().hash(_this.params),_this.delivery);
}

@override
String toString() {
  final _this = this as ChatMessage;
  return 'ChatMessage(id: ${_this.id}, type: ${_this.type}, body: ${_this.body}, createdAt: ${_this.createdAt}, clientMessageId: ${_this.clientMessageId}, senderId: ${_this.senderId}, systemCode: ${_this.systemCode}, params: ${_this.params}, delivery: ${_this.delivery})';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 String id, ChatMessageType type, String body, DateTime createdAt, String? clientMessageId, String? senderId, String? systemCode, Map<String, Object?> params, ChatMessageDelivery delivery
});




}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? body = null,Object? createdAt = null,Object? clientMessageId = freezed,Object? senderId = freezed,Object? systemCode = freezed,Object? params = null,Object? delivery = null,}) {
  return _then(ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ChatMessageType,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String?,systemCode: freezed == systemCode ? _self.systemCode : systemCode // ignore: cast_nullable_to_non_nullable
as String?,params: null == params ? _self.params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,delivery: null == delivery ? _self.delivery : delivery // ignore: cast_nullable_to_non_nullable
as ChatMessageDelivery,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ChatMessageType type,  String body,  DateTime createdAt,  String? clientMessageId,  String? senderId,  String? systemCode,  Map<String, Object?> params,  ChatMessageDelivery delivery)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.type,_that.body,_that.createdAt,_that.clientMessageId,_that.senderId,_that.systemCode,_that.params,_that.delivery);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ChatMessageType type,  String body,  DateTime createdAt,  String? clientMessageId,  String? senderId,  String? systemCode,  Map<String, Object?> params,  ChatMessageDelivery delivery)  $default,) {final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that.id,_that.type,_that.body,_that.createdAt,_that.clientMessageId,_that.senderId,_that.systemCode,_that.params,_that.delivery);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ChatMessageType type,  String body,  DateTime createdAt,  String? clientMessageId,  String? senderId,  String? systemCode,  Map<String, Object?> params,  ChatMessageDelivery delivery)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.type,_that.body,_that.createdAt,_that.clientMessageId,_that.senderId,_that.systemCode,_that.params,_that.delivery);case _:
  return null;

}
}

}

/// @nodoc


class _ChatMessage implements ChatMessage {
  const _ChatMessage({required this.id, required this.type, required this.body, required this.createdAt, this.clientMessageId, this.senderId, this.systemCode,  Map<String, Object?> params = const <String, Object?>{}, this.delivery = ChatMessageDelivery.sent}): _params = params;
  

@override final  String id;
@override final  ChatMessageType type;
@override final  String body;
@override final  DateTime createdAt;
@override final  String? clientMessageId;
@override final  String? senderId;
@override final  String? systemCode;
 final  Map<String, Object?> _params;
@override@JsonKey() Map<String, Object?> get params {
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_params);
}

@override@JsonKey() final  ChatMessageDelivery delivery;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageCopyWith<_ChatMessage> get copyWith => __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.systemCode, systemCode) || other.systemCode == systemCode)&&const DeepCollectionEquality().equals(other.params, _params)&&(identical(other.delivery, delivery) || other.delivery == delivery));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,body,createdAt,clientMessageId,senderId,systemCode,const DeepCollectionEquality().hash(_params),delivery);
}

@override
String toString() {
    return 'ChatMessage(id: $id, type: $type, body: $body, createdAt: $createdAt, clientMessageId: $clientMessageId, senderId: $senderId, systemCode: $systemCode, params: $params, delivery: $delivery)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(_ChatMessage value, $Res Function(_ChatMessage) _then) = __$ChatMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, ChatMessageType type, String body, DateTime createdAt, String? clientMessageId, String? senderId, String? systemCode, Map<String, Object?> params, ChatMessageDelivery delivery
});




}
/// @nodoc
class __$ChatMessageCopyWithImpl<$Res>
    implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? body = null,Object? createdAt = null,Object? clientMessageId = freezed,Object? senderId = freezed,Object? systemCode = freezed,Object? params = null,Object? delivery = null,}) {
  return _then(_ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ChatMessageType,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String?,systemCode: freezed == systemCode ? _self.systemCode : systemCode // ignore: cast_nullable_to_non_nullable
as String?,params: null == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,delivery: null == delivery ? _self.delivery : delivery // ignore: cast_nullable_to_non_nullable
as ChatMessageDelivery,
  ));
}


}

/// @nodoc
mixin _$ChatMessagePage {

 List<ChatMessage> get items; String? get nextBefore;
/// Create a copy of ChatMessagePage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessagePageCopyWith<ChatMessagePage> get copyWith => _$ChatMessagePageCopyWithImpl<ChatMessagePage>(this as ChatMessagePage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChatMessagePage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessagePage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextBefore, _this.nextBefore) || other.nextBefore == _this.nextBefore));
}


@override
int get hashCode {
  final _this = this as ChatMessagePage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextBefore);
}

@override
String toString() {
  final _this = this as ChatMessagePage;
  return 'ChatMessagePage(items: ${_this.items}, nextBefore: ${_this.nextBefore})';
}


}

/// @nodoc
abstract mixin class $ChatMessagePageCopyWith<$Res>  {
  factory $ChatMessagePageCopyWith(ChatMessagePage value, $Res Function(ChatMessagePage) _then) = _$ChatMessagePageCopyWithImpl;
@useResult
$Res call({
 List<ChatMessage> items, String? nextBefore
});




}
/// @nodoc
class _$ChatMessagePageCopyWithImpl<$Res>
    implements $ChatMessagePageCopyWith<$Res> {
  _$ChatMessagePageCopyWithImpl(this._self, this._then);

  final ChatMessagePage _self;
  final $Res Function(ChatMessagePage) _then;

/// Create a copy of ChatMessagePage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextBefore = freezed,}) {
  return _then(ChatMessagePage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessagePage].
extension ChatMessagePagePatterns on ChatMessagePage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessagePage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessagePage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessagePage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessagePage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessagePage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessagePage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatMessage> items,  String? nextBefore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessagePage() when $default != null:
return $default(_that.items,_that.nextBefore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatMessage> items,  String? nextBefore)  $default,) {final _that = this;
switch (_that) {
case _ChatMessagePage():
return $default(_that.items,_that.nextBefore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatMessage> items,  String? nextBefore)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessagePage() when $default != null:
return $default(_that.items,_that.nextBefore);case _:
  return null;

}
}

}

/// @nodoc


class _ChatMessagePage implements ChatMessagePage {
  const _ChatMessagePage({required  List<ChatMessage> items, this.nextBefore}): _items = items;
  

 final  List<ChatMessage> _items;
@override List<ChatMessage> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextBefore;

/// Create a copy of ChatMessagePage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessagePageCopyWith<_ChatMessagePage> get copyWith => __$ChatMessagePageCopyWithImpl<_ChatMessagePage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessagePage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextBefore);
}

@override
String toString() {
    return 'ChatMessagePage(items: $items, nextBefore: $nextBefore)';
}


}

/// @nodoc
abstract mixin class _$ChatMessagePageCopyWith<$Res> implements $ChatMessagePageCopyWith<$Res> {
  factory _$ChatMessagePageCopyWith(_ChatMessagePage value, $Res Function(_ChatMessagePage) _then) = __$ChatMessagePageCopyWithImpl;
@override @useResult
$Res call({
 List<ChatMessage> items, String? nextBefore
});




}
/// @nodoc
class __$ChatMessagePageCopyWithImpl<$Res>
    implements _$ChatMessagePageCopyWith<$Res> {
  __$ChatMessagePageCopyWithImpl(this._self, this._then);

  final _ChatMessagePage _self;
  final $Res Function(_ChatMessagePage) _then;

/// Create a copy of ChatMessagePage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextBefore = freezed,}) {
  return _then(_ChatMessagePage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
