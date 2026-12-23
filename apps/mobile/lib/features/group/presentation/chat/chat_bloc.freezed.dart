// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatEvent()';
}


}




/// Adds pattern-matching-related methods to [ChatEvent].
extension ChatEventPatterns on ChatEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ChatLoad value)?  load,TResult Function( ChatLoadOlder value)?  loadOlder,TResult Function( ChatSend value)?  send,TResult Function( ChatQuickReply value)?  quickReply,TResult Function( ChatRetryFailed value)?  retryFailed,TResult Function( ChatIncoming value)?  incoming,TResult Function( ChatReconnected value)?  reconnected,TResult Function( ChatGroupEnded value)?  groupEnded,TResult Function( ChatFlushRequested value)?  flushRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ChatLoad() when load != null:
return load(_that);case ChatLoadOlder() when loadOlder != null:
return loadOlder(_that);case ChatSend() when send != null:
return send(_that);case ChatQuickReply() when quickReply != null:
return quickReply(_that);case ChatRetryFailed() when retryFailed != null:
return retryFailed(_that);case ChatIncoming() when incoming != null:
return incoming(_that);case ChatReconnected() when reconnected != null:
return reconnected(_that);case ChatGroupEnded() when groupEnded != null:
return groupEnded(_that);case ChatFlushRequested() when flushRequested != null:
return flushRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ChatLoad value)  load,required TResult Function( ChatLoadOlder value)  loadOlder,required TResult Function( ChatSend value)  send,required TResult Function( ChatQuickReply value)  quickReply,required TResult Function( ChatRetryFailed value)  retryFailed,required TResult Function( ChatIncoming value)  incoming,required TResult Function( ChatReconnected value)  reconnected,required TResult Function( ChatGroupEnded value)  groupEnded,required TResult Function( ChatFlushRequested value)  flushRequested,}){
final _that = this;
switch (_that) {
case ChatLoad():
return load(_that);case ChatLoadOlder():
return loadOlder(_that);case ChatSend():
return send(_that);case ChatQuickReply():
return quickReply(_that);case ChatRetryFailed():
return retryFailed(_that);case ChatIncoming():
return incoming(_that);case ChatReconnected():
return reconnected(_that);case ChatGroupEnded():
return groupEnded(_that);case ChatFlushRequested():
return flushRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ChatLoad value)?  load,TResult? Function( ChatLoadOlder value)?  loadOlder,TResult? Function( ChatSend value)?  send,TResult? Function( ChatQuickReply value)?  quickReply,TResult? Function( ChatRetryFailed value)?  retryFailed,TResult? Function( ChatIncoming value)?  incoming,TResult? Function( ChatReconnected value)?  reconnected,TResult? Function( ChatGroupEnded value)?  groupEnded,TResult? Function( ChatFlushRequested value)?  flushRequested,}){
final _that = this;
switch (_that) {
case ChatLoad() when load != null:
return load(_that);case ChatLoadOlder() when loadOlder != null:
return loadOlder(_that);case ChatSend() when send != null:
return send(_that);case ChatQuickReply() when quickReply != null:
return quickReply(_that);case ChatRetryFailed() when retryFailed != null:
return retryFailed(_that);case ChatIncoming() when incoming != null:
return incoming(_that);case ChatReconnected() when reconnected != null:
return reconnected(_that);case ChatGroupEnded() when groupEnded != null:
return groupEnded(_that);case ChatFlushRequested() when flushRequested != null:
return flushRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function()?  loadOlder,TResult Function( String body)?  send,TResult Function( String body)?  quickReply,TResult Function( String? clientMessageId)?  retryFailed,TResult Function( ChatMessage message)?  incoming,TResult Function()?  reconnected,TResult Function()?  groupEnded,TResult Function()?  flushRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ChatLoad() when load != null:
return load();case ChatLoadOlder() when loadOlder != null:
return loadOlder();case ChatSend() when send != null:
return send(_that.body);case ChatQuickReply() when quickReply != null:
return quickReply(_that.body);case ChatRetryFailed() when retryFailed != null:
return retryFailed(_that.clientMessageId);case ChatIncoming() when incoming != null:
return incoming(_that.message);case ChatReconnected() when reconnected != null:
return reconnected();case ChatGroupEnded() when groupEnded != null:
return groupEnded();case ChatFlushRequested() when flushRequested != null:
return flushRequested();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function()  loadOlder,required TResult Function( String body)  send,required TResult Function( String body)  quickReply,required TResult Function( String? clientMessageId)  retryFailed,required TResult Function( ChatMessage message)  incoming,required TResult Function()  reconnected,required TResult Function()  groupEnded,required TResult Function()  flushRequested,}) {final _that = this;
switch (_that) {
case ChatLoad():
return load();case ChatLoadOlder():
return loadOlder();case ChatSend():
return send(_that.body);case ChatQuickReply():
return quickReply(_that.body);case ChatRetryFailed():
return retryFailed(_that.clientMessageId);case ChatIncoming():
return incoming(_that.message);case ChatReconnected():
return reconnected();case ChatGroupEnded():
return groupEnded();case ChatFlushRequested():
return flushRequested();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function()?  loadOlder,TResult? Function( String body)?  send,TResult? Function( String body)?  quickReply,TResult? Function( String? clientMessageId)?  retryFailed,TResult? Function( ChatMessage message)?  incoming,TResult? Function()?  reconnected,TResult? Function()?  groupEnded,TResult? Function()?  flushRequested,}) {final _that = this;
switch (_that) {
case ChatLoad() when load != null:
return load();case ChatLoadOlder() when loadOlder != null:
return loadOlder();case ChatSend() when send != null:
return send(_that.body);case ChatQuickReply() when quickReply != null:
return quickReply(_that.body);case ChatRetryFailed() when retryFailed != null:
return retryFailed(_that.clientMessageId);case ChatIncoming() when incoming != null:
return incoming(_that.message);case ChatReconnected() when reconnected != null:
return reconnected();case ChatGroupEnded() when groupEnded != null:
return groupEnded();case ChatFlushRequested() when flushRequested != null:
return flushRequested();case _:
  return null;

}
}

}

/// @nodoc


class ChatLoad implements ChatEvent {
  const ChatLoad();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatLoad);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatEvent.load()';
}


}




/// @nodoc


class ChatLoadOlder implements ChatEvent {
  const ChatLoadOlder();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatLoadOlder);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatEvent.loadOlder()';
}


}




/// @nodoc


class ChatSend implements ChatEvent {
  const ChatSend(this.body);
  

 final  String body;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatSend&&(identical(other.body, body) || other.body == body));
}


@override
int get hashCode {
    return Object.hash(runtimeType,body);
}

@override
String toString() {
    return 'ChatEvent.send(body: $body)';
}


}




/// @nodoc


class ChatQuickReply implements ChatEvent {
  const ChatQuickReply(this.body);
  

 final  String body;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatQuickReply&&(identical(other.body, body) || other.body == body));
}


@override
int get hashCode {
    return Object.hash(runtimeType,body);
}

@override
String toString() {
    return 'ChatEvent.quickReply(body: $body)';
}


}




/// @nodoc


class ChatRetryFailed implements ChatEvent {
  const ChatRetryFailed({this.clientMessageId});
  

 final  String? clientMessageId;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatRetryFailed&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,clientMessageId);
}

@override
String toString() {
    return 'ChatEvent.retryFailed(clientMessageId: $clientMessageId)';
}


}




/// @nodoc


class ChatIncoming implements ChatEvent {
  const ChatIncoming(this.message);
  

 final  ChatMessage message;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatIncoming&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ChatEvent.incoming(message: $message)';
}


}




/// @nodoc


class ChatReconnected implements ChatEvent {
  const ChatReconnected();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatReconnected);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatEvent.reconnected()';
}


}




/// @nodoc


class ChatGroupEnded implements ChatEvent {
  const ChatGroupEnded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatGroupEnded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatEvent.groupEnded()';
}


}




/// @nodoc


class ChatFlushRequested implements ChatEvent {
  const ChatFlushRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatFlushRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatEvent.flushRequested()';
}


}




/// @nodoc
mixin _$ChatState {

 List<ChatMessage> get messages; bool get isLoading; bool get isLoadingOlder; bool get hasMore; String? get nextBefore; String? get errorKey; AppFailure? get failure;
/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatStateCopyWith<ChatState> get copyWith => _$ChatStateCopyWithImpl<ChatState>(this as ChatState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChatState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatState&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isLoadingOlder, _this.isLoadingOlder) || other.isLoadingOlder == _this.isLoadingOlder)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.nextBefore, _this.nextBefore) || other.nextBefore == _this.nextBefore)&&(identical(other.errorKey, _this.errorKey) || other.errorKey == _this.errorKey)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ChatState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.messages),_this.isLoading,_this.isLoadingOlder,_this.hasMore,_this.nextBefore,_this.errorKey,_this.failure);
}

@override
String toString() {
  final _this = this as ChatState;
  return 'ChatState(messages: ${_this.messages}, isLoading: ${_this.isLoading}, isLoadingOlder: ${_this.isLoadingOlder}, hasMore: ${_this.hasMore}, nextBefore: ${_this.nextBefore}, errorKey: ${_this.errorKey}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ChatStateCopyWith<$Res>  {
  factory $ChatStateCopyWith(ChatState value, $Res Function(ChatState) _then) = _$ChatStateCopyWithImpl;
@useResult
$Res call({
 List<ChatMessage> messages, bool isLoading, bool isLoadingOlder, bool hasMore, String? nextBefore, String? errorKey, AppFailure? failure
});




}
/// @nodoc
class _$ChatStateCopyWithImpl<$Res>
    implements $ChatStateCopyWith<$Res> {
  _$ChatStateCopyWithImpl(this._self, this._then);

  final ChatState _self;
  final $Res Function(ChatState) _then;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messages = null,Object? isLoading = null,Object? isLoadingOlder = null,Object? hasMore = null,Object? nextBefore = freezed,Object? errorKey = freezed,Object? failure = freezed,}) {
  return _then(ChatState(
messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isLoadingOlder: null == isLoadingOlder ? _self.isLoadingOlder : isLoadingOlder // ignore: cast_nullable_to_non_nullable
as bool,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatState].
extension ChatStatePatterns on ChatState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatState value)  $default,){
final _that = this;
switch (_that) {
case _ChatState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatState value)?  $default,){
final _that = this;
switch (_that) {
case _ChatState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatMessage> messages,  bool isLoading,  bool isLoadingOlder,  bool hasMore,  String? nextBefore,  String? errorKey,  AppFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatState() when $default != null:
return $default(_that.messages,_that.isLoading,_that.isLoadingOlder,_that.hasMore,_that.nextBefore,_that.errorKey,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatMessage> messages,  bool isLoading,  bool isLoadingOlder,  bool hasMore,  String? nextBefore,  String? errorKey,  AppFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ChatState():
return $default(_that.messages,_that.isLoading,_that.isLoadingOlder,_that.hasMore,_that.nextBefore,_that.errorKey,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatMessage> messages,  bool isLoading,  bool isLoadingOlder,  bool hasMore,  String? nextBefore,  String? errorKey,  AppFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ChatState() when $default != null:
return $default(_that.messages,_that.isLoading,_that.isLoadingOlder,_that.hasMore,_that.nextBefore,_that.errorKey,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ChatState implements ChatState {
  const _ChatState({ List<ChatMessage> messages = const <ChatMessage>[], this.isLoading = false, this.isLoadingOlder = false, this.hasMore = true, this.nextBefore, this.errorKey, this.failure}): _messages = messages;
  

 final  List<ChatMessage> _messages;
@override@JsonKey() List<ChatMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isLoadingOlder;
@override@JsonKey() final  bool hasMore;
@override final  String? nextBefore;
@override final  String? errorKey;
@override final  AppFailure? failure;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatStateCopyWith<_ChatState> get copyWith => __$ChatStateCopyWithImpl<_ChatState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatState&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isLoadingOlder, isLoadingOlder) || other.isLoadingOlder == isLoadingOlder)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore)&&(identical(other.errorKey, errorKey) || other.errorKey == errorKey)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_messages),isLoading,isLoadingOlder,hasMore,nextBefore,errorKey,failure);
}

@override
String toString() {
    return 'ChatState(messages: $messages, isLoading: $isLoading, isLoadingOlder: $isLoadingOlder, hasMore: $hasMore, nextBefore: $nextBefore, errorKey: $errorKey, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ChatStateCopyWith<$Res> implements $ChatStateCopyWith<$Res> {
  factory _$ChatStateCopyWith(_ChatState value, $Res Function(_ChatState) _then) = __$ChatStateCopyWithImpl;
@override @useResult
$Res call({
 List<ChatMessage> messages, bool isLoading, bool isLoadingOlder, bool hasMore, String? nextBefore, String? errorKey, AppFailure? failure
});




}
/// @nodoc
class __$ChatStateCopyWithImpl<$Res>
    implements _$ChatStateCopyWith<$Res> {
  __$ChatStateCopyWithImpl(this._self, this._then);

  final _ChatState _self;
  final $Res Function(_ChatState) _then;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messages = null,Object? isLoading = null,Object? isLoadingOlder = null,Object? hasMore = null,Object? nextBefore = freezed,Object? errorKey = freezed,Object? failure = freezed,}) {
  return _then(_ChatState(
messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isLoadingOlder: null == isLoadingOlder ? _self.isLoadingOlder : isLoadingOlder // ignore: cast_nullable_to_non_nullable
as bool,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
