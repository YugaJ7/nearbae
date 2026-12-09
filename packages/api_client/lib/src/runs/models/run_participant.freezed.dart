// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'run_participant.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RunParticipant {


/// Create a copy of RunParticipant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunParticipantCopyWith<RunParticipant> get copyWith => _$RunParticipantCopyWithImpl<RunParticipant>(this as RunParticipant, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RunParticipant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunParticipant&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.shareInr, _this.shareInr) || other.shareInr == _this.shareInr)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RunParticipant;
  return Object.hash(runtimeType,_this.user,_this.item,_this.shareInr,_this.joinedAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RunParticipant;
  return 'RunParticipant(user: ${_this.user}, item: ${_this.item}, shareInr: ${_this.shareInr}, joinedAt: ${_this.joinedAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RunParticipantCopyWith<$Res>  {
  factory $RunParticipantCopyWith(RunParticipant value, $Res Function(RunParticipant) _then) = _$RunParticipantCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) PublicUser user,@JsonKey(includeIfNull: false) ItemSnapshot? item,@JsonKey(required: true, fromJson: RunParticipant._read_shareInr, toJson: RunParticipant._write_shareInr) Inr shareInr,@JsonKey(required: true, disallowNullValue: true, fromJson: RunParticipant._read_joinedAt, toJson: RunParticipant._write_joinedAt) DateTime joinedAt,@JsonKey(readValue: RunParticipant._extras, fromJson: RunParticipant._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$PublicUserCopyWith<$Res> get user;$ItemSnapshotCopyWith<$Res>? get item;$InrCopyWith<$Res> get shareInr;

}
/// @nodoc
class _$RunParticipantCopyWithImpl<$Res>
    implements $RunParticipantCopyWith<$Res> {
  _$RunParticipantCopyWithImpl(this._self, this._then);

  final RunParticipant _self;
  final $Res Function(RunParticipant) _then;

/// Create a copy of RunParticipant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? item = freezed,Object? shareInr = null,Object? joinedAt = null,Object? additionalProperties = null,}) {
  return _then(RunParticipant(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,item: freezed == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemSnapshot?,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as Inr,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RunParticipant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicUserCopyWith<$Res> get user {
  
  return $PublicUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of RunParticipant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSnapshotCopyWith<$Res>? get item {
    if (_self.item == null) {
    return null;
  }

  return $ItemSnapshotCopyWith<$Res>(_self.item!, (value) {
    return _then(_self.copyWith(item: value));
  });
}/// Create a copy of RunParticipant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get shareInr {
  
  return $InrCopyWith<$Res>(_self.shareInr, (value) {
    return _then(_self.copyWith(shareInr: value));
  });
}
}


/// Adds pattern-matching-related methods to [RunParticipant].
extension RunParticipantPatterns on RunParticipant {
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
