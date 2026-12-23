// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupMember {


/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupMemberCopyWith<GroupMember> get copyWith => _$GroupMemberCopyWithImpl<GroupMember>(this as GroupMember, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMember&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.state, _this.state) || other.state == _this.state)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.gapInr, _this.gapInr) || other.gapInr == _this.gapInr)&&(identical(other.shareInr, _this.shareInr) || other.shareInr == _this.shareInr)&&(identical(other.payment, _this.payment) || other.payment == _this.payment)&&(identical(other.itemUnavailable, _this.itemUnavailable) || other.itemUnavailable == _this.itemUnavailable)&&(identical(other.receivedAt, _this.receivedAt) || other.receivedAt == _this.receivedAt)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.leftAt, _this.leftAt) || other.leftAt == _this.leftAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as GroupMember;
  return Object.hash(runtimeType,_this.user,_this.role,_this.state,const DeepCollectionEquality().hash(_this.items),_this.cartValueInr,_this.gapInr,_this.shareInr,_this.payment,_this.itemUnavailable,_this.receivedAt,_this.joinedAt,_this.leftAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as GroupMember;
  return 'GroupMember(user: ${_this.user}, role: ${_this.role}, state: ${_this.state}, items: ${_this.items}, cartValueInr: ${_this.cartValueInr}, gapInr: ${_this.gapInr}, shareInr: ${_this.shareInr}, payment: ${_this.payment}, itemUnavailable: ${_this.itemUnavailable}, receivedAt: ${_this.receivedAt}, joinedAt: ${_this.joinedAt}, leftAt: ${_this.leftAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $GroupMemberCopyWith<$Res>  {
  factory $GroupMemberCopyWith(GroupMember value, $Res Function(GroupMember) _then) = _$GroupMemberCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) PublicUser user,@JsonKey(required: true, disallowNullValue: true, fromJson: GroupMember._read_role, toJson: GroupMember._write_role) MemberRole role,@JsonKey(required: true, disallowNullValue: true, fromJson: GroupMember._read_state, toJson: GroupMember._write_state) MemberState state,@JsonKey(required: true, disallowNullValue: true) List<GroupItem> items,@JsonKey(required: true, fromJson: GroupMember._read_cartValueInr, toJson: GroupMember._write_cartValueInr) Inr cartValueInr,@JsonKey(required: true, fromJson: GroupMember._read_gapInr, toJson: GroupMember._write_gapInr) Inr gapInr,@JsonKey(required: true, fromJson: GroupMember._read_shareInr, toJson: GroupMember._write_shareInr) Inr shareInr,@JsonKey(required: true, disallowNullValue: true) MemberPayment payment,@JsonKey(required: true, disallowNullValue: true) bool itemUnavailable,@JsonKey(required: true, fromJson: GroupMember._read_receivedAt, toJson: GroupMember._write_receivedAt) DateTime? receivedAt,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: GroupMember._read_joinedAt, toJson: GroupMember._write_joinedAt) DateTime? joinedAt,@JsonKey(includeIfNull: false, fromJson: GroupMember._read_leftAt, toJson: GroupMember._write_leftAt) DateTime? leftAt,@JsonKey(readValue: GroupMember._extras, fromJson: GroupMember._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$PublicUserCopyWith<$Res> get user;$InrCopyWith<$Res> get cartValueInr;$InrCopyWith<$Res> get gapInr;$InrCopyWith<$Res> get shareInr;$MemberPaymentCopyWith<$Res> get payment;

}
/// @nodoc
class _$GroupMemberCopyWithImpl<$Res>
    implements $GroupMemberCopyWith<$Res> {
  _$GroupMemberCopyWithImpl(this._self, this._then);

  final GroupMember _self;
  final $Res Function(GroupMember) _then;

/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? role = null,Object? state = null,Object? items = null,Object? cartValueInr = null,Object? gapInr = null,Object? shareInr = null,Object? payment = null,Object? itemUnavailable = null,Object? receivedAt = freezed,Object? joinedAt = freezed,Object? leftAt = freezed,Object? additionalProperties = null,}) {
  return _then(GroupMember(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as MemberState,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<GroupItem>,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as Inr,gapInr: null == gapInr ? _self.gapInr : gapInr // ignore: cast_nullable_to_non_nullable
as Inr,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as Inr,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as MemberPayment,itemUnavailable: null == itemUnavailable ? _self.itemUnavailable : itemUnavailable // ignore: cast_nullable_to_non_nullable
as bool,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,leftAt: freezed == leftAt ? _self.leftAt : leftAt // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicUserCopyWith<$Res> get user {
  
  return $PublicUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get cartValueInr {
  
  return $InrCopyWith<$Res>(_self.cartValueInr, (value) {
    return _then(_self.copyWith(cartValueInr: value));
  });
}/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get gapInr {
  
  return $InrCopyWith<$Res>(_self.gapInr, (value) {
    return _then(_self.copyWith(gapInr: value));
  });
}/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get shareInr {
  
  return $InrCopyWith<$Res>(_self.shareInr, (value) {
    return _then(_self.copyWith(shareInr: value));
  });
}/// Create a copy of GroupMember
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
