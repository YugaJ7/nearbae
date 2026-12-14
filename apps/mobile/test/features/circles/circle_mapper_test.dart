import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/circles/data/circle_mapper.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

void main() {
  group('ApiCircleMapper', () {
    test('maps all fields', () {
      const dto = api.Circle(
        id: api.ObjectId('507f1f77bcf86cd799439011'),
        name: 'Kaveri Hostel',
        type: api.CircleType.hostel,
        city: 'Delhi',
        landmark: 'North Campus',
        womenOnly: true,
        memberCount: 42,
        approxDistanceM: 150,
        joinByEmail: true,
        isMember: false,
      );

      expect(
        dto.toDomain(),
        const Circle(
          id: '507f1f77bcf86cd799439011',
          name: 'Kaveri Hostel',
          type: CircleType.hostel,
          city: 'Delhi',
          landmark: 'North Campus',
          womenOnly: true,
          memberCount: 42,
          approxDistanceM: 150,
          joinByEmail: true,
          isMember: false,
        ),
      );
    });

    test('defaults null joinByEmail to false', () {
      const dto = api.Circle(
        id: api.ObjectId('507f1f77bcf86cd799439012'),
        name: 'Oak PG',
        type: api.CircleType.pg,
        city: 'Bengaluru',
        womenOnly: false,
        memberCount: 5,
        isMember: true,
      );

      final result = dto.toDomain();
      expect(result.joinByEmail, isFalse);
      expect(result.landmark, isNull);
      expect(result.approxDistanceM, isNull);
    });
  });

  group('ApiCircleDetailMapper', () {
    test('maps member detail with inviteCode', () {
      const dto = api.CircleDetail(
        id: api.ObjectId('507f1f77bcf86cd799439013'),
        name: 'Sunrise Society',
        type: api.CircleType.society,
        city: 'Pune',
        womenOnly: false,
        memberCount: 120,
        isMember: true,
        myRole: api.MembershipRole.admin,
        verifiedBy: api.VerifiedBy.admin,
        inviteCode: api.InviteCodeValue('ABCD2345'),
      );

      final result = dto.toDomain();
      expect(result.role, CircleRole.admin);
      expect(result.verifiedBy, CircleVerifiedBy.admin);
      expect(result.inviteCode, 'ABCD2345');
      expect(result.circle.name, 'Sunrise Society');
    });

    test('maps member detail without inviteCode', () {
      const dto = api.CircleDetail(
        id: api.ObjectId('507f1f77bcf86cd799439014'),
        name: 'Tech Office',
        type: api.CircleType.office,
        city: 'Hyderabad',
        womenOnly: false,
        memberCount: 300,
        isMember: true,
        myRole: api.MembershipRole.member,
        verifiedBy: api.VerifiedBy.email,
      );

      final result = dto.toDomain();
      expect(result.role, CircleRole.member);
      expect(result.verifiedBy, CircleVerifiedBy.email);
      expect(result.inviteCode, isNull);
    });
  });

  group('ApiInviteLinkMapper', () {
    test('maps code and url', () {
      const dto = api.InviteLink(
        code: api.InviteCodeValue('ZXCV6789'),
        url: 'https://nearbae-in.web.app/join/ZXCV6789',
      );
      expect(
        dto.toDomain(),
        const InviteLink(
          code: 'ZXCV6789',
          url: 'https://nearbae-in.web.app/join/ZXCV6789',
        ),
      );
    });
  });

  group('enum mappers', () {
    test('CircleType round-trips every value', () {
      for (final type in CircleType.values) {
        expect(type.toApi().toDomain(), type);
      }
    });

    test('unknown CircleType throws FormatException', () {
      expect(
        () => const api.CircleTypeUnknown('villa').toDomain(),
        throwsFormatException,
      );
    });

    test('MembershipRole maps all known values and rejects unknown', () {
      expect(api.MembershipRole.member.toDomain(), CircleRole.member);
      expect(api.MembershipRole.admin.toDomain(), CircleRole.admin);
      expect(
        () => const api.MembershipRoleUnknown('owner').toDomain(),
        throwsFormatException,
      );
    });

    test('VerifiedBy maps all known values and rejects unknown', () {
      expect(api.VerifiedBy.code.toDomain(), CircleVerifiedBy.code);
      expect(api.VerifiedBy.email.toDomain(), CircleVerifiedBy.email);
      expect(api.VerifiedBy.admin.toDomain(), CircleVerifiedBy.admin);
      expect(
        () => const api.VerifiedByUnknown('magic').toDomain(),
        throwsFormatException,
      );
    });
  });

  group('write mappers', () {
    test('NewCircle.toApi rounds point to 4 decimal places', () {
      const draft = NewCircle(
        name: 'Flat 4B',
        type: CircleType.flat,
        city: 'Noida',
        landmark: 'Sector 62',
        womenOnly: false,
        point: GeoPoint(lat: 28.627949, lng: 77.364961),
      );

      final request = draft.toApi();
      expect(request.name, 'Flat 4B');
      expect(request.type, api.CircleType.flat);
      expect(request.city, 'Noida');
      expect(request.landmark, 'Sector 62');
      expect(request.womenOnly, isFalse);
      expect(request.location.lat, 28.6279);
      expect(request.location.lng, 77.365);
    });
  });
}
