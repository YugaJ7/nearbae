// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupItem {

 String get name; int get quantity; int? get amountInr;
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
 String name, int quantity, int? amountInr
});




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
as int?,
  ));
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupItem value)  $default,){
final _that = this;
switch (_that) {
case _GroupItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupItem value)?  $default,){
final _that = this;
switch (_that) {
case _GroupItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int quantity,  int? amountInr)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupItem() when $default != null:
return $default(_that.name,_that.quantity,_that.amountInr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int quantity,  int? amountInr)  $default,) {final _that = this;
switch (_that) {
case _GroupItem():
return $default(_that.name,_that.quantity,_that.amountInr);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int quantity,  int? amountInr)?  $default,) {final _that = this;
switch (_that) {
case _GroupItem() when $default != null:
return $default(_that.name,_that.quantity,_that.amountInr);case _:
  return null;

}
}

}

/// @nodoc


class _GroupItem implements GroupItem {
  const _GroupItem({required this.name, required this.quantity, this.amountInr});
  

@override final  String name;
@override final  int quantity;
@override final  int? amountInr;

/// Create a copy of GroupItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupItemCopyWith<_GroupItem> get copyWith => __$GroupItemCopyWithImpl<_GroupItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupItem&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.amountInr, amountInr) || other.amountInr == amountInr));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,quantity,amountInr);
}

@override
String toString() {
    return 'GroupItem(name: $name, quantity: $quantity, amountInr: $amountInr)';
}


}

/// @nodoc
abstract mixin class _$GroupItemCopyWith<$Res> implements $GroupItemCopyWith<$Res> {
  factory _$GroupItemCopyWith(_GroupItem value, $Res Function(_GroupItem) _then) = __$GroupItemCopyWithImpl;
@override @useResult
$Res call({
 String name, int quantity, int? amountInr
});




}
/// @nodoc
class __$GroupItemCopyWithImpl<$Res>
    implements _$GroupItemCopyWith<$Res> {
  __$GroupItemCopyWithImpl(this._self, this._then);

  final _GroupItem _self;
  final $Res Function(_GroupItem) _then;

/// Create a copy of GroupItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? quantity = null,Object? amountInr = freezed,}) {
  return _then(_GroupItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,amountInr: freezed == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$MemberPayment {

 MemberPaymentStatus get status; GroupPaymentMethod? get method;
/// Create a copy of MemberPayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberPaymentCopyWith<MemberPayment> get copyWith => _$MemberPaymentCopyWithImpl<MemberPayment>(this as MemberPayment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MemberPayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberPayment&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.method, _this.method) || other.method == _this.method));
}


@override
int get hashCode {
  final _this = this as MemberPayment;
  return Object.hash(runtimeType,_this.status,_this.method);
}

@override
String toString() {
  final _this = this as MemberPayment;
  return 'MemberPayment(status: ${_this.status}, method: ${_this.method})';
}


}

/// @nodoc
abstract mixin class $MemberPaymentCopyWith<$Res>  {
  factory $MemberPaymentCopyWith(MemberPayment value, $Res Function(MemberPayment) _then) = _$MemberPaymentCopyWithImpl;
@useResult
$Res call({
 MemberPaymentStatus status, GroupPaymentMethod? method
});




}
/// @nodoc
class _$MemberPaymentCopyWithImpl<$Res>
    implements $MemberPaymentCopyWith<$Res> {
  _$MemberPaymentCopyWithImpl(this._self, this._then);

  final MemberPayment _self;
  final $Res Function(MemberPayment) _then;

/// Create a copy of MemberPayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? method = freezed,}) {
  return _then(MemberPayment(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MemberPaymentStatus,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as GroupPaymentMethod?,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberPayment].
extension MemberPaymentPatterns on MemberPayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberPayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberPayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberPayment value)  $default,){
final _that = this;
switch (_that) {
case _MemberPayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberPayment value)?  $default,){
final _that = this;
switch (_that) {
case _MemberPayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MemberPaymentStatus status,  GroupPaymentMethod? method)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberPayment() when $default != null:
return $default(_that.status,_that.method);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MemberPaymentStatus status,  GroupPaymentMethod? method)  $default,) {final _that = this;
switch (_that) {
case _MemberPayment():
return $default(_that.status,_that.method);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MemberPaymentStatus status,  GroupPaymentMethod? method)?  $default,) {final _that = this;
switch (_that) {
case _MemberPayment() when $default != null:
return $default(_that.status,_that.method);case _:
  return null;

}
}

}

/// @nodoc


class _MemberPayment extends MemberPayment {
  const _MemberPayment({required this.status, this.method}): super._();
  

@override final  MemberPaymentStatus status;
@override final  GroupPaymentMethod? method;

/// Create a copy of MemberPayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberPaymentCopyWith<_MemberPayment> get copyWith => __$MemberPaymentCopyWithImpl<_MemberPayment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberPayment&&(identical(other.status, status) || other.status == status)&&(identical(other.method, method) || other.method == method));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,method);
}

@override
String toString() {
    return 'MemberPayment(status: $status, method: $method)';
}


}

/// @nodoc
abstract mixin class _$MemberPaymentCopyWith<$Res> implements $MemberPaymentCopyWith<$Res> {
  factory _$MemberPaymentCopyWith(_MemberPayment value, $Res Function(_MemberPayment) _then) = __$MemberPaymentCopyWithImpl;
@override @useResult
$Res call({
 MemberPaymentStatus status, GroupPaymentMethod? method
});




}
/// @nodoc
class __$MemberPaymentCopyWithImpl<$Res>
    implements _$MemberPaymentCopyWith<$Res> {
  __$MemberPaymentCopyWithImpl(this._self, this._then);

  final _MemberPayment _self;
  final $Res Function(_MemberPayment) _then;

/// Create a copy of MemberPayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? method = freezed,}) {
  return _then(_MemberPayment(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MemberPaymentStatus,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as GroupPaymentMethod?,
  ));
}


}

/// @nodoc
mixin _$MeetingPoint {

 String get label; String? get note;
/// Create a copy of MeetingPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeetingPointCopyWith<MeetingPoint> get copyWith => _$MeetingPointCopyWithImpl<MeetingPoint>(this as MeetingPoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MeetingPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeetingPoint&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as MeetingPoint;
  return Object.hash(runtimeType,_this.label,_this.note);
}

@override
String toString() {
  final _this = this as MeetingPoint;
  return 'MeetingPoint(label: ${_this.label}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $MeetingPointCopyWith<$Res>  {
  factory $MeetingPointCopyWith(MeetingPoint value, $Res Function(MeetingPoint) _then) = _$MeetingPointCopyWithImpl;
@useResult
$Res call({
 String label, String? note
});




}
/// @nodoc
class _$MeetingPointCopyWithImpl<$Res>
    implements $MeetingPointCopyWith<$Res> {
  _$MeetingPointCopyWithImpl(this._self, this._then);

  final MeetingPoint _self;
  final $Res Function(MeetingPoint) _then;

/// Create a copy of MeetingPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? note = freezed,}) {
  return _then(MeetingPoint(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MeetingPoint].
extension MeetingPointPatterns on MeetingPoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeetingPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeetingPoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeetingPoint value)  $default,){
final _that = this;
switch (_that) {
case _MeetingPoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeetingPoint value)?  $default,){
final _that = this;
switch (_that) {
case _MeetingPoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeetingPoint() when $default != null:
return $default(_that.label,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String? note)  $default,) {final _that = this;
switch (_that) {
case _MeetingPoint():
return $default(_that.label,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _MeetingPoint() when $default != null:
return $default(_that.label,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _MeetingPoint implements MeetingPoint {
  const _MeetingPoint({required this.label, this.note});
  

@override final  String label;
@override final  String? note;

/// Create a copy of MeetingPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeetingPointCopyWith<_MeetingPoint> get copyWith => __$MeetingPointCopyWithImpl<_MeetingPoint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeetingPoint&&(identical(other.label, label) || other.label == label)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,note);
}

@override
String toString() {
    return 'MeetingPoint(label: $label, note: $note)';
}


}

/// @nodoc
abstract mixin class _$MeetingPointCopyWith<$Res> implements $MeetingPointCopyWith<$Res> {
  factory _$MeetingPointCopyWith(_MeetingPoint value, $Res Function(_MeetingPoint) _then) = __$MeetingPointCopyWithImpl;
@override @useResult
$Res call({
 String label, String? note
});




}
/// @nodoc
class __$MeetingPointCopyWithImpl<$Res>
    implements _$MeetingPointCopyWith<$Res> {
  __$MeetingPointCopyWithImpl(this._self, this._then);

  final _MeetingPoint _self;
  final $Res Function(_MeetingPoint) _then;

/// Create a copy of MeetingPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? note = freezed,}) {
  return _then(_MeetingPoint(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GroupMember {

 String get userId; String get firstName; int get ratingUp; int get ratingDown; GroupMemberRole get role; bool get active; List<GroupItem> get items; int get shareInr; int get cartValueInr; int get gapInr; MemberPayment get payment; bool get itemUnavailable; AvatarColorId? get avatar; DateTime? get receivedAt;
/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupMemberCopyWith<GroupMember> get copyWith => _$GroupMemberCopyWithImpl<GroupMember>(this as GroupMember, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMember&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.ratingUp, _this.ratingUp) || other.ratingUp == _this.ratingUp)&&(identical(other.ratingDown, _this.ratingDown) || other.ratingDown == _this.ratingDown)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.active, _this.active) || other.active == _this.active)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.shareInr, _this.shareInr) || other.shareInr == _this.shareInr)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.gapInr, _this.gapInr) || other.gapInr == _this.gapInr)&&(identical(other.payment, _this.payment) || other.payment == _this.payment)&&(identical(other.itemUnavailable, _this.itemUnavailable) || other.itemUnavailable == _this.itemUnavailable)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.receivedAt, _this.receivedAt) || other.receivedAt == _this.receivedAt));
}


@override
int get hashCode {
  final _this = this as GroupMember;
  return Object.hash(runtimeType,_this.userId,_this.firstName,_this.ratingUp,_this.ratingDown,_this.role,_this.active,const DeepCollectionEquality().hash(_this.items),_this.shareInr,_this.cartValueInr,_this.gapInr,_this.payment,_this.itemUnavailable,_this.avatar,_this.receivedAt);
}

@override
String toString() {
  final _this = this as GroupMember;
  return 'GroupMember(userId: ${_this.userId}, firstName: ${_this.firstName}, ratingUp: ${_this.ratingUp}, ratingDown: ${_this.ratingDown}, role: ${_this.role}, active: ${_this.active}, items: ${_this.items}, shareInr: ${_this.shareInr}, cartValueInr: ${_this.cartValueInr}, gapInr: ${_this.gapInr}, payment: ${_this.payment}, itemUnavailable: ${_this.itemUnavailable}, avatar: ${_this.avatar}, receivedAt: ${_this.receivedAt})';
}


}

/// @nodoc
abstract mixin class $GroupMemberCopyWith<$Res>  {
  factory $GroupMemberCopyWith(GroupMember value, $Res Function(GroupMember) _then) = _$GroupMemberCopyWithImpl;
@useResult
$Res call({
 String userId, String firstName, int ratingUp, int ratingDown, GroupMemberRole role, bool active, List<GroupItem> items, int shareInr, int cartValueInr, int gapInr, MemberPayment payment, bool itemUnavailable, AvatarColorId? avatar, DateTime? receivedAt
});


$MemberPaymentCopyWith<$Res> get payment;

}
/// @nodoc
class _$GroupMemberCopyWithImpl<$Res>
    implements $GroupMemberCopyWith<$Res> {
  _$GroupMemberCopyWithImpl(this._self, this._then);

  final GroupMember _self;
  final $Res Function(GroupMember) _then;

/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? firstName = null,Object? ratingUp = null,Object? ratingDown = null,Object? role = null,Object? active = null,Object? items = null,Object? shareInr = null,Object? cartValueInr = null,Object? gapInr = null,Object? payment = null,Object? itemUnavailable = null,Object? avatar = freezed,Object? receivedAt = freezed,}) {
  return _then(GroupMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as GroupMemberRole,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<GroupItem>,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as int,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,gapInr: null == gapInr ? _self.gapInr : gapInr // ignore: cast_nullable_to_non_nullable
as int,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as MemberPayment,itemUnavailable: null == itemUnavailable ? _self.itemUnavailable : itemUnavailable // ignore: cast_nullable_to_non_nullable
as bool,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberPaymentCopyWith<$Res> get payment {
  
  return $MemberPaymentCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}


/// Adds pattern-matching-related methods to [GroupMember].
extension GroupMemberPatterns on GroupMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupMember value)  $default,){
final _that = this;
switch (_that) {
case _GroupMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupMember value)?  $default,){
final _that = this;
switch (_that) {
case _GroupMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String firstName,  int ratingUp,  int ratingDown,  GroupMemberRole role,  bool active,  List<GroupItem> items,  int shareInr,  int cartValueInr,  int gapInr,  MemberPayment payment,  bool itemUnavailable,  AvatarColorId? avatar,  DateTime? receivedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupMember() when $default != null:
return $default(_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.role,_that.active,_that.items,_that.shareInr,_that.cartValueInr,_that.gapInr,_that.payment,_that.itemUnavailable,_that.avatar,_that.receivedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String firstName,  int ratingUp,  int ratingDown,  GroupMemberRole role,  bool active,  List<GroupItem> items,  int shareInr,  int cartValueInr,  int gapInr,  MemberPayment payment,  bool itemUnavailable,  AvatarColorId? avatar,  DateTime? receivedAt)  $default,) {final _that = this;
switch (_that) {
case _GroupMember():
return $default(_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.role,_that.active,_that.items,_that.shareInr,_that.cartValueInr,_that.gapInr,_that.payment,_that.itemUnavailable,_that.avatar,_that.receivedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String firstName,  int ratingUp,  int ratingDown,  GroupMemberRole role,  bool active,  List<GroupItem> items,  int shareInr,  int cartValueInr,  int gapInr,  MemberPayment payment,  bool itemUnavailable,  AvatarColorId? avatar,  DateTime? receivedAt)?  $default,) {final _that = this;
switch (_that) {
case _GroupMember() when $default != null:
return $default(_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.role,_that.active,_that.items,_that.shareInr,_that.cartValueInr,_that.gapInr,_that.payment,_that.itemUnavailable,_that.avatar,_that.receivedAt);case _:
  return null;

}
}

}

/// @nodoc


class _GroupMember implements GroupMember {
  const _GroupMember({required this.userId, required this.firstName, required this.ratingUp, required this.ratingDown, required this.role, required this.active, required  List<GroupItem> items, required this.shareInr, required this.cartValueInr, required this.gapInr, required this.payment, required this.itemUnavailable, this.avatar, this.receivedAt}): _items = items;
  

@override final  String userId;
@override final  String firstName;
@override final  int ratingUp;
@override final  int ratingDown;
@override final  GroupMemberRole role;
@override final  bool active;
 final  List<GroupItem> _items;
@override List<GroupItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int shareInr;
@override final  int cartValueInr;
@override final  int gapInr;
@override final  MemberPayment payment;
@override final  bool itemUnavailable;
@override final  AvatarColorId? avatar;
@override final  DateTime? receivedAt;

/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupMemberCopyWith<_GroupMember> get copyWith => __$GroupMemberCopyWithImpl<_GroupMember>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupMember&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.ratingUp, ratingUp) || other.ratingUp == ratingUp)&&(identical(other.ratingDown, ratingDown) || other.ratingDown == ratingDown)&&(identical(other.role, role) || other.role == role)&&(identical(other.active, active) || other.active == active)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.shareInr, shareInr) || other.shareInr == shareInr)&&(identical(other.cartValueInr, cartValueInr) || other.cartValueInr == cartValueInr)&&(identical(other.gapInr, gapInr) || other.gapInr == gapInr)&&(identical(other.payment, payment) || other.payment == payment)&&(identical(other.itemUnavailable, itemUnavailable) || other.itemUnavailable == itemUnavailable)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,firstName,ratingUp,ratingDown,role,active,const DeepCollectionEquality().hash(_items),shareInr,cartValueInr,gapInr,payment,itemUnavailable,avatar,receivedAt);
}

@override
String toString() {
    return 'GroupMember(userId: $userId, firstName: $firstName, ratingUp: $ratingUp, ratingDown: $ratingDown, role: $role, active: $active, items: $items, shareInr: $shareInr, cartValueInr: $cartValueInr, gapInr: $gapInr, payment: $payment, itemUnavailable: $itemUnavailable, avatar: $avatar, receivedAt: $receivedAt)';
}


}

/// @nodoc
abstract mixin class _$GroupMemberCopyWith<$Res> implements $GroupMemberCopyWith<$Res> {
  factory _$GroupMemberCopyWith(_GroupMember value, $Res Function(_GroupMember) _then) = __$GroupMemberCopyWithImpl;
@override @useResult
$Res call({
 String userId, String firstName, int ratingUp, int ratingDown, GroupMemberRole role, bool active, List<GroupItem> items, int shareInr, int cartValueInr, int gapInr, MemberPayment payment, bool itemUnavailable, AvatarColorId? avatar, DateTime? receivedAt
});


@override $MemberPaymentCopyWith<$Res> get payment;

}
/// @nodoc
class __$GroupMemberCopyWithImpl<$Res>
    implements _$GroupMemberCopyWith<$Res> {
  __$GroupMemberCopyWithImpl(this._self, this._then);

  final _GroupMember _self;
  final $Res Function(_GroupMember) _then;

/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? firstName = null,Object? ratingUp = null,Object? ratingDown = null,Object? role = null,Object? active = null,Object? items = null,Object? shareInr = null,Object? cartValueInr = null,Object? gapInr = null,Object? payment = null,Object? itemUnavailable = null,Object? avatar = freezed,Object? receivedAt = freezed,}) {
  return _then(_GroupMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as GroupMemberRole,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<GroupItem>,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as int,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,gapInr: null == gapInr ? _self.gapInr : gapInr // ignore: cast_nullable_to_non_nullable
as int,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as MemberPayment,itemUnavailable: null == itemUnavailable ? _self.itemUnavailable : itemUnavailable // ignore: cast_nullable_to_non_nullable
as bool,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberPaymentCopyWith<$Res> get payment {
  
  return $MemberPaymentCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}

/// @nodoc
mixin _$Group {

 String get id; int get version; DeliveryPlatform get platform; GroupStatus get status; List<GroupMember> get members; int get cartValueInr; int get remainingGapInr; String? get hostId; String? get hostUpiId; MeetingPoint? get meetingPoint; int? get freeDeliveryThresholdInr; int? get totalInr; DateTime? get hostNeededSince; DateTime? get orderPlacedAt;
/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupCopyWith<Group> get copyWith => _$GroupCopyWithImpl<Group>(this as Group, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Group;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Group&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.members, _this.members)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.remainingGapInr, _this.remainingGapInr) || other.remainingGapInr == _this.remainingGapInr)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.hostUpiId, _this.hostUpiId) || other.hostUpiId == _this.hostUpiId)&&(identical(other.meetingPoint, _this.meetingPoint) || other.meetingPoint == _this.meetingPoint)&&(identical(other.freeDeliveryThresholdInr, _this.freeDeliveryThresholdInr) || other.freeDeliveryThresholdInr == _this.freeDeliveryThresholdInr)&&(identical(other.totalInr, _this.totalInr) || other.totalInr == _this.totalInr)&&(identical(other.hostNeededSince, _this.hostNeededSince) || other.hostNeededSince == _this.hostNeededSince)&&(identical(other.orderPlacedAt, _this.orderPlacedAt) || other.orderPlacedAt == _this.orderPlacedAt));
}


@override
int get hashCode {
  final _this = this as Group;
  return Object.hash(runtimeType,_this.id,_this.version,_this.platform,_this.status,const DeepCollectionEquality().hash(_this.members),_this.cartValueInr,_this.remainingGapInr,_this.hostId,_this.hostUpiId,_this.meetingPoint,_this.freeDeliveryThresholdInr,_this.totalInr,_this.hostNeededSince,_this.orderPlacedAt);
}

@override
String toString() {
  final _this = this as Group;
  return 'Group(id: ${_this.id}, version: ${_this.version}, platform: ${_this.platform}, status: ${_this.status}, members: ${_this.members}, cartValueInr: ${_this.cartValueInr}, remainingGapInr: ${_this.remainingGapInr}, hostId: ${_this.hostId}, hostUpiId: ${_this.hostUpiId}, meetingPoint: ${_this.meetingPoint}, freeDeliveryThresholdInr: ${_this.freeDeliveryThresholdInr}, totalInr: ${_this.totalInr}, hostNeededSince: ${_this.hostNeededSince}, orderPlacedAt: ${_this.orderPlacedAt})';
}


}

/// @nodoc
abstract mixin class $GroupCopyWith<$Res>  {
  factory $GroupCopyWith(Group value, $Res Function(Group) _then) = _$GroupCopyWithImpl;
@useResult
$Res call({
 String id, int version, DeliveryPlatform platform, GroupStatus status, List<GroupMember> members, int cartValueInr, int remainingGapInr, String? hostId, String? hostUpiId, MeetingPoint? meetingPoint, int? freeDeliveryThresholdInr, int? totalInr, DateTime? hostNeededSince, DateTime? orderPlacedAt
});


$MeetingPointCopyWith<$Res>? get meetingPoint;

}
/// @nodoc
class _$GroupCopyWithImpl<$Res>
    implements $GroupCopyWith<$Res> {
  _$GroupCopyWithImpl(this._self, this._then);

  final Group _self;
  final $Res Function(Group) _then;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? version = null,Object? platform = null,Object? status = null,Object? members = null,Object? cartValueInr = null,Object? remainingGapInr = null,Object? hostId = freezed,Object? hostUpiId = freezed,Object? meetingPoint = freezed,Object? freeDeliveryThresholdInr = freezed,Object? totalInr = freezed,Object? hostNeededSince = freezed,Object? orderPlacedAt = freezed,}) {
  return _then(Group(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<GroupMember>,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,remainingGapInr: null == remainingGapInr ? _self.remainingGapInr : remainingGapInr // ignore: cast_nullable_to_non_nullable
as int,hostId: freezed == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String?,hostUpiId: freezed == hostUpiId ? _self.hostUpiId : hostUpiId // ignore: cast_nullable_to_non_nullable
as String?,meetingPoint: freezed == meetingPoint ? _self.meetingPoint : meetingPoint // ignore: cast_nullable_to_non_nullable
as MeetingPoint?,freeDeliveryThresholdInr: freezed == freeDeliveryThresholdInr ? _self.freeDeliveryThresholdInr : freeDeliveryThresholdInr // ignore: cast_nullable_to_non_nullable
as int?,totalInr: freezed == totalInr ? _self.totalInr : totalInr // ignore: cast_nullable_to_non_nullable
as int?,hostNeededSince: freezed == hostNeededSince ? _self.hostNeededSince : hostNeededSince // ignore: cast_nullable_to_non_nullable
as DateTime?,orderPlacedAt: freezed == orderPlacedAt ? _self.orderPlacedAt : orderPlacedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MeetingPointCopyWith<$Res>? get meetingPoint {
    if (_self.meetingPoint == null) {
    return null;
  }

  return $MeetingPointCopyWith<$Res>(_self.meetingPoint!, (value) {
    return _then(_self.copyWith(meetingPoint: value));
  });
}
}


/// Adds pattern-matching-related methods to [Group].
extension GroupPatterns on Group {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Group value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Group() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Group value)  $default,){
final _that = this;
switch (_that) {
case _Group():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Group value)?  $default,){
final _that = this;
switch (_that) {
case _Group() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int version,  DeliveryPlatform platform,  GroupStatus status,  List<GroupMember> members,  int cartValueInr,  int remainingGapInr,  String? hostId,  String? hostUpiId,  MeetingPoint? meetingPoint,  int? freeDeliveryThresholdInr,  int? totalInr,  DateTime? hostNeededSince,  DateTime? orderPlacedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Group() when $default != null:
return $default(_that.id,_that.version,_that.platform,_that.status,_that.members,_that.cartValueInr,_that.remainingGapInr,_that.hostId,_that.hostUpiId,_that.meetingPoint,_that.freeDeliveryThresholdInr,_that.totalInr,_that.hostNeededSince,_that.orderPlacedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int version,  DeliveryPlatform platform,  GroupStatus status,  List<GroupMember> members,  int cartValueInr,  int remainingGapInr,  String? hostId,  String? hostUpiId,  MeetingPoint? meetingPoint,  int? freeDeliveryThresholdInr,  int? totalInr,  DateTime? hostNeededSince,  DateTime? orderPlacedAt)  $default,) {final _that = this;
switch (_that) {
case _Group():
return $default(_that.id,_that.version,_that.platform,_that.status,_that.members,_that.cartValueInr,_that.remainingGapInr,_that.hostId,_that.hostUpiId,_that.meetingPoint,_that.freeDeliveryThresholdInr,_that.totalInr,_that.hostNeededSince,_that.orderPlacedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int version,  DeliveryPlatform platform,  GroupStatus status,  List<GroupMember> members,  int cartValueInr,  int remainingGapInr,  String? hostId,  String? hostUpiId,  MeetingPoint? meetingPoint,  int? freeDeliveryThresholdInr,  int? totalInr,  DateTime? hostNeededSince,  DateTime? orderPlacedAt)?  $default,) {final _that = this;
switch (_that) {
case _Group() when $default != null:
return $default(_that.id,_that.version,_that.platform,_that.status,_that.members,_that.cartValueInr,_that.remainingGapInr,_that.hostId,_that.hostUpiId,_that.meetingPoint,_that.freeDeliveryThresholdInr,_that.totalInr,_that.hostNeededSince,_that.orderPlacedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Group extends Group {
  const _Group({required this.id, required this.version, required this.platform, required this.status, required  List<GroupMember> members, required this.cartValueInr, required this.remainingGapInr, this.hostId, this.hostUpiId, this.meetingPoint, this.freeDeliveryThresholdInr, this.totalInr, this.hostNeededSince, this.orderPlacedAt}): _members = members,super._();
  

@override final  String id;
@override final  int version;
@override final  DeliveryPlatform platform;
@override final  GroupStatus status;
 final  List<GroupMember> _members;
@override List<GroupMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

@override final  int cartValueInr;
@override final  int remainingGapInr;
@override final  String? hostId;
@override final  String? hostUpiId;
@override final  MeetingPoint? meetingPoint;
@override final  int? freeDeliveryThresholdInr;
@override final  int? totalInr;
@override final  DateTime? hostNeededSince;
@override final  DateTime? orderPlacedAt;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupCopyWith<_Group> get copyWith => __$GroupCopyWithImpl<_Group>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Group&&(identical(other.id, id) || other.id == id)&&(identical(other.version, version) || other.version == version)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.members, _members)&&(identical(other.cartValueInr, cartValueInr) || other.cartValueInr == cartValueInr)&&(identical(other.remainingGapInr, remainingGapInr) || other.remainingGapInr == remainingGapInr)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostUpiId, hostUpiId) || other.hostUpiId == hostUpiId)&&(identical(other.meetingPoint, meetingPoint) || other.meetingPoint == meetingPoint)&&(identical(other.freeDeliveryThresholdInr, freeDeliveryThresholdInr) || other.freeDeliveryThresholdInr == freeDeliveryThresholdInr)&&(identical(other.totalInr, totalInr) || other.totalInr == totalInr)&&(identical(other.hostNeededSince, hostNeededSince) || other.hostNeededSince == hostNeededSince)&&(identical(other.orderPlacedAt, orderPlacedAt) || other.orderPlacedAt == orderPlacedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,version,platform,status,const DeepCollectionEquality().hash(_members),cartValueInr,remainingGapInr,hostId,hostUpiId,meetingPoint,freeDeliveryThresholdInr,totalInr,hostNeededSince,orderPlacedAt);
}

@override
String toString() {
    return 'Group(id: $id, version: $version, platform: $platform, status: $status, members: $members, cartValueInr: $cartValueInr, remainingGapInr: $remainingGapInr, hostId: $hostId, hostUpiId: $hostUpiId, meetingPoint: $meetingPoint, freeDeliveryThresholdInr: $freeDeliveryThresholdInr, totalInr: $totalInr, hostNeededSince: $hostNeededSince, orderPlacedAt: $orderPlacedAt)';
}


}

/// @nodoc
abstract mixin class _$GroupCopyWith<$Res> implements $GroupCopyWith<$Res> {
  factory _$GroupCopyWith(_Group value, $Res Function(_Group) _then) = __$GroupCopyWithImpl;
@override @useResult
$Res call({
 String id, int version, DeliveryPlatform platform, GroupStatus status, List<GroupMember> members, int cartValueInr, int remainingGapInr, String? hostId, String? hostUpiId, MeetingPoint? meetingPoint, int? freeDeliveryThresholdInr, int? totalInr, DateTime? hostNeededSince, DateTime? orderPlacedAt
});


@override $MeetingPointCopyWith<$Res>? get meetingPoint;

}
/// @nodoc
class __$GroupCopyWithImpl<$Res>
    implements _$GroupCopyWith<$Res> {
  __$GroupCopyWithImpl(this._self, this._then);

  final _Group _self;
  final $Res Function(_Group) _then;

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? version = null,Object? platform = null,Object? status = null,Object? members = null,Object? cartValueInr = null,Object? remainingGapInr = null,Object? hostId = freezed,Object? hostUpiId = freezed,Object? meetingPoint = freezed,Object? freeDeliveryThresholdInr = freezed,Object? totalInr = freezed,Object? hostNeededSince = freezed,Object? orderPlacedAt = freezed,}) {
  return _then(_Group(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupStatus,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<GroupMember>,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,remainingGapInr: null == remainingGapInr ? _self.remainingGapInr : remainingGapInr // ignore: cast_nullable_to_non_nullable
as int,hostId: freezed == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String?,hostUpiId: freezed == hostUpiId ? _self.hostUpiId : hostUpiId // ignore: cast_nullable_to_non_nullable
as String?,meetingPoint: freezed == meetingPoint ? _self.meetingPoint : meetingPoint // ignore: cast_nullable_to_non_nullable
as MeetingPoint?,freeDeliveryThresholdInr: freezed == freeDeliveryThresholdInr ? _self.freeDeliveryThresholdInr : freeDeliveryThresholdInr // ignore: cast_nullable_to_non_nullable
as int?,totalInr: freezed == totalInr ? _self.totalInr : totalInr // ignore: cast_nullable_to_non_nullable
as int?,hostNeededSince: freezed == hostNeededSince ? _self.hostNeededSince : hostNeededSince // ignore: cast_nullable_to_non_nullable
as DateTime?,orderPlacedAt: freezed == orderPlacedAt ? _self.orderPlacedAt : orderPlacedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Group
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MeetingPointCopyWith<$Res>? get meetingPoint {
    if (_self.meetingPoint == null) {
    return null;
  }

  return $MeetingPointCopyWith<$Res>(_self.meetingPoint!, (value) {
    return _then(_self.copyWith(meetingPoint: value));
  });
}
}

// dart format on
