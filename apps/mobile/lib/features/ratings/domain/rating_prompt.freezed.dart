// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rating_prompt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RatingTarget {

 String get userId; String get firstName; AvatarColorId? get avatarColor;
/// Create a copy of RatingTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingTargetCopyWith<RatingTarget> get copyWith => _$RatingTargetCopyWithImpl<RatingTarget>(this as RatingTarget, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RatingTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingTarget&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.avatarColor, _this.avatarColor) || other.avatarColor == _this.avatarColor));
}


@override
int get hashCode {
  final _this = this as RatingTarget;
  return Object.hash(runtimeType,_this.userId,_this.firstName,_this.avatarColor);
}

@override
String toString() {
  final _this = this as RatingTarget;
  return 'RatingTarget(userId: ${_this.userId}, firstName: ${_this.firstName}, avatarColor: ${_this.avatarColor})';
}


}

/// @nodoc
abstract mixin class $RatingTargetCopyWith<$Res>  {
  factory $RatingTargetCopyWith(RatingTarget value, $Res Function(RatingTarget) _then) = _$RatingTargetCopyWithImpl;
@useResult
$Res call({
 String userId, String firstName, AvatarColorId? avatarColor
});




}
/// @nodoc
class _$RatingTargetCopyWithImpl<$Res>
    implements $RatingTargetCopyWith<$Res> {
  _$RatingTargetCopyWithImpl(this._self, this._then);

  final RatingTarget _self;
  final $Res Function(RatingTarget) _then;

/// Create a copy of RatingTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? firstName = null,Object? avatarColor = freezed,}) {
  return _then(RatingTarget(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,
  ));
}

}


/// Adds pattern-matching-related methods to [RatingTarget].
extension RatingTargetPatterns on RatingTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RatingTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RatingTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RatingTarget value)  $default,){
final _that = this;
switch (_that) {
case _RatingTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RatingTarget value)?  $default,){
final _that = this;
switch (_that) {
case _RatingTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String firstName,  AvatarColorId? avatarColor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RatingTarget() when $default != null:
return $default(_that.userId,_that.firstName,_that.avatarColor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String firstName,  AvatarColorId? avatarColor)  $default,) {final _that = this;
switch (_that) {
case _RatingTarget():
return $default(_that.userId,_that.firstName,_that.avatarColor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String firstName,  AvatarColorId? avatarColor)?  $default,) {final _that = this;
switch (_that) {
case _RatingTarget() when $default != null:
return $default(_that.userId,_that.firstName,_that.avatarColor);case _:
  return null;

}
}

}

/// @nodoc


class _RatingTarget implements RatingTarget {
  const _RatingTarget({required this.userId, required this.firstName, this.avatarColor});
  

@override final  String userId;
@override final  String firstName;
@override final  AvatarColorId? avatarColor;

/// Create a copy of RatingTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RatingTargetCopyWith<_RatingTarget> get copyWith => __$RatingTargetCopyWithImpl<_RatingTarget>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RatingTarget&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.avatarColor, avatarColor) || other.avatarColor == avatarColor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,firstName,avatarColor);
}

@override
String toString() {
    return 'RatingTarget(userId: $userId, firstName: $firstName, avatarColor: $avatarColor)';
}


}

/// @nodoc
abstract mixin class _$RatingTargetCopyWith<$Res> implements $RatingTargetCopyWith<$Res> {
  factory _$RatingTargetCopyWith(_RatingTarget value, $Res Function(_RatingTarget) _then) = __$RatingTargetCopyWithImpl;
@override @useResult
$Res call({
 String userId, String firstName, AvatarColorId? avatarColor
});




}
/// @nodoc
class __$RatingTargetCopyWithImpl<$Res>
    implements _$RatingTargetCopyWith<$Res> {
  __$RatingTargetCopyWithImpl(this._self, this._then);

  final _RatingTarget _self;
  final $Res Function(_RatingTarget) _then;

/// Create a copy of RatingTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? firstName = null,Object? avatarColor = freezed,}) {
  return _then(_RatingTarget(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,
  ));
}


}

/// @nodoc
mixin _$RatingPrompt {

 String get id; String get orderRef; DeliveryPlatform get platform; DateTime get closedAt; DateTime get expiresAt; List<RatingTarget> get targets;
/// Create a copy of RatingPrompt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingPromptCopyWith<RatingPrompt> get copyWith => _$RatingPromptCopyWithImpl<RatingPrompt>(this as RatingPrompt, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RatingPrompt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingPrompt&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderRef, _this.orderRef) || other.orderRef == _this.orderRef)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&const DeepCollectionEquality().equals(other.targets, _this.targets));
}


@override
int get hashCode {
  final _this = this as RatingPrompt;
  return Object.hash(runtimeType,_this.id,_this.orderRef,_this.platform,_this.closedAt,_this.expiresAt,const DeepCollectionEquality().hash(_this.targets));
}

@override
String toString() {
  final _this = this as RatingPrompt;
  return 'RatingPrompt(id: ${_this.id}, orderRef: ${_this.orderRef}, platform: ${_this.platform}, closedAt: ${_this.closedAt}, expiresAt: ${_this.expiresAt}, targets: ${_this.targets})';
}


}

/// @nodoc
abstract mixin class $RatingPromptCopyWith<$Res>  {
  factory $RatingPromptCopyWith(RatingPrompt value, $Res Function(RatingPrompt) _then) = _$RatingPromptCopyWithImpl;
@useResult
$Res call({
 String id, String orderRef, DeliveryPlatform platform, DateTime closedAt, DateTime expiresAt, List<RatingTarget> targets
});




}
/// @nodoc
class _$RatingPromptCopyWithImpl<$Res>
    implements $RatingPromptCopyWith<$Res> {
  _$RatingPromptCopyWithImpl(this._self, this._then);

  final RatingPrompt _self;
  final $Res Function(RatingPrompt) _then;

/// Create a copy of RatingPrompt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderRef = null,Object? platform = null,Object? closedAt = null,Object? expiresAt = null,Object? targets = null,}) {
  return _then(RatingPrompt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderRef: null == orderRef ? _self.orderRef : orderRef // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,closedAt: null == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,targets: null == targets ? _self.targets : targets // ignore: cast_nullable_to_non_nullable
as List<RatingTarget>,
  ));
}

}


/// Adds pattern-matching-related methods to [RatingPrompt].
extension RatingPromptPatterns on RatingPrompt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RatingPrompt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RatingPrompt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RatingPrompt value)  $default,){
final _that = this;
switch (_that) {
case _RatingPrompt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RatingPrompt value)?  $default,){
final _that = this;
switch (_that) {
case _RatingPrompt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String orderRef,  DeliveryPlatform platform,  DateTime closedAt,  DateTime expiresAt,  List<RatingTarget> targets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RatingPrompt() when $default != null:
return $default(_that.id,_that.orderRef,_that.platform,_that.closedAt,_that.expiresAt,_that.targets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String orderRef,  DeliveryPlatform platform,  DateTime closedAt,  DateTime expiresAt,  List<RatingTarget> targets)  $default,) {final _that = this;
switch (_that) {
case _RatingPrompt():
return $default(_that.id,_that.orderRef,_that.platform,_that.closedAt,_that.expiresAt,_that.targets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String orderRef,  DeliveryPlatform platform,  DateTime closedAt,  DateTime expiresAt,  List<RatingTarget> targets)?  $default,) {final _that = this;
switch (_that) {
case _RatingPrompt() when $default != null:
return $default(_that.id,_that.orderRef,_that.platform,_that.closedAt,_that.expiresAt,_that.targets);case _:
  return null;

}
}

}

/// @nodoc


class _RatingPrompt implements RatingPrompt {
  const _RatingPrompt({required this.id, required this.orderRef, required this.platform, required this.closedAt, required this.expiresAt, required  List<RatingTarget> targets}): _targets = targets;
  

@override final  String id;
@override final  String orderRef;
@override final  DeliveryPlatform platform;
@override final  DateTime closedAt;
@override final  DateTime expiresAt;
 final  List<RatingTarget> _targets;
@override List<RatingTarget> get targets {
  if (_targets is EqualUnmodifiableListView) return _targets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_targets);
}


/// Create a copy of RatingPrompt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RatingPromptCopyWith<_RatingPrompt> get copyWith => __$RatingPromptCopyWithImpl<_RatingPrompt>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RatingPrompt&&(identical(other.id, id) || other.id == id)&&(identical(other.orderRef, orderRef) || other.orderRef == orderRef)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&const DeepCollectionEquality().equals(other.targets, _targets));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,orderRef,platform,closedAt,expiresAt,const DeepCollectionEquality().hash(_targets));
}

@override
String toString() {
    return 'RatingPrompt(id: $id, orderRef: $orderRef, platform: $platform, closedAt: $closedAt, expiresAt: $expiresAt, targets: $targets)';
}


}

/// @nodoc
abstract mixin class _$RatingPromptCopyWith<$Res> implements $RatingPromptCopyWith<$Res> {
  factory _$RatingPromptCopyWith(_RatingPrompt value, $Res Function(_RatingPrompt) _then) = __$RatingPromptCopyWithImpl;
@override @useResult
$Res call({
 String id, String orderRef, DeliveryPlatform platform, DateTime closedAt, DateTime expiresAt, List<RatingTarget> targets
});




}
/// @nodoc
class __$RatingPromptCopyWithImpl<$Res>
    implements _$RatingPromptCopyWith<$Res> {
  __$RatingPromptCopyWithImpl(this._self, this._then);

  final _RatingPrompt _self;
  final $Res Function(_RatingPrompt) _then;

/// Create a copy of RatingPrompt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderRef = null,Object? platform = null,Object? closedAt = null,Object? expiresAt = null,Object? targets = null,}) {
  return _then(_RatingPrompt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderRef: null == orderRef ? _self.orderRef : orderRef // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,closedAt: null == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,targets: null == targets ? _self._targets : targets // ignore: cast_nullable_to_non_nullable
as List<RatingTarget>,
  ));
}


}

/// @nodoc
mixin _$MemberRatingInput {

 String get toUserId; bool get positive; List<RatingTag> get tags;
/// Create a copy of MemberRatingInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberRatingInputCopyWith<MemberRatingInput> get copyWith => _$MemberRatingInputCopyWithImpl<MemberRatingInput>(this as MemberRatingInput, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MemberRatingInput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberRatingInput&&(identical(other.toUserId, _this.toUserId) || other.toUserId == _this.toUserId)&&(identical(other.positive, _this.positive) || other.positive == _this.positive)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}


@override
int get hashCode {
  final _this = this as MemberRatingInput;
  return Object.hash(runtimeType,_this.toUserId,_this.positive,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as MemberRatingInput;
  return 'MemberRatingInput(toUserId: ${_this.toUserId}, positive: ${_this.positive}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $MemberRatingInputCopyWith<$Res>  {
  factory $MemberRatingInputCopyWith(MemberRatingInput value, $Res Function(MemberRatingInput) _then) = _$MemberRatingInputCopyWithImpl;
@useResult
$Res call({
 String toUserId, bool positive, List<RatingTag> tags
});




}
/// @nodoc
class _$MemberRatingInputCopyWithImpl<$Res>
    implements $MemberRatingInputCopyWith<$Res> {
  _$MemberRatingInputCopyWithImpl(this._self, this._then);

  final MemberRatingInput _self;
  final $Res Function(MemberRatingInput) _then;

/// Create a copy of MemberRatingInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? toUserId = null,Object? positive = null,Object? tags = null,}) {
  return _then(MemberRatingInput(
toUserId: null == toUserId ? _self.toUserId : toUserId // ignore: cast_nullable_to_non_nullable
as String,positive: null == positive ? _self.positive : positive // ignore: cast_nullable_to_non_nullable
as bool,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<RatingTag>,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberRatingInput].
extension MemberRatingInputPatterns on MemberRatingInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberRatingInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberRatingInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberRatingInput value)  $default,){
final _that = this;
switch (_that) {
case _MemberRatingInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberRatingInput value)?  $default,){
final _that = this;
switch (_that) {
case _MemberRatingInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String toUserId,  bool positive,  List<RatingTag> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberRatingInput() when $default != null:
return $default(_that.toUserId,_that.positive,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String toUserId,  bool positive,  List<RatingTag> tags)  $default,) {final _that = this;
switch (_that) {
case _MemberRatingInput():
return $default(_that.toUserId,_that.positive,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String toUserId,  bool positive,  List<RatingTag> tags)?  $default,) {final _that = this;
switch (_that) {
case _MemberRatingInput() when $default != null:
return $default(_that.toUserId,_that.positive,_that.tags);case _:
  return null;

}
}

}

/// @nodoc


class _MemberRatingInput implements MemberRatingInput {
  const _MemberRatingInput({required this.toUserId, required this.positive,  List<RatingTag> tags = const []}): _tags = tags;
  

@override final  String toUserId;
@override final  bool positive;
 final  List<RatingTag> _tags;
@override@JsonKey() List<RatingTag> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of MemberRatingInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberRatingInputCopyWith<_MemberRatingInput> get copyWith => __$MemberRatingInputCopyWithImpl<_MemberRatingInput>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberRatingInput&&(identical(other.toUserId, toUserId) || other.toUserId == toUserId)&&(identical(other.positive, positive) || other.positive == positive)&&const DeepCollectionEquality().equals(other.tags, _tags));
}


@override
int get hashCode {
    return Object.hash(runtimeType,toUserId,positive,const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'MemberRatingInput(toUserId: $toUserId, positive: $positive, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$MemberRatingInputCopyWith<$Res> implements $MemberRatingInputCopyWith<$Res> {
  factory _$MemberRatingInputCopyWith(_MemberRatingInput value, $Res Function(_MemberRatingInput) _then) = __$MemberRatingInputCopyWithImpl;
@override @useResult
$Res call({
 String toUserId, bool positive, List<RatingTag> tags
});




}
/// @nodoc
class __$MemberRatingInputCopyWithImpl<$Res>
    implements _$MemberRatingInputCopyWith<$Res> {
  __$MemberRatingInputCopyWithImpl(this._self, this._then);

  final _MemberRatingInput _self;
  final $Res Function(_MemberRatingInput) _then;

/// Create a copy of MemberRatingInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? toUserId = null,Object? positive = null,Object? tags = null,}) {
  return _then(_MemberRatingInput(
toUserId: null == toUserId ? _self.toUserId : toUserId // ignore: cast_nullable_to_non_nullable
as String,positive: null == positive ? _self.positive : positive // ignore: cast_nullable_to_non_nullable
as bool,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<RatingTag>,
  ));
}


}

// dart format on
