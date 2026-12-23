// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

part 'group.freezed.dart';

/// Lifecycle status of a pooled order group.
enum GroupStatus { hostNeeded, open, ordered, closed }

/// Why a group closed (state-machines §3). The server deletes a group when it
/// closes, and an [GroupStatus.ordered] group only ever closes as
/// [completed].
enum GroupCloseReason { completed, hostLeft, notEnoughMembers, adminClosed }

/// Role of a member inside a group.
enum GroupMemberRole { host, joiner }

/// Settlement status for a joiner's share.
enum MemberPaymentStatus {
  notApplicable,
  pending,
  sent,
  confirmed,
  cashProposed,
  cashAgreed,
}

/// Payment method chosen by a joiner.
enum GroupPaymentMethod { upi, cash }

/// A single item entered by a group member.
@freezed
abstract class GroupItem with _$GroupItem {
  /// Creates a [GroupItem].
  const factory GroupItem({
    required String name,
    required int quantity,
    int? amountInr,
  }) = _GroupItem;
}

/// Payment state for a group member.
@freezed
abstract class MemberPayment with _$MemberPayment {
  /// Creates a [MemberPayment].
  const factory MemberPayment({
    required MemberPaymentStatus status,
    GroupPaymentMethod? method,
  }) = _MemberPayment;

  const MemberPayment._();

  /// Whether this payment is settled (`confirmed` or `cashAgreed`).
  bool get isSettled =>
      status == MemberPaymentStatus.confirmed ||
      status == MemberPaymentStatus.cashAgreed;
}

/// Public handover meeting point for a group.
@freezed
abstract class MeetingPoint with _$MeetingPoint {
  /// Creates a [MeetingPoint].
  const factory MeetingPoint({required String label, String? note}) =
      _MeetingPoint;
}

/// A member of a pooled order group.
@freezed
abstract class GroupMember with _$GroupMember {
  /// Creates a [GroupMember].
  const factory GroupMember({
    required String userId,
    required String firstName,
    required int ratingUp,
    required int ratingDown,
    required GroupMemberRole role,
    required bool active,
    required List<GroupItem> items,
    required int shareInr,
    required int cartValueInr,
    required int gapInr,
    required MemberPayment payment,
    required bool itemUnavailable,
    AvatarColorId? avatar,
    DateTime? receivedAt,
  }) = _GroupMember;
}

/// Full snapshot of a pooled order group.
@freezed
abstract class Group with _$Group {
  /// Creates a [Group].
  const factory Group({
    required String id,
    required int version,
    required DeliveryPlatform platform,
    required GroupStatus status,
    required List<GroupMember> members,
    required int cartValueInr,
    required int remainingGapInr,
    String? hostId,
    String? hostUpiId,
    MeetingPoint? meetingPoint,
    int? freeDeliveryThresholdInr,
    int? totalInr,
    DateTime? hostNeededSince,
    DateTime? orderPlacedAt,
  }) = _Group;

  const Group._();

  /// Returns the member matching [userId], or `null` if not present.
  ///
  /// Someone who left and rejoined has two entries; the active one wins.
  GroupMember? me(String userId) {
    GroupMember? inactive;
    for (final member in members) {
      if (member.userId != userId) continue;
      if (member.active) return member;
      inactive = member;
    }
    return inactive;
  }

  /// Whether [userId] is the current host of this group.
  bool isHost(String userId) => hostId == userId;

  /// All currently active members in this group.
  List<GroupMember> get activeMembers => [
    for (final member in members)
      if (member.active) member,
  ];

  /// Whether every active joiner has a settled payment (`confirmed` or
  /// `cashAgreed`).
  bool get allSettled => activeMembers
      .where((member) => member.role == GroupMemberRole.joiner)
      .every((member) => member.payment.isSettled);

  /// Whether every active member has marked their items as received.
  bool get everyoneReceived =>
      activeMembers.isNotEmpty &&
      activeMembers.every((member) => member.receivedAt != null);
}
