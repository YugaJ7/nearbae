// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent()';
}


}




/// Adds pattern-matching-related methods to [GroupEvent].
extension GroupEventPatterns on GroupEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GroupStarted value)?  started,TResult Function( GroupRefreshed value)?  refreshed,TResult Function( GroupAppResumed value)?  appResumed,TResult Function( GroupRealtimeReceived value)?  realtimeReceived,TResult Function( GroupBecomeHostRequested value)?  becomeHost,TResult Function( GroupMeetingPointSet value)?  setMeetingPoint,TResult Function( GroupItemsSaved value)?  saveItems,TResult Function( GroupPayUpiRequested value)?  payUpi,TResult Function( GroupConfirmPaidRequested value)?  confirmPaid,TResult Function( GroupPayCashRequested value)?  payCash,TResult Function( GroupPaymentConfirmed value)?  confirmPayment,TResult Function( GroupPaymentRejected value)?  rejectPayment,TResult Function( GroupPaymentReminded value)?  remindPayment,TResult Function( GroupItemUnavailableMarked value)?  markItemUnavailable,TResult Function( GroupPlaceOrderRequested value)?  placeOrder,TResult Function( GroupReceivedMarked value)?  received,TResult Function( GroupLeaveRequested value)?  leave,TResult Function( GroupCloseRequested value)?  close,TResult Function( GroupFindMoreRequested value)?  findMore,TResult Function( GroupTransientCleared value)?  clearTransient,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GroupStarted() when started != null:
return started(_that);case GroupRefreshed() when refreshed != null:
return refreshed(_that);case GroupAppResumed() when appResumed != null:
return appResumed(_that);case GroupRealtimeReceived() when realtimeReceived != null:
return realtimeReceived(_that);case GroupBecomeHostRequested() when becomeHost != null:
return becomeHost(_that);case GroupMeetingPointSet() when setMeetingPoint != null:
return setMeetingPoint(_that);case GroupItemsSaved() when saveItems != null:
return saveItems(_that);case GroupPayUpiRequested() when payUpi != null:
return payUpi(_that);case GroupConfirmPaidRequested() when confirmPaid != null:
return confirmPaid(_that);case GroupPayCashRequested() when payCash != null:
return payCash(_that);case GroupPaymentConfirmed() when confirmPayment != null:
return confirmPayment(_that);case GroupPaymentRejected() when rejectPayment != null:
return rejectPayment(_that);case GroupPaymentReminded() when remindPayment != null:
return remindPayment(_that);case GroupItemUnavailableMarked() when markItemUnavailable != null:
return markItemUnavailable(_that);case GroupPlaceOrderRequested() when placeOrder != null:
return placeOrder(_that);case GroupReceivedMarked() when received != null:
return received(_that);case GroupLeaveRequested() when leave != null:
return leave(_that);case GroupCloseRequested() when close != null:
return close(_that);case GroupFindMoreRequested() when findMore != null:
return findMore(_that);case GroupTransientCleared() when clearTransient != null:
return clearTransient(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GroupStarted value)  started,required TResult Function( GroupRefreshed value)  refreshed,required TResult Function( GroupAppResumed value)  appResumed,required TResult Function( GroupRealtimeReceived value)  realtimeReceived,required TResult Function( GroupBecomeHostRequested value)  becomeHost,required TResult Function( GroupMeetingPointSet value)  setMeetingPoint,required TResult Function( GroupItemsSaved value)  saveItems,required TResult Function( GroupPayUpiRequested value)  payUpi,required TResult Function( GroupConfirmPaidRequested value)  confirmPaid,required TResult Function( GroupPayCashRequested value)  payCash,required TResult Function( GroupPaymentConfirmed value)  confirmPayment,required TResult Function( GroupPaymentRejected value)  rejectPayment,required TResult Function( GroupPaymentReminded value)  remindPayment,required TResult Function( GroupItemUnavailableMarked value)  markItemUnavailable,required TResult Function( GroupPlaceOrderRequested value)  placeOrder,required TResult Function( GroupReceivedMarked value)  received,required TResult Function( GroupLeaveRequested value)  leave,required TResult Function( GroupCloseRequested value)  close,required TResult Function( GroupFindMoreRequested value)  findMore,required TResult Function( GroupTransientCleared value)  clearTransient,}){
final _that = this;
switch (_that) {
case GroupStarted():
return started(_that);case GroupRefreshed():
return refreshed(_that);case GroupAppResumed():
return appResumed(_that);case GroupRealtimeReceived():
return realtimeReceived(_that);case GroupBecomeHostRequested():
return becomeHost(_that);case GroupMeetingPointSet():
return setMeetingPoint(_that);case GroupItemsSaved():
return saveItems(_that);case GroupPayUpiRequested():
return payUpi(_that);case GroupConfirmPaidRequested():
return confirmPaid(_that);case GroupPayCashRequested():
return payCash(_that);case GroupPaymentConfirmed():
return confirmPayment(_that);case GroupPaymentRejected():
return rejectPayment(_that);case GroupPaymentReminded():
return remindPayment(_that);case GroupItemUnavailableMarked():
return markItemUnavailable(_that);case GroupPlaceOrderRequested():
return placeOrder(_that);case GroupReceivedMarked():
return received(_that);case GroupLeaveRequested():
return leave(_that);case GroupCloseRequested():
return close(_that);case GroupFindMoreRequested():
return findMore(_that);case GroupTransientCleared():
return clearTransient(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GroupStarted value)?  started,TResult? Function( GroupRefreshed value)?  refreshed,TResult? Function( GroupAppResumed value)?  appResumed,TResult? Function( GroupRealtimeReceived value)?  realtimeReceived,TResult? Function( GroupBecomeHostRequested value)?  becomeHost,TResult? Function( GroupMeetingPointSet value)?  setMeetingPoint,TResult? Function( GroupItemsSaved value)?  saveItems,TResult? Function( GroupPayUpiRequested value)?  payUpi,TResult? Function( GroupConfirmPaidRequested value)?  confirmPaid,TResult? Function( GroupPayCashRequested value)?  payCash,TResult? Function( GroupPaymentConfirmed value)?  confirmPayment,TResult? Function( GroupPaymentRejected value)?  rejectPayment,TResult? Function( GroupPaymentReminded value)?  remindPayment,TResult? Function( GroupItemUnavailableMarked value)?  markItemUnavailable,TResult? Function( GroupPlaceOrderRequested value)?  placeOrder,TResult? Function( GroupReceivedMarked value)?  received,TResult? Function( GroupLeaveRequested value)?  leave,TResult? Function( GroupCloseRequested value)?  close,TResult? Function( GroupFindMoreRequested value)?  findMore,TResult? Function( GroupTransientCleared value)?  clearTransient,}){
final _that = this;
switch (_that) {
case GroupStarted() when started != null:
return started(_that);case GroupRefreshed() when refreshed != null:
return refreshed(_that);case GroupAppResumed() when appResumed != null:
return appResumed(_that);case GroupRealtimeReceived() when realtimeReceived != null:
return realtimeReceived(_that);case GroupBecomeHostRequested() when becomeHost != null:
return becomeHost(_that);case GroupMeetingPointSet() when setMeetingPoint != null:
return setMeetingPoint(_that);case GroupItemsSaved() when saveItems != null:
return saveItems(_that);case GroupPayUpiRequested() when payUpi != null:
return payUpi(_that);case GroupConfirmPaidRequested() when confirmPaid != null:
return confirmPaid(_that);case GroupPayCashRequested() when payCash != null:
return payCash(_that);case GroupPaymentConfirmed() when confirmPayment != null:
return confirmPayment(_that);case GroupPaymentRejected() when rejectPayment != null:
return rejectPayment(_that);case GroupPaymentReminded() when remindPayment != null:
return remindPayment(_that);case GroupItemUnavailableMarked() when markItemUnavailable != null:
return markItemUnavailable(_that);case GroupPlaceOrderRequested() when placeOrder != null:
return placeOrder(_that);case GroupReceivedMarked() when received != null:
return received(_that);case GroupLeaveRequested() when leave != null:
return leave(_that);case GroupCloseRequested() when close != null:
return close(_that);case GroupFindMoreRequested() when findMore != null:
return findMore(_that);case GroupTransientCleared() when clearTransient != null:
return clearTransient(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String groupId,  String currentUserId)?  started,TResult Function()?  refreshed,TResult Function()?  appResumed,TResult Function( GroupChange change)?  realtimeReceived,TResult Function()?  becomeHost,TResult Function( String label,  String? note)?  setMeetingPoint,TResult Function( List<GroupItem> items,  int? shareInr)?  saveItems,TResult Function( String payeeFallbackName,  String note)?  payUpi,TResult Function( String? hostId,  int? amountInr)?  confirmPaid,TResult Function()?  payCash,TResult Function( String userId)?  confirmPayment,TResult Function( String userId)?  rejectPayment,TResult Function( String userId)?  remindPayment,TResult Function( String userId)?  markItemUnavailable,TResult Function()?  placeOrder,TResult Function()?  received,TResult Function()?  leave,TResult Function()?  close,TResult Function( String? landmark)?  findMore,TResult Function()?  clearTransient,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GroupStarted() when started != null:
return started(_that.groupId,_that.currentUserId);case GroupRefreshed() when refreshed != null:
return refreshed();case GroupAppResumed() when appResumed != null:
return appResumed();case GroupRealtimeReceived() when realtimeReceived != null:
return realtimeReceived(_that.change);case GroupBecomeHostRequested() when becomeHost != null:
return becomeHost();case GroupMeetingPointSet() when setMeetingPoint != null:
return setMeetingPoint(_that.label,_that.note);case GroupItemsSaved() when saveItems != null:
return saveItems(_that.items,_that.shareInr);case GroupPayUpiRequested() when payUpi != null:
return payUpi(_that.payeeFallbackName,_that.note);case GroupConfirmPaidRequested() when confirmPaid != null:
return confirmPaid(_that.hostId,_that.amountInr);case GroupPayCashRequested() when payCash != null:
return payCash();case GroupPaymentConfirmed() when confirmPayment != null:
return confirmPayment(_that.userId);case GroupPaymentRejected() when rejectPayment != null:
return rejectPayment(_that.userId);case GroupPaymentReminded() when remindPayment != null:
return remindPayment(_that.userId);case GroupItemUnavailableMarked() when markItemUnavailable != null:
return markItemUnavailable(_that.userId);case GroupPlaceOrderRequested() when placeOrder != null:
return placeOrder();case GroupReceivedMarked() when received != null:
return received();case GroupLeaveRequested() when leave != null:
return leave();case GroupCloseRequested() when close != null:
return close();case GroupFindMoreRequested() when findMore != null:
return findMore(_that.landmark);case GroupTransientCleared() when clearTransient != null:
return clearTransient();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String groupId,  String currentUserId)  started,required TResult Function()  refreshed,required TResult Function()  appResumed,required TResult Function( GroupChange change)  realtimeReceived,required TResult Function()  becomeHost,required TResult Function( String label,  String? note)  setMeetingPoint,required TResult Function( List<GroupItem> items,  int? shareInr)  saveItems,required TResult Function( String payeeFallbackName,  String note)  payUpi,required TResult Function( String? hostId,  int? amountInr)  confirmPaid,required TResult Function()  payCash,required TResult Function( String userId)  confirmPayment,required TResult Function( String userId)  rejectPayment,required TResult Function( String userId)  remindPayment,required TResult Function( String userId)  markItemUnavailable,required TResult Function()  placeOrder,required TResult Function()  received,required TResult Function()  leave,required TResult Function()  close,required TResult Function( String? landmark)  findMore,required TResult Function()  clearTransient,}) {final _that = this;
switch (_that) {
case GroupStarted():
return started(_that.groupId,_that.currentUserId);case GroupRefreshed():
return refreshed();case GroupAppResumed():
return appResumed();case GroupRealtimeReceived():
return realtimeReceived(_that.change);case GroupBecomeHostRequested():
return becomeHost();case GroupMeetingPointSet():
return setMeetingPoint(_that.label,_that.note);case GroupItemsSaved():
return saveItems(_that.items,_that.shareInr);case GroupPayUpiRequested():
return payUpi(_that.payeeFallbackName,_that.note);case GroupConfirmPaidRequested():
return confirmPaid(_that.hostId,_that.amountInr);case GroupPayCashRequested():
return payCash();case GroupPaymentConfirmed():
return confirmPayment(_that.userId);case GroupPaymentRejected():
return rejectPayment(_that.userId);case GroupPaymentReminded():
return remindPayment(_that.userId);case GroupItemUnavailableMarked():
return markItemUnavailable(_that.userId);case GroupPlaceOrderRequested():
return placeOrder();case GroupReceivedMarked():
return received();case GroupLeaveRequested():
return leave();case GroupCloseRequested():
return close();case GroupFindMoreRequested():
return findMore(_that.landmark);case GroupTransientCleared():
return clearTransient();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String groupId,  String currentUserId)?  started,TResult? Function()?  refreshed,TResult? Function()?  appResumed,TResult? Function( GroupChange change)?  realtimeReceived,TResult? Function()?  becomeHost,TResult? Function( String label,  String? note)?  setMeetingPoint,TResult? Function( List<GroupItem> items,  int? shareInr)?  saveItems,TResult? Function( String payeeFallbackName,  String note)?  payUpi,TResult? Function( String? hostId,  int? amountInr)?  confirmPaid,TResult? Function()?  payCash,TResult? Function( String userId)?  confirmPayment,TResult? Function( String userId)?  rejectPayment,TResult? Function( String userId)?  remindPayment,TResult? Function( String userId)?  markItemUnavailable,TResult? Function()?  placeOrder,TResult? Function()?  received,TResult? Function()?  leave,TResult? Function()?  close,TResult? Function( String? landmark)?  findMore,TResult? Function()?  clearTransient,}) {final _that = this;
switch (_that) {
case GroupStarted() when started != null:
return started(_that.groupId,_that.currentUserId);case GroupRefreshed() when refreshed != null:
return refreshed();case GroupAppResumed() when appResumed != null:
return appResumed();case GroupRealtimeReceived() when realtimeReceived != null:
return realtimeReceived(_that.change);case GroupBecomeHostRequested() when becomeHost != null:
return becomeHost();case GroupMeetingPointSet() when setMeetingPoint != null:
return setMeetingPoint(_that.label,_that.note);case GroupItemsSaved() when saveItems != null:
return saveItems(_that.items,_that.shareInr);case GroupPayUpiRequested() when payUpi != null:
return payUpi(_that.payeeFallbackName,_that.note);case GroupConfirmPaidRequested() when confirmPaid != null:
return confirmPaid(_that.hostId,_that.amountInr);case GroupPayCashRequested() when payCash != null:
return payCash();case GroupPaymentConfirmed() when confirmPayment != null:
return confirmPayment(_that.userId);case GroupPaymentRejected() when rejectPayment != null:
return rejectPayment(_that.userId);case GroupPaymentReminded() when remindPayment != null:
return remindPayment(_that.userId);case GroupItemUnavailableMarked() when markItemUnavailable != null:
return markItemUnavailable(_that.userId);case GroupPlaceOrderRequested() when placeOrder != null:
return placeOrder();case GroupReceivedMarked() when received != null:
return received();case GroupLeaveRequested() when leave != null:
return leave();case GroupCloseRequested() when close != null:
return close();case GroupFindMoreRequested() when findMore != null:
return findMore(_that.landmark);case GroupTransientCleared() when clearTransient != null:
return clearTransient();case _:
  return null;

}
}

}

/// @nodoc


class GroupStarted implements GroupEvent {
  const GroupStarted({required this.groupId, required this.currentUserId});
  

 final  String groupId;
 final  String currentUserId;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupStarted&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.currentUserId, currentUserId) || other.currentUserId == currentUserId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,groupId,currentUserId);
}

@override
String toString() {
    return 'GroupEvent.started(groupId: $groupId, currentUserId: $currentUserId)';
}


}




/// @nodoc


class GroupRefreshed implements GroupEvent {
  const GroupRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.refreshed()';
}


}




/// @nodoc


class GroupAppResumed implements GroupEvent {
  const GroupAppResumed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupAppResumed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.appResumed()';
}


}




/// @nodoc


class GroupRealtimeReceived implements GroupEvent {
  const GroupRealtimeReceived(this.change);
  

 final  GroupChange change;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupRealtimeReceived&&(identical(other.change, change) || other.change == change));
}


@override
int get hashCode {
    return Object.hash(runtimeType,change);
}

@override
String toString() {
    return 'GroupEvent.realtimeReceived(change: $change)';
}


}




/// @nodoc


class GroupBecomeHostRequested implements GroupEvent {
  const GroupBecomeHostRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupBecomeHostRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.becomeHost()';
}


}




/// @nodoc


class GroupMeetingPointSet implements GroupEvent {
  const GroupMeetingPointSet({required this.label, this.note});
  

 final  String label;
 final  String? note;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMeetingPointSet&&(identical(other.label, label) || other.label == label)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,note);
}

@override
String toString() {
    return 'GroupEvent.setMeetingPoint(label: $label, note: $note)';
}


}




/// @nodoc


class GroupItemsSaved implements GroupEvent {
  const GroupItemsSaved({required  List<GroupItem> items, this.shareInr}): _items = items;
  

 final  List<GroupItem> _items;
 List<GroupItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  int? shareInr;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupItemsSaved&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.shareInr, shareInr) || other.shareInr == shareInr));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),shareInr);
}

@override
String toString() {
    return 'GroupEvent.saveItems(items: $items, shareInr: $shareInr)';
}


}




/// @nodoc


class GroupPayUpiRequested implements GroupEvent {
  const GroupPayUpiRequested({required this.payeeFallbackName, required this.note});
  

 final  String payeeFallbackName;
 final  String note;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupPayUpiRequested&&(identical(other.payeeFallbackName, payeeFallbackName) || other.payeeFallbackName == payeeFallbackName)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,payeeFallbackName,note);
}

@override
String toString() {
    return 'GroupEvent.payUpi(payeeFallbackName: $payeeFallbackName, note: $note)';
}


}




/// @nodoc


class GroupConfirmPaidRequested implements GroupEvent {
  const GroupConfirmPaidRequested({this.hostId, this.amountInr});
  

 final  String? hostId;
 final  int? amountInr;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupConfirmPaidRequested&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.amountInr, amountInr) || other.amountInr == amountInr));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hostId,amountInr);
}

@override
String toString() {
    return 'GroupEvent.confirmPaid(hostId: $hostId, amountInr: $amountInr)';
}


}




/// @nodoc


class GroupPayCashRequested implements GroupEvent {
  const GroupPayCashRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupPayCashRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.payCash()';
}


}




/// @nodoc


class GroupPaymentConfirmed implements GroupEvent {
  const GroupPaymentConfirmed(this.userId);
  

 final  String userId;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupPaymentConfirmed&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId);
}

@override
String toString() {
    return 'GroupEvent.confirmPayment(userId: $userId)';
}


}




/// @nodoc


class GroupPaymentRejected implements GroupEvent {
  const GroupPaymentRejected(this.userId);
  

 final  String userId;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupPaymentRejected&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId);
}

@override
String toString() {
    return 'GroupEvent.rejectPayment(userId: $userId)';
}


}




/// @nodoc


class GroupPaymentReminded implements GroupEvent {
  const GroupPaymentReminded(this.userId);
  

 final  String userId;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupPaymentReminded&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId);
}

@override
String toString() {
    return 'GroupEvent.remindPayment(userId: $userId)';
}


}




/// @nodoc


class GroupItemUnavailableMarked implements GroupEvent {
  const GroupItemUnavailableMarked(this.userId);
  

 final  String userId;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupItemUnavailableMarked&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId);
}

@override
String toString() {
    return 'GroupEvent.markItemUnavailable(userId: $userId)';
}


}




/// @nodoc


class GroupPlaceOrderRequested implements GroupEvent {
  const GroupPlaceOrderRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupPlaceOrderRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.placeOrder()';
}


}




/// @nodoc


class GroupReceivedMarked implements GroupEvent {
  const GroupReceivedMarked();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupReceivedMarked);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.received()';
}


}




/// @nodoc


class GroupLeaveRequested implements GroupEvent {
  const GroupLeaveRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupLeaveRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.leave()';
}


}




/// @nodoc


class GroupCloseRequested implements GroupEvent {
  const GroupCloseRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupCloseRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.close()';
}


}




/// @nodoc


class GroupFindMoreRequested implements GroupEvent {
  const GroupFindMoreRequested({this.landmark});
  

 final  String? landmark;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupFindMoreRequested&&(identical(other.landmark, landmark) || other.landmark == landmark));
}


@override
int get hashCode {
    return Object.hash(runtimeType,landmark);
}

@override
String toString() {
    return 'GroupEvent.findMore(landmark: $landmark)';
}


}




/// @nodoc


class GroupTransientCleared implements GroupEvent {
  const GroupTransientCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupEvent.clearTransient()';
}


}




/// @nodoc
mixin _$GroupPaymentPrompt {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupPaymentPrompt);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupPaymentPrompt()';
}


}

/// @nodoc
class $GroupPaymentPromptCopyWith<$Res>  {
$GroupPaymentPromptCopyWith(GroupPaymentPrompt _, $Res Function(GroupPaymentPrompt) __);
}


/// Adds pattern-matching-related methods to [GroupPaymentPrompt].
extension GroupPaymentPromptPatterns on GroupPaymentPrompt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GroupAwaitingPaymentConfirmation value)?  awaitingPaymentConfirmation,TResult Function( GroupUpiFallback value)?  upiFallback,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GroupAwaitingPaymentConfirmation() when awaitingPaymentConfirmation != null:
return awaitingPaymentConfirmation(_that);case GroupUpiFallback() when upiFallback != null:
return upiFallback(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GroupAwaitingPaymentConfirmation value)  awaitingPaymentConfirmation,required TResult Function( GroupUpiFallback value)  upiFallback,}){
final _that = this;
switch (_that) {
case GroupAwaitingPaymentConfirmation():
return awaitingPaymentConfirmation(_that);case GroupUpiFallback():
return upiFallback(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GroupAwaitingPaymentConfirmation value)?  awaitingPaymentConfirmation,TResult? Function( GroupUpiFallback value)?  upiFallback,}){
final _that = this;
switch (_that) {
case GroupAwaitingPaymentConfirmation() when awaitingPaymentConfirmation != null:
return awaitingPaymentConfirmation(_that);case GroupUpiFallback() when upiFallback != null:
return upiFallback(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  awaitingPaymentConfirmation,TResult Function( String upiId,  int amountInr)?  upiFallback,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GroupAwaitingPaymentConfirmation() when awaitingPaymentConfirmation != null:
return awaitingPaymentConfirmation();case GroupUpiFallback() when upiFallback != null:
return upiFallback(_that.upiId,_that.amountInr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  awaitingPaymentConfirmation,required TResult Function( String upiId,  int amountInr)  upiFallback,}) {final _that = this;
switch (_that) {
case GroupAwaitingPaymentConfirmation():
return awaitingPaymentConfirmation();case GroupUpiFallback():
return upiFallback(_that.upiId,_that.amountInr);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  awaitingPaymentConfirmation,TResult? Function( String upiId,  int amountInr)?  upiFallback,}) {final _that = this;
switch (_that) {
case GroupAwaitingPaymentConfirmation() when awaitingPaymentConfirmation != null:
return awaitingPaymentConfirmation();case GroupUpiFallback() when upiFallback != null:
return upiFallback(_that.upiId,_that.amountInr);case _:
  return null;

}
}

}

/// @nodoc


class GroupAwaitingPaymentConfirmation implements GroupPaymentPrompt {
  const GroupAwaitingPaymentConfirmation();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupAwaitingPaymentConfirmation);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupPaymentPrompt.awaitingPaymentConfirmation()';
}


}




/// @nodoc


class GroupUpiFallback implements GroupPaymentPrompt {
  const GroupUpiFallback({required this.upiId, required this.amountInr});
  

 final  String upiId;
 final  int amountInr;

/// Create a copy of GroupPaymentPrompt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupUpiFallbackCopyWith<GroupUpiFallback> get copyWith => _$GroupUpiFallbackCopyWithImpl<GroupUpiFallback>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupUpiFallback&&(identical(other.upiId, upiId) || other.upiId == upiId)&&(identical(other.amountInr, amountInr) || other.amountInr == amountInr));
}


@override
int get hashCode {
    return Object.hash(runtimeType,upiId,amountInr);
}

@override
String toString() {
    return 'GroupPaymentPrompt.upiFallback(upiId: $upiId, amountInr: $amountInr)';
}


}

/// @nodoc
abstract mixin class $GroupUpiFallbackCopyWith<$Res> implements $GroupPaymentPromptCopyWith<$Res> {
  factory $GroupUpiFallbackCopyWith(GroupUpiFallback value, $Res Function(GroupUpiFallback) _then) = _$GroupUpiFallbackCopyWithImpl;
@useResult
$Res call({
 String upiId, int amountInr
});




}
/// @nodoc
class _$GroupUpiFallbackCopyWithImpl<$Res>
    implements $GroupUpiFallbackCopyWith<$Res> {
  _$GroupUpiFallbackCopyWithImpl(this._self, this._then);

  final GroupUpiFallback _self;
  final $Res Function(GroupUpiFallback) _then;

/// Create a copy of GroupPaymentPrompt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? upiId = null,Object? amountInr = null,}) {
  return _then(GroupUpiFallback(
upiId: null == upiId ? _self.upiId : upiId // ignore: cast_nullable_to_non_nullable
as String,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$GroupTransientMessage {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage()';
}


}

/// @nodoc
class $GroupTransientMessageCopyWith<$Res>  {
$GroupTransientMessageCopyWith(GroupTransientMessage _, $Res Function(GroupTransientMessage) __);
}


/// Adds pattern-matching-related methods to [GroupTransientMessage].
extension GroupTransientMessagePatterns on GroupTransientMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GroupTransientPaymentsNotSettled value)?  paymentsNotSettled,TResult Function( GroupTransientItemsMissing value)?  itemsMissing,TResult Function( GroupTransientHostChangeLocked value)?  hostChangeLocked,TResult Function( GroupTransientShareRequired value)?  shareRequired,TResult Function( GroupTransientHostHasNoUpi value)?  hostHasNoUpi,TResult Function( GroupTransientRemindTooSoon value)?  remindTooSoon,TResult Function( GroupTransientLeaveNotAllowed value)?  leaveNotAllowed,TResult Function( GroupTransientReminderSent value)?  reminderSent,TResult Function( GroupTransientFindMorePosted value)?  findMorePosted,TResult Function( GroupTransientLocationRequired value)?  locationRequired,TResult Function( GroupTransientPaymentChanged value)?  paymentChanged,TResult Function( GroupTransientMemberGone value)?  memberGone,TResult Function( GroupTransientOffline value)?  offline,TResult Function( GroupTransientServerWaking value)?  serverWaking,TResult Function( GroupTransientFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GroupTransientPaymentsNotSettled() when paymentsNotSettled != null:
return paymentsNotSettled(_that);case GroupTransientItemsMissing() when itemsMissing != null:
return itemsMissing(_that);case GroupTransientHostChangeLocked() when hostChangeLocked != null:
return hostChangeLocked(_that);case GroupTransientShareRequired() when shareRequired != null:
return shareRequired(_that);case GroupTransientHostHasNoUpi() when hostHasNoUpi != null:
return hostHasNoUpi(_that);case GroupTransientRemindTooSoon() when remindTooSoon != null:
return remindTooSoon(_that);case GroupTransientLeaveNotAllowed() when leaveNotAllowed != null:
return leaveNotAllowed(_that);case GroupTransientReminderSent() when reminderSent != null:
return reminderSent(_that);case GroupTransientFindMorePosted() when findMorePosted != null:
return findMorePosted(_that);case GroupTransientLocationRequired() when locationRequired != null:
return locationRequired(_that);case GroupTransientPaymentChanged() when paymentChanged != null:
return paymentChanged(_that);case GroupTransientMemberGone() when memberGone != null:
return memberGone(_that);case GroupTransientOffline() when offline != null:
return offline(_that);case GroupTransientServerWaking() when serverWaking != null:
return serverWaking(_that);case GroupTransientFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GroupTransientPaymentsNotSettled value)  paymentsNotSettled,required TResult Function( GroupTransientItemsMissing value)  itemsMissing,required TResult Function( GroupTransientHostChangeLocked value)  hostChangeLocked,required TResult Function( GroupTransientShareRequired value)  shareRequired,required TResult Function( GroupTransientHostHasNoUpi value)  hostHasNoUpi,required TResult Function( GroupTransientRemindTooSoon value)  remindTooSoon,required TResult Function( GroupTransientLeaveNotAllowed value)  leaveNotAllowed,required TResult Function( GroupTransientReminderSent value)  reminderSent,required TResult Function( GroupTransientFindMorePosted value)  findMorePosted,required TResult Function( GroupTransientLocationRequired value)  locationRequired,required TResult Function( GroupTransientPaymentChanged value)  paymentChanged,required TResult Function( GroupTransientMemberGone value)  memberGone,required TResult Function( GroupTransientOffline value)  offline,required TResult Function( GroupTransientServerWaking value)  serverWaking,required TResult Function( GroupTransientFailure value)  failure,}){
final _that = this;
switch (_that) {
case GroupTransientPaymentsNotSettled():
return paymentsNotSettled(_that);case GroupTransientItemsMissing():
return itemsMissing(_that);case GroupTransientHostChangeLocked():
return hostChangeLocked(_that);case GroupTransientShareRequired():
return shareRequired(_that);case GroupTransientHostHasNoUpi():
return hostHasNoUpi(_that);case GroupTransientRemindTooSoon():
return remindTooSoon(_that);case GroupTransientLeaveNotAllowed():
return leaveNotAllowed(_that);case GroupTransientReminderSent():
return reminderSent(_that);case GroupTransientFindMorePosted():
return findMorePosted(_that);case GroupTransientLocationRequired():
return locationRequired(_that);case GroupTransientPaymentChanged():
return paymentChanged(_that);case GroupTransientMemberGone():
return memberGone(_that);case GroupTransientOffline():
return offline(_that);case GroupTransientServerWaking():
return serverWaking(_that);case GroupTransientFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GroupTransientPaymentsNotSettled value)?  paymentsNotSettled,TResult? Function( GroupTransientItemsMissing value)?  itemsMissing,TResult? Function( GroupTransientHostChangeLocked value)?  hostChangeLocked,TResult? Function( GroupTransientShareRequired value)?  shareRequired,TResult? Function( GroupTransientHostHasNoUpi value)?  hostHasNoUpi,TResult? Function( GroupTransientRemindTooSoon value)?  remindTooSoon,TResult? Function( GroupTransientLeaveNotAllowed value)?  leaveNotAllowed,TResult? Function( GroupTransientReminderSent value)?  reminderSent,TResult? Function( GroupTransientFindMorePosted value)?  findMorePosted,TResult? Function( GroupTransientLocationRequired value)?  locationRequired,TResult? Function( GroupTransientPaymentChanged value)?  paymentChanged,TResult? Function( GroupTransientMemberGone value)?  memberGone,TResult? Function( GroupTransientOffline value)?  offline,TResult? Function( GroupTransientServerWaking value)?  serverWaking,TResult? Function( GroupTransientFailure value)?  failure,}){
final _that = this;
switch (_that) {
case GroupTransientPaymentsNotSettled() when paymentsNotSettled != null:
return paymentsNotSettled(_that);case GroupTransientItemsMissing() when itemsMissing != null:
return itemsMissing(_that);case GroupTransientHostChangeLocked() when hostChangeLocked != null:
return hostChangeLocked(_that);case GroupTransientShareRequired() when shareRequired != null:
return shareRequired(_that);case GroupTransientHostHasNoUpi() when hostHasNoUpi != null:
return hostHasNoUpi(_that);case GroupTransientRemindTooSoon() when remindTooSoon != null:
return remindTooSoon(_that);case GroupTransientLeaveNotAllowed() when leaveNotAllowed != null:
return leaveNotAllowed(_that);case GroupTransientReminderSent() when reminderSent != null:
return reminderSent(_that);case GroupTransientFindMorePosted() when findMorePosted != null:
return findMorePosted(_that);case GroupTransientLocationRequired() when locationRequired != null:
return locationRequired(_that);case GroupTransientPaymentChanged() when paymentChanged != null:
return paymentChanged(_that);case GroupTransientMemberGone() when memberGone != null:
return memberGone(_that);case GroupTransientOffline() when offline != null:
return offline(_that);case GroupTransientServerWaking() when serverWaking != null:
return serverWaking(_that);case GroupTransientFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  paymentsNotSettled,TResult Function()?  itemsMissing,TResult Function()?  hostChangeLocked,TResult Function()?  shareRequired,TResult Function( String? hostName)?  hostHasNoUpi,TResult Function()?  remindTooSoon,TResult Function()?  leaveNotAllowed,TResult Function()?  reminderSent,TResult Function()?  findMorePosted,TResult Function()?  locationRequired,TResult Function()?  paymentChanged,TResult Function()?  memberGone,TResult Function()?  offline,TResult Function()?  serverWaking,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GroupTransientPaymentsNotSettled() when paymentsNotSettled != null:
return paymentsNotSettled();case GroupTransientItemsMissing() when itemsMissing != null:
return itemsMissing();case GroupTransientHostChangeLocked() when hostChangeLocked != null:
return hostChangeLocked();case GroupTransientShareRequired() when shareRequired != null:
return shareRequired();case GroupTransientHostHasNoUpi() when hostHasNoUpi != null:
return hostHasNoUpi(_that.hostName);case GroupTransientRemindTooSoon() when remindTooSoon != null:
return remindTooSoon();case GroupTransientLeaveNotAllowed() when leaveNotAllowed != null:
return leaveNotAllowed();case GroupTransientReminderSent() when reminderSent != null:
return reminderSent();case GroupTransientFindMorePosted() when findMorePosted != null:
return findMorePosted();case GroupTransientLocationRequired() when locationRequired != null:
return locationRequired();case GroupTransientPaymentChanged() when paymentChanged != null:
return paymentChanged();case GroupTransientMemberGone() when memberGone != null:
return memberGone();case GroupTransientOffline() when offline != null:
return offline();case GroupTransientServerWaking() when serverWaking != null:
return serverWaking();case GroupTransientFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  paymentsNotSettled,required TResult Function()  itemsMissing,required TResult Function()  hostChangeLocked,required TResult Function()  shareRequired,required TResult Function( String? hostName)  hostHasNoUpi,required TResult Function()  remindTooSoon,required TResult Function()  leaveNotAllowed,required TResult Function()  reminderSent,required TResult Function()  findMorePosted,required TResult Function()  locationRequired,required TResult Function()  paymentChanged,required TResult Function()  memberGone,required TResult Function()  offline,required TResult Function()  serverWaking,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case GroupTransientPaymentsNotSettled():
return paymentsNotSettled();case GroupTransientItemsMissing():
return itemsMissing();case GroupTransientHostChangeLocked():
return hostChangeLocked();case GroupTransientShareRequired():
return shareRequired();case GroupTransientHostHasNoUpi():
return hostHasNoUpi(_that.hostName);case GroupTransientRemindTooSoon():
return remindTooSoon();case GroupTransientLeaveNotAllowed():
return leaveNotAllowed();case GroupTransientReminderSent():
return reminderSent();case GroupTransientFindMorePosted():
return findMorePosted();case GroupTransientLocationRequired():
return locationRequired();case GroupTransientPaymentChanged():
return paymentChanged();case GroupTransientMemberGone():
return memberGone();case GroupTransientOffline():
return offline();case GroupTransientServerWaking():
return serverWaking();case GroupTransientFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  paymentsNotSettled,TResult? Function()?  itemsMissing,TResult? Function()?  hostChangeLocked,TResult? Function()?  shareRequired,TResult? Function( String? hostName)?  hostHasNoUpi,TResult? Function()?  remindTooSoon,TResult? Function()?  leaveNotAllowed,TResult? Function()?  reminderSent,TResult? Function()?  findMorePosted,TResult? Function()?  locationRequired,TResult? Function()?  paymentChanged,TResult? Function()?  memberGone,TResult? Function()?  offline,TResult? Function()?  serverWaking,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case GroupTransientPaymentsNotSettled() when paymentsNotSettled != null:
return paymentsNotSettled();case GroupTransientItemsMissing() when itemsMissing != null:
return itemsMissing();case GroupTransientHostChangeLocked() when hostChangeLocked != null:
return hostChangeLocked();case GroupTransientShareRequired() when shareRequired != null:
return shareRequired();case GroupTransientHostHasNoUpi() when hostHasNoUpi != null:
return hostHasNoUpi(_that.hostName);case GroupTransientRemindTooSoon() when remindTooSoon != null:
return remindTooSoon();case GroupTransientLeaveNotAllowed() when leaveNotAllowed != null:
return leaveNotAllowed();case GroupTransientReminderSent() when reminderSent != null:
return reminderSent();case GroupTransientFindMorePosted() when findMorePosted != null:
return findMorePosted();case GroupTransientLocationRequired() when locationRequired != null:
return locationRequired();case GroupTransientPaymentChanged() when paymentChanged != null:
return paymentChanged();case GroupTransientMemberGone() when memberGone != null:
return memberGone();case GroupTransientOffline() when offline != null:
return offline();case GroupTransientServerWaking() when serverWaking != null:
return serverWaking();case GroupTransientFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class GroupTransientPaymentsNotSettled implements GroupTransientMessage {
  const GroupTransientPaymentsNotSettled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientPaymentsNotSettled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.paymentsNotSettled()';
}


}




/// @nodoc


class GroupTransientItemsMissing implements GroupTransientMessage {
  const GroupTransientItemsMissing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientItemsMissing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.itemsMissing()';
}


}




/// @nodoc


class GroupTransientHostChangeLocked implements GroupTransientMessage {
  const GroupTransientHostChangeLocked();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientHostChangeLocked);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.hostChangeLocked()';
}


}




/// @nodoc


class GroupTransientShareRequired implements GroupTransientMessage {
  const GroupTransientShareRequired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientShareRequired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.shareRequired()';
}


}




/// @nodoc


class GroupTransientHostHasNoUpi implements GroupTransientMessage {
  const GroupTransientHostHasNoUpi({this.hostName});
  

 final  String? hostName;

/// Create a copy of GroupTransientMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupTransientHostHasNoUpiCopyWith<GroupTransientHostHasNoUpi> get copyWith => _$GroupTransientHostHasNoUpiCopyWithImpl<GroupTransientHostHasNoUpi>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientHostHasNoUpi&&(identical(other.hostName, hostName) || other.hostName == hostName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hostName);
}

@override
String toString() {
    return 'GroupTransientMessage.hostHasNoUpi(hostName: $hostName)';
}


}

/// @nodoc
abstract mixin class $GroupTransientHostHasNoUpiCopyWith<$Res> implements $GroupTransientMessageCopyWith<$Res> {
  factory $GroupTransientHostHasNoUpiCopyWith(GroupTransientHostHasNoUpi value, $Res Function(GroupTransientHostHasNoUpi) _then) = _$GroupTransientHostHasNoUpiCopyWithImpl;
@useResult
$Res call({
 String? hostName
});




}
/// @nodoc
class _$GroupTransientHostHasNoUpiCopyWithImpl<$Res>
    implements $GroupTransientHostHasNoUpiCopyWith<$Res> {
  _$GroupTransientHostHasNoUpiCopyWithImpl(this._self, this._then);

  final GroupTransientHostHasNoUpi _self;
  final $Res Function(GroupTransientHostHasNoUpi) _then;

/// Create a copy of GroupTransientMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? hostName = freezed,}) {
  return _then(GroupTransientHostHasNoUpi(
hostName: freezed == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class GroupTransientRemindTooSoon implements GroupTransientMessage {
  const GroupTransientRemindTooSoon();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientRemindTooSoon);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.remindTooSoon()';
}


}




/// @nodoc


class GroupTransientLeaveNotAllowed implements GroupTransientMessage {
  const GroupTransientLeaveNotAllowed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientLeaveNotAllowed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.leaveNotAllowed()';
}


}




/// @nodoc


class GroupTransientReminderSent implements GroupTransientMessage {
  const GroupTransientReminderSent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientReminderSent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.reminderSent()';
}


}




/// @nodoc


class GroupTransientFindMorePosted implements GroupTransientMessage {
  const GroupTransientFindMorePosted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientFindMorePosted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.findMorePosted()';
}


}




/// @nodoc


class GroupTransientLocationRequired implements GroupTransientMessage {
  const GroupTransientLocationRequired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientLocationRequired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.locationRequired()';
}


}




/// @nodoc


class GroupTransientPaymentChanged implements GroupTransientMessage {
  const GroupTransientPaymentChanged();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientPaymentChanged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.paymentChanged()';
}


}




/// @nodoc


class GroupTransientMemberGone implements GroupTransientMessage {
  const GroupTransientMemberGone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientMemberGone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.memberGone()';
}


}




/// @nodoc


class GroupTransientOffline implements GroupTransientMessage {
  const GroupTransientOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.offline()';
}


}




/// @nodoc


class GroupTransientServerWaking implements GroupTransientMessage {
  const GroupTransientServerWaking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientServerWaking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupTransientMessage.serverWaking()';
}


}




/// @nodoc


class GroupTransientFailure implements GroupTransientMessage {
  const GroupTransientFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of GroupTransientMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupTransientFailureCopyWith<GroupTransientFailure> get copyWith => _$GroupTransientFailureCopyWithImpl<GroupTransientFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupTransientFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'GroupTransientMessage.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $GroupTransientFailureCopyWith<$Res> implements $GroupTransientMessageCopyWith<$Res> {
  factory $GroupTransientFailureCopyWith(GroupTransientFailure value, $Res Function(GroupTransientFailure) _then) = _$GroupTransientFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$GroupTransientFailureCopyWithImpl<$Res>
    implements $GroupTransientFailureCopyWith<$Res> {
  _$GroupTransientFailureCopyWithImpl(this._self, this._then);

  final GroupTransientFailure _self;
  final $Res Function(GroupTransientFailure) _then;

/// Create a copy of GroupTransientMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(GroupTransientFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc
mixin _$GroupState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupState()';
}


}

/// @nodoc
class $GroupStateCopyWith<$Res>  {
$GroupStateCopyWith(GroupState _, $Res Function(GroupState) __);
}


/// Adds pattern-matching-related methods to [GroupState].
extension GroupStatePatterns on GroupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GroupLoading value)?  loading,TResult Function( GroupReady value)?  ready,TResult Function( GroupOffline value)?  offline,TResult Function( GroupServerWaking value)?  serverWaking,TResult Function( GroupError value)?  error,TResult Function( GroupEnded value)?  ended,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GroupLoading() when loading != null:
return loading(_that);case GroupReady() when ready != null:
return ready(_that);case GroupOffline() when offline != null:
return offline(_that);case GroupServerWaking() when serverWaking != null:
return serverWaking(_that);case GroupError() when error != null:
return error(_that);case GroupEnded() when ended != null:
return ended(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GroupLoading value)  loading,required TResult Function( GroupReady value)  ready,required TResult Function( GroupOffline value)  offline,required TResult Function( GroupServerWaking value)  serverWaking,required TResult Function( GroupError value)  error,required TResult Function( GroupEnded value)  ended,}){
final _that = this;
switch (_that) {
case GroupLoading():
return loading(_that);case GroupReady():
return ready(_that);case GroupOffline():
return offline(_that);case GroupServerWaking():
return serverWaking(_that);case GroupError():
return error(_that);case GroupEnded():
return ended(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GroupLoading value)?  loading,TResult? Function( GroupReady value)?  ready,TResult? Function( GroupOffline value)?  offline,TResult? Function( GroupServerWaking value)?  serverWaking,TResult? Function( GroupError value)?  error,TResult? Function( GroupEnded value)?  ended,}){
final _that = this;
switch (_that) {
case GroupLoading() when loading != null:
return loading(_that);case GroupReady() when ready != null:
return ready(_that);case GroupOffline() when offline != null:
return offline(_that);case GroupServerWaking() when serverWaking != null:
return serverWaking(_that);case GroupError() when error != null:
return error(_that);case GroupEnded() when ended != null:
return ended(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Group group,  GroupMember? me,  GroupBusyAction? busyAction,  GroupTransientMessage? transientMessage,  GroupPaymentPrompt? paymentPrompt)?  ready,TResult Function()?  offline,TResult Function()?  serverWaking,TResult Function( AppFailure failure)?  error,TResult Function( GroupCloseReason? closeReason,  String? ratingPromptId,  bool left)?  ended,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GroupLoading() when loading != null:
return loading();case GroupReady() when ready != null:
return ready(_that.group,_that.me,_that.busyAction,_that.transientMessage,_that.paymentPrompt);case GroupOffline() when offline != null:
return offline();case GroupServerWaking() when serverWaking != null:
return serverWaking();case GroupError() when error != null:
return error(_that.failure);case GroupEnded() when ended != null:
return ended(_that.closeReason,_that.ratingPromptId,_that.left);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Group group,  GroupMember? me,  GroupBusyAction? busyAction,  GroupTransientMessage? transientMessage,  GroupPaymentPrompt? paymentPrompt)  ready,required TResult Function()  offline,required TResult Function()  serverWaking,required TResult Function( AppFailure failure)  error,required TResult Function( GroupCloseReason? closeReason,  String? ratingPromptId,  bool left)  ended,}) {final _that = this;
switch (_that) {
case GroupLoading():
return loading();case GroupReady():
return ready(_that.group,_that.me,_that.busyAction,_that.transientMessage,_that.paymentPrompt);case GroupOffline():
return offline();case GroupServerWaking():
return serverWaking();case GroupError():
return error(_that.failure);case GroupEnded():
return ended(_that.closeReason,_that.ratingPromptId,_that.left);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Group group,  GroupMember? me,  GroupBusyAction? busyAction,  GroupTransientMessage? transientMessage,  GroupPaymentPrompt? paymentPrompt)?  ready,TResult? Function()?  offline,TResult? Function()?  serverWaking,TResult? Function( AppFailure failure)?  error,TResult? Function( GroupCloseReason? closeReason,  String? ratingPromptId,  bool left)?  ended,}) {final _that = this;
switch (_that) {
case GroupLoading() when loading != null:
return loading();case GroupReady() when ready != null:
return ready(_that.group,_that.me,_that.busyAction,_that.transientMessage,_that.paymentPrompt);case GroupOffline() when offline != null:
return offline();case GroupServerWaking() when serverWaking != null:
return serverWaking();case GroupError() when error != null:
return error(_that.failure);case GroupEnded() when ended != null:
return ended(_that.closeReason,_that.ratingPromptId,_that.left);case _:
  return null;

}
}

}

/// @nodoc


class GroupLoading implements GroupState {
  const GroupLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupState.loading()';
}


}




/// @nodoc


class GroupReady implements GroupState {
  const GroupReady({required this.group, required this.me, this.busyAction, this.transientMessage, this.paymentPrompt});
  

 final  Group group;
 final  GroupMember? me;
 final  GroupBusyAction? busyAction;
 final  GroupTransientMessage? transientMessage;
 final  GroupPaymentPrompt? paymentPrompt;

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupReadyCopyWith<GroupReady> get copyWith => _$GroupReadyCopyWithImpl<GroupReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupReady&&(identical(other.group, group) || other.group == group)&&(identical(other.me, me) || other.me == me)&&(identical(other.busyAction, busyAction) || other.busyAction == busyAction)&&(identical(other.transientMessage, transientMessage) || other.transientMessage == transientMessage)&&(identical(other.paymentPrompt, paymentPrompt) || other.paymentPrompt == paymentPrompt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,group,me,busyAction,transientMessage,paymentPrompt);
}

@override
String toString() {
    return 'GroupState.ready(group: $group, me: $me, busyAction: $busyAction, transientMessage: $transientMessage, paymentPrompt: $paymentPrompt)';
}


}

/// @nodoc
abstract mixin class $GroupReadyCopyWith<$Res> implements $GroupStateCopyWith<$Res> {
  factory $GroupReadyCopyWith(GroupReady value, $Res Function(GroupReady) _then) = _$GroupReadyCopyWithImpl;
@useResult
$Res call({
 Group group, GroupMember? me, GroupBusyAction? busyAction, GroupTransientMessage? transientMessage, GroupPaymentPrompt? paymentPrompt
});


$GroupCopyWith<$Res> get group;$GroupMemberCopyWith<$Res>? get me;$GroupTransientMessageCopyWith<$Res>? get transientMessage;$GroupPaymentPromptCopyWith<$Res>? get paymentPrompt;

}
/// @nodoc
class _$GroupReadyCopyWithImpl<$Res>
    implements $GroupReadyCopyWith<$Res> {
  _$GroupReadyCopyWithImpl(this._self, this._then);

  final GroupReady _self;
  final $Res Function(GroupReady) _then;

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? group = null,Object? me = freezed,Object? busyAction = freezed,Object? transientMessage = freezed,Object? paymentPrompt = freezed,}) {
  return _then(GroupReady(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as Group,me: freezed == me ? _self.me : me // ignore: cast_nullable_to_non_nullable
as GroupMember?,busyAction: freezed == busyAction ? _self.busyAction : busyAction // ignore: cast_nullable_to_non_nullable
as GroupBusyAction?,transientMessage: freezed == transientMessage ? _self.transientMessage : transientMessage // ignore: cast_nullable_to_non_nullable
as GroupTransientMessage?,paymentPrompt: freezed == paymentPrompt ? _self.paymentPrompt : paymentPrompt // ignore: cast_nullable_to_non_nullable
as GroupPaymentPrompt?,
  ));
}

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupCopyWith<$Res> get group {
  
  return $GroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupMemberCopyWith<$Res>? get me {
    if (_self.me == null) {
    return null;
  }

  return $GroupMemberCopyWith<$Res>(_self.me!, (value) {
    return _then(_self.copyWith(me: value));
  });
}/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupTransientMessageCopyWith<$Res>? get transientMessage {
    if (_self.transientMessage == null) {
    return null;
  }

  return $GroupTransientMessageCopyWith<$Res>(_self.transientMessage!, (value) {
    return _then(_self.copyWith(transientMessage: value));
  });
}/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupPaymentPromptCopyWith<$Res>? get paymentPrompt {
    if (_self.paymentPrompt == null) {
    return null;
  }

  return $GroupPaymentPromptCopyWith<$Res>(_self.paymentPrompt!, (value) {
    return _then(_self.copyWith(paymentPrompt: value));
  });
}
}

/// @nodoc


class GroupOffline implements GroupState {
  const GroupOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupState.offline()';
}


}




/// @nodoc


class GroupServerWaking implements GroupState {
  const GroupServerWaking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupServerWaking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupState.serverWaking()';
}


}




/// @nodoc


class GroupError implements GroupState {
  const GroupError(this.failure);
  

 final  AppFailure failure;

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupErrorCopyWith<GroupError> get copyWith => _$GroupErrorCopyWithImpl<GroupError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'GroupState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $GroupErrorCopyWith<$Res> implements $GroupStateCopyWith<$Res> {
  factory $GroupErrorCopyWith(GroupError value, $Res Function(GroupError) _then) = _$GroupErrorCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$GroupErrorCopyWithImpl<$Res>
    implements $GroupErrorCopyWith<$Res> {
  _$GroupErrorCopyWithImpl(this._self, this._then);

  final GroupError _self;
  final $Res Function(GroupError) _then;

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(GroupError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class GroupEnded implements GroupState {
  const GroupEnded({this.closeReason, this.ratingPromptId, this.left = false});
  

 final  GroupCloseReason? closeReason;
 final  String? ratingPromptId;
@JsonKey() final  bool left;

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupEndedCopyWith<GroupEnded> get copyWith => _$GroupEndedCopyWithImpl<GroupEnded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupEnded&&(identical(other.closeReason, closeReason) || other.closeReason == closeReason)&&(identical(other.ratingPromptId, ratingPromptId) || other.ratingPromptId == ratingPromptId)&&(identical(other.left, left) || other.left == left));
}


@override
int get hashCode {
    return Object.hash(runtimeType,closeReason,ratingPromptId,left);
}

@override
String toString() {
    return 'GroupState.ended(closeReason: $closeReason, ratingPromptId: $ratingPromptId, left: $left)';
}


}

/// @nodoc
abstract mixin class $GroupEndedCopyWith<$Res> implements $GroupStateCopyWith<$Res> {
  factory $GroupEndedCopyWith(GroupEnded value, $Res Function(GroupEnded) _then) = _$GroupEndedCopyWithImpl;
@useResult
$Res call({
 GroupCloseReason? closeReason, String? ratingPromptId, bool left
});




}
/// @nodoc
class _$GroupEndedCopyWithImpl<$Res>
    implements $GroupEndedCopyWith<$Res> {
  _$GroupEndedCopyWithImpl(this._self, this._then);

  final GroupEnded _self;
  final $Res Function(GroupEnded) _then;

/// Create a copy of GroupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? closeReason = freezed,Object? ratingPromptId = freezed,Object? left = null,}) {
  return _then(GroupEnded(
closeReason: freezed == closeReason ? _self.closeReason : closeReason // ignore: cast_nullable_to_non_nullable
as GroupCloseReason?,ratingPromptId: freezed == ratingPromptId ? _self.ratingPromptId : ratingPromptId // ignore: cast_nullable_to_non_nullable
as String?,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
