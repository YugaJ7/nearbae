// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'circle_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CircleDetail {


/// Create a copy of CircleDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleDetailCopyWith<CircleDetail> get copyWith => _$CircleDetailCopyWithImpl<CircleDetail>(this as CircleDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CircleDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount)&&(identical(other.approxDistanceM, _this.approxDistanceM) || other.approxDistanceM == _this.approxDistanceM)&&(identical(other.joinByEmail, _this.joinByEmail) || other.joinByEmail == _this.joinByEmail)&&(identical(other.isMember, _this.isMember) || other.isMember == _this.isMember)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&(identical(other.verifiedBy, _this.verifiedBy) || other.verifiedBy == _this.verifiedBy)&&(identical(other.inviteCode, _this.inviteCode) || other.inviteCode == _this.inviteCode)&&const DeepCollectionEquality().equals(other.emailDomains, _this.emailDomains)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as CircleDetail;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.city,_this.landmark,_this.womenOnly,_this.memberCount,_this.approxDistanceM,_this.joinByEmail,_this.isMember,_this.myRole,_this.verifiedBy,_this.inviteCode,const DeepCollectionEquality().hash(_this.emailDomains),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as CircleDetail;
  return 'CircleDetail(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, city: ${_this.city}, landmark: ${_this.landmark}, womenOnly: ${_this.womenOnly}, memberCount: ${_this.memberCount}, approxDistanceM: ${_this.approxDistanceM}, joinByEmail: ${_this.joinByEmail}, isMember: ${_this.isMember}, myRole: ${_this.myRole}, verifiedBy: ${_this.verifiedBy}, inviteCode: ${_this.inviteCode}, emailDomains: ${_this.emailDomains}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $CircleDetailCopyWith<$Res>  {
  factory $CircleDetailCopyWith(CircleDetail value, $Res Function(CircleDetail) _then) = _$CircleDetailCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: CircleDetail._read_id, toJson: CircleDetail._write_id) ObjectId id,@JsonKey(required: true, disallowNullValue: true) String name,@JsonKey(required: true, disallowNullValue: true, fromJson: CircleDetail._read_type, toJson: CircleDetail._write_type) CircleType type,@JsonKey(required: true, disallowNullValue: true) String city,@JsonKey(includeIfNull: false) String? landmark,@JsonKey(required: true, disallowNullValue: true) bool womenOnly,@JsonKey(required: true, disallowNullValue: true, fromJson: CircleDetail._read_memberCount, toJson: CircleDetail._write_memberCount) int memberCount,@JsonKey(includeIfNull: false, fromJson: CircleDetail._read_approxDistanceM, toJson: CircleDetail._write_approxDistanceM) int? approxDistanceM,@JsonKey(disallowNullValue: true, includeIfNull: false) bool? joinByEmail,@JsonKey(required: true, disallowNullValue: true) bool isMember,@JsonKey(required: true, disallowNullValue: true, fromJson: CircleDetail._read_myRole, toJson: CircleDetail._write_myRole) MembershipRole myRole,@JsonKey(required: true, disallowNullValue: true, fromJson: CircleDetail._read_verifiedBy, toJson: CircleDetail._write_verifiedBy) VerifiedBy verifiedBy,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: CircleDetail._read_inviteCode, toJson: CircleDetail._write_inviteCode) InviteCodeValue? inviteCode,@JsonKey(disallowNullValue: true, includeIfNull: false) List<String>? emailDomains,@JsonKey(readValue: CircleDetail._extras, fromJson: CircleDetail._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$InviteCodeValueCopyWith<$Res>? get inviteCode;

}
/// @nodoc
class _$CircleDetailCopyWithImpl<$Res>
    implements $CircleDetailCopyWith<$Res> {
  _$CircleDetailCopyWithImpl(this._self, this._then);

  final CircleDetail _self;
  final $Res Function(CircleDetail) _then;

/// Create a copy of CircleDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? city = null,Object? landmark = freezed,Object? womenOnly = null,Object? memberCount = null,Object? approxDistanceM = freezed,Object? joinByEmail = freezed,Object? isMember = null,Object? myRole = null,Object? verifiedBy = null,Object? inviteCode = freezed,Object? emailDomains = freezed,Object? additionalProperties = null,}) {
  return _then(CircleDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CircleType,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,approxDistanceM: freezed == approxDistanceM ? _self.approxDistanceM : approxDistanceM // ignore: cast_nullable_to_non_nullable
as int?,joinByEmail: freezed == joinByEmail ? _self.joinByEmail : joinByEmail // ignore: cast_nullable_to_non_nullable
as bool?,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as MembershipRole,verifiedBy: null == verifiedBy ? _self.verifiedBy : verifiedBy // ignore: cast_nullable_to_non_nullable
as VerifiedBy,inviteCode: freezed == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as InviteCodeValue?,emailDomains: freezed == emailDomains ? _self.emailDomains : emailDomains // ignore: cast_nullable_to_non_nullable
as List<String>?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of CircleDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of CircleDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InviteCodeValueCopyWith<$Res>? get inviteCode {
    if (_self.inviteCode == null) {
    return null;
  }

  return $InviteCodeValueCopyWith<$Res>(_self.inviteCode!, (value) {
    return _then(_self.copyWith(inviteCode: value));
  });
}
}


/// Adds pattern-matching-related methods to [CircleDetail].
extension CircleDetailPatterns on CircleDetail {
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
