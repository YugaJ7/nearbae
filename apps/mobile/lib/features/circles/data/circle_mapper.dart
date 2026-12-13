import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps an API [api.Circle] model to domain [Circle].
extension ApiCircleMapper on api.Circle {
  Circle toDomain() => Circle(
    id: id.value,
    name: name,
    type: type.toDomain(),
    city: city,
    landmark: landmark,
    womenOnly: womenOnly,
    memberCount: memberCount,
    approxDistanceM: approxDistanceM,
    joinByEmail: joinByEmail ?? false,
    isMember: isMember,
  );
}

/// Maps an API [api.CircleDetail] model to domain [MyCircle].
extension ApiCircleDetailMapper on api.CircleDetail {
  MyCircle toDomain() => MyCircle(
    circle: Circle(
      id: id.value,
      name: name,
      type: type.toDomain(),
      city: city,
      landmark: landmark,
      womenOnly: womenOnly,
      memberCount: memberCount,
      approxDistanceM: approxDistanceM,
      joinByEmail: joinByEmail ?? false,
      isMember: isMember,
    ),
    role: myRole.toDomain(),
    verifiedBy: verifiedBy.toDomain(),
    inviteCode: inviteCode?.value,
  );
}

/// Maps an API [api.InviteLink] model to domain [InviteLink].
extension ApiInviteLinkMapper on api.InviteLink {
  InviteLink toDomain() => InviteLink(code: code.value, url: url);
}

/// Maps an API [api.CircleType] to domain [CircleType].
extension ApiCircleTypeMapper on api.CircleType {
  CircleType toDomain() => switch (this) {
    api.CircleTypeKnown(:final value) => switch (value) {
      api.CircleTypeValue.hostel => CircleType.hostel,
      api.CircleTypeValue.pg => CircleType.pg,
      api.CircleTypeValue.society => CircleType.society,
      api.CircleTypeValue.flat => CircleType.flat,
      api.CircleTypeValue.office => CircleType.office,
    },
    api.CircleTypeUnknown() => throw FormatException(
      'Unknown circle type: ${toJson()}',
    ),
  };
}

/// Maps a domain [CircleType] to API [api.CircleType].
extension CircleTypeApiMapper on CircleType {
  api.CircleType toApi() => switch (this) {
    CircleType.hostel => api.CircleType.hostel,
    CircleType.pg => api.CircleType.pg,
    CircleType.society => api.CircleType.society,
    CircleType.flat => api.CircleType.flat,
    CircleType.office => api.CircleType.office,
  };
}

/// Maps an API [api.MembershipRole] to domain [CircleRole].
extension ApiMembershipRoleMapper on api.MembershipRole {
  CircleRole toDomain() => switch (this) {
    api.MembershipRoleKnown(:final value) => switch (value) {
      api.MembershipRoleValue.member => CircleRole.member,
      api.MembershipRoleValue.admin => CircleRole.admin,
    },
    api.MembershipRoleUnknown() => throw FormatException(
      'Unknown membership role: ${toJson()}',
    ),
  };
}

/// Maps an API [api.VerifiedBy] to domain [CircleVerifiedBy].
extension ApiVerifiedByMapper on api.VerifiedBy {
  CircleVerifiedBy toDomain() => switch (this) {
    api.VerifiedByKnown(:final value) => switch (value) {
      api.VerifiedByValue.code => CircleVerifiedBy.code,
      api.VerifiedByValue.email => CircleVerifiedBy.email,
      api.VerifiedByValue.admin => CircleVerifiedBy.admin,
    },
    api.VerifiedByUnknown() => throw FormatException(
      'Unknown verifiedBy value: ${toJson()}',
    ),
  };
}

/// Maps a domain [GeoPoint] to API [api.GeoPointInput], rounded to 4 decimals.
extension GeoPointApiMapper on GeoPoint {
  api.GeoPointInput toApi() {
    final rounded = GeoPoint.rounded(lat, lng);
    return api.GeoPointInput(lat: rounded.lat, lng: rounded.lng);
  }
}

/// Maps a domain [NewCircle] draft to API [api.CircleCreateRequest].
extension NewCircleApiMapper on NewCircle {
  api.CircleCreateRequest toApi() => api.CircleCreateRequest(
    name: name,
    type: type.toApi(),
    city: city,
    landmark: landmark,
    womenOnly: womenOnly,
    location: point.toApi(),
  );
}
