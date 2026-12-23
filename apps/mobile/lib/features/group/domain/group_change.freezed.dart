// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_change.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupChange {

 String get groupId; int get version;/// `true` when the group closed; the server has deleted it.
 bool get deleted;/// Why the group closed, when [deleted] and the reason is known.
 GroupCloseReason? get closeReason;/// The signed-in user's post-order rating prompt, set when the group
/// closed as [GroupCloseReason.completed].
 String? get ratingPromptId;
/// Create a copy of GroupChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupChangeCopyWith<GroupChange> get copyWith => _$GroupChangeCopyWithImpl<GroupChange>(this as GroupChange, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupChange&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.closeReason, _this.closeReason) || other.closeReason == _this.closeReason)&&(identical(other.ratingPromptId, _this.ratingPromptId) || other.ratingPromptId == _this.ratingPromptId));
}


@override
int get hashCode {
  final _this = this as GroupChange;
  return Object.hash(runtimeType,_this.groupId,_this.version,_this.deleted,_this.closeReason,_this.ratingPromptId);
}

@override
String toString() {
  final _this = this as GroupChange;
  return 'GroupChange(groupId: ${_this.groupId}, version: ${_this.version}, deleted: ${_this.deleted}, closeReason: ${_this.closeReason}, ratingPromptId: ${_this.ratingPromptId})';
}


}

/// @nodoc
abstract mixin class $GroupChangeCopyWith<$Res>  {
  factory $GroupChangeCopyWith(GroupChange value, $Res Function(GroupChange) _then) = _$GroupChangeCopyWithImpl;
@useResult
$Res call({
 String groupId, int version, bool deleted, GroupCloseReason? closeReason, String? ratingPromptId
});




}
/// @nodoc
class _$GroupChangeCopyWithImpl<$Res>
    implements $GroupChangeCopyWith<$Res> {
  _$GroupChangeCopyWithImpl(this._self, this._then);

  final GroupChange _self;
  final $Res Function(GroupChange) _then;

/// Create a copy of GroupChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? version = null,Object? deleted = null,Object? closeReason = freezed,Object? ratingPromptId = freezed,}) {
  return _then(GroupChange(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,closeReason: freezed == closeReason ? _self.closeReason : closeReason // ignore: cast_nullable_to_non_nullable
as GroupCloseReason?,ratingPromptId: freezed == ratingPromptId ? _self.ratingPromptId : ratingPromptId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupChange].
extension GroupChangePatterns on GroupChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupChange value)  $default,){
final _that = this;
switch (_that) {
case _GroupChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupChange value)?  $default,){
final _that = this;
switch (_that) {
case _GroupChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String groupId,  int version,  bool deleted,  GroupCloseReason? closeReason,  String? ratingPromptId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupChange() when $default != null:
return $default(_that.groupId,_that.version,_that.deleted,_that.closeReason,_that.ratingPromptId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String groupId,  int version,  bool deleted,  GroupCloseReason? closeReason,  String? ratingPromptId)  $default,) {final _that = this;
switch (_that) {
case _GroupChange():
return $default(_that.groupId,_that.version,_that.deleted,_that.closeReason,_that.ratingPromptId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String groupId,  int version,  bool deleted,  GroupCloseReason? closeReason,  String? ratingPromptId)?  $default,) {final _that = this;
switch (_that) {
case _GroupChange() when $default != null:
return $default(_that.groupId,_that.version,_that.deleted,_that.closeReason,_that.ratingPromptId);case _:
  return null;

}
}

}

/// @nodoc


class _GroupChange implements GroupChange {
  const _GroupChange({required this.groupId, required this.version, this.deleted = false, this.closeReason, this.ratingPromptId});
  

@override final  String groupId;
@override final  int version;
/// `true` when the group closed; the server has deleted it.
@override@JsonKey() final  bool deleted;
/// Why the group closed, when [deleted] and the reason is known.
@override final  GroupCloseReason? closeReason;
/// The signed-in user's post-order rating prompt, set when the group
/// closed as [GroupCloseReason.completed].
@override final  String? ratingPromptId;

/// Create a copy of GroupChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupChangeCopyWith<_GroupChange> get copyWith => __$GroupChangeCopyWithImpl<_GroupChange>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupChange&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.version, version) || other.version == version)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.closeReason, closeReason) || other.closeReason == closeReason)&&(identical(other.ratingPromptId, ratingPromptId) || other.ratingPromptId == ratingPromptId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,groupId,version,deleted,closeReason,ratingPromptId);
}

@override
String toString() {
    return 'GroupChange(groupId: $groupId, version: $version, deleted: $deleted, closeReason: $closeReason, ratingPromptId: $ratingPromptId)';
}


}

/// @nodoc
abstract mixin class _$GroupChangeCopyWith<$Res> implements $GroupChangeCopyWith<$Res> {
  factory _$GroupChangeCopyWith(_GroupChange value, $Res Function(_GroupChange) _then) = __$GroupChangeCopyWithImpl;
@override @useResult
$Res call({
 String groupId, int version, bool deleted, GroupCloseReason? closeReason, String? ratingPromptId
});




}
/// @nodoc
class __$GroupChangeCopyWithImpl<$Res>
    implements _$GroupChangeCopyWith<$Res> {
  __$GroupChangeCopyWithImpl(this._self, this._then);

  final _GroupChange _self;
  final $Res Function(_GroupChange) _then;

/// Create a copy of GroupChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? version = null,Object? deleted = null,Object? closeReason = freezed,Object? ratingPromptId = freezed,}) {
  return _then(_GroupChange(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,closeReason: freezed == closeReason ? _self.closeReason : closeReason // ignore: cast_nullable_to_non_nullable
as GroupCloseReason?,ratingPromptId: freezed == ratingPromptId ? _self.ratingPromptId : ratingPromptId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
