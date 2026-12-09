// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'me.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Me {


/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeCopyWith<Me> get copyWith => _$MeCopyWithImpl<Me>(this as Me, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Me;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Me&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.emailDomain, _this.emailDomain) || other.emailDomain == _this.emailDomain)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.upiId, _this.upiId) || other.upiId == _this.upiId)&&(identical(other.stats, _this.stats) || other.stats == _this.stats)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.legal, _this.legal) || other.legal == _this.legal)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.activeGroupId, _this.activeGroupId) || other.activeGroupId == _this.activeGroupId)&&(identical(other.activeIntentId, _this.activeIntentId) || other.activeIntentId == _this.activeIntentId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as Me;
  return Object.hash(runtimeType,_this.id,_this.email,_this.emailDomain,_this.name,_this.gender,_this.avatar,_this.upiId,_this.stats,_this.settings,_this.legal,_this.status,_this.verified,_this.activeGroupId,_this.activeIntentId,_this.createdAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as Me;
  return 'Me(id: ${_this.id}, email: ${_this.email}, emailDomain: ${_this.emailDomain}, name: ${_this.name}, gender: ${_this.gender}, avatar: ${_this.avatar}, upiId: ${_this.upiId}, stats: ${_this.stats}, settings: ${_this.settings}, legal: ${_this.legal}, status: ${_this.status}, verified: ${_this.verified}, activeGroupId: ${_this.activeGroupId}, activeIntentId: ${_this.activeIntentId}, createdAt: ${_this.createdAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $MeCopyWith<$Res>  {
  factory $MeCopyWith(Me value, $Res Function(Me) _then) = _$MeCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: Me._read_id, toJson: Me._write_id) ObjectId id,@JsonKey(required: true, disallowNullValue: true) String email,@JsonKey(required: true, disallowNullValue: true) String emailDomain,@JsonKey(includeIfNull: false) String? name,@JsonKey(includeIfNull: false, fromJson: Me._read_gender, toJson: Me._write_gender) Gender? gender,@JsonKey(required: true, disallowNullValue: true) Avatar avatar,@JsonKey(includeIfNull: false) String? upiId,@JsonKey(required: true, disallowNullValue: true) UserStats stats,@JsonKey(required: true, disallowNullValue: true) UserSettings settings,@JsonKey(includeIfNull: false) LegalState? legal,@JsonKey(required: true, disallowNullValue: true, fromJson: Me._read_status, toJson: Me._write_status) UserStatus status,@JsonKey(required: true, disallowNullValue: true) bool verified,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: Me._read_activeGroupId, toJson: Me._write_activeGroupId) ObjectId? activeGroupId,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: Me._read_activeIntentId, toJson: Me._write_activeIntentId) ObjectId? activeIntentId,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: Me._read_createdAt, toJson: Me._write_createdAt) DateTime? createdAt,@JsonKey(readValue: Me._extras, fromJson: Me._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$AvatarCopyWith<$Res> get avatar;$UserStatsCopyWith<$Res> get stats;$UserSettingsCopyWith<$Res> get settings;$LegalStateCopyWith<$Res>? get legal;$ObjectIdCopyWith<$Res>? get activeGroupId;$ObjectIdCopyWith<$Res>? get activeIntentId;

}
/// @nodoc
class _$MeCopyWithImpl<$Res>
    implements $MeCopyWith<$Res> {
  _$MeCopyWithImpl(this._self, this._then);

  final Me _self;
  final $Res Function(Me) _then;

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? emailDomain = null,Object? name = freezed,Object? gender = freezed,Object? avatar = null,Object? upiId = freezed,Object? stats = null,Object? settings = null,Object? legal = freezed,Object? status = null,Object? verified = null,Object? activeGroupId = freezed,Object? activeIntentId = freezed,Object? createdAt = freezed,Object? additionalProperties = null,}) {
  return _then(Me(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,emailDomain: null == emailDomain ? _self.emailDomain : emailDomain // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,avatar: null == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as Avatar,upiId: freezed == upiId ? _self.upiId : upiId // ignore: cast_nullable_to_non_nullable
as String?,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as UserStats,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as UserSettings,legal: freezed == legal ? _self.legal : legal // ignore: cast_nullable_to_non_nullable
as LegalState?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserStatus,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,activeGroupId: freezed == activeGroupId ? _self.activeGroupId : activeGroupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,activeIntentId: freezed == activeIntentId ? _self.activeIntentId : activeIntentId // ignore: cast_nullable_to_non_nullable
as ObjectId?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AvatarCopyWith<$Res> get avatar {
  
  return $AvatarCopyWith<$Res>(_self.avatar, (value) {
    return _then(_self.copyWith(avatar: value));
  });
}/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserStatsCopyWith<$Res> get stats {
  
  return $UserStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserSettingsCopyWith<$Res> get settings {
  
  return $UserSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LegalStateCopyWith<$Res>? get legal {
    if (_self.legal == null) {
    return null;
  }

  return $LegalStateCopyWith<$Res>(_self.legal!, (value) {
    return _then(_self.copyWith(legal: value));
  });
}/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get activeGroupId {
    if (_self.activeGroupId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.activeGroupId!, (value) {
    return _then(_self.copyWith(activeGroupId: value));
  });
}/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get activeIntentId {
    if (_self.activeIntentId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.activeIntentId!, (value) {
    return _then(_self.copyWith(activeIntentId: value));
  });
}
}


/// Adds pattern-matching-related methods to [Me].
extension MePatterns on Me {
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
