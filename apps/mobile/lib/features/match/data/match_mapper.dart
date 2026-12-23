import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps [api.GroupMember] to domain [MatchMember].
extension ApiGroupMemberToMatchMapper on api.GroupMember {
  MatchMember toMatchMember() {
    // The match screen shows what each member brought: their cart at join
    // (ADR 0034).
    final amount = cartValueInr.value;
    final active = switch (state) {
      api.MemberStateKnown(:final value) =>
        value == api.MemberStateValue.active,
      api.MemberStateUnknown() => false,
    };
    return MatchMember(
      userId: user.id.value,
      firstName: user.name,
      ratingUp: user.ratingUp,
      ratingDown: user.ratingDown,
      shareInr: amount,
      isActive: active,
      avatarColor: user.avatar.toDomainColor(),
      verifiedCircleName: user.verifiedCircleName,
    );
  }
}

/// Maps [api.Group] to domain [MatchGroup].
extension ApiGroupToMatchMapper on api.Group {
  MatchGroup toMatchGroup() => MatchGroup(
    id: id.value,
    platform: platform.toDomain(),
    members: [for (final m in members) m.toMatchMember()],
  );
}
