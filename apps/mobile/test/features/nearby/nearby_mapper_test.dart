import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/nearby/data/nearby_mapper.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

void main() {
  final postedAt = DateTime.utc(2026, 12, 14, 10, 5);
  final expiresAt = DateTime.utc(2026, 12, 14, 10, 35);

  group('ApiNearbyPersonMapper', () {
    test('maps person entry and preserves server distanceM', () {
      final dto = api.NearbyPerson(
        kind: api.NearbyPersonKind.person,
        intentId: const api.ObjectId('507f1f77bcf86cd799439011'),
        user: const api.PublicUser(
          id: api.ObjectId('507f1f77bcf86cd799439099'),
          name: 'Aarav',
          avatar: api.Avatar(type: api.AvatarType.initial, value: 'teal'),
          ratingUp: 12,
          ratingDown: 1,
          verifiedCircleName: null,
        ),
        platform: api.Platform.blinkit,
        cartValueInr: 150,
        freeDeliveryGapInr: 49,
        closesMyGap: true,
        distanceM: 35,
        landmark: 'Gate 2',
        circleName: null,
        groupId: null,
        memberCount: null,
        memberFirstNames: const [],
        hasHost: false,
        postedAt: postedAt,
        expiresAt: expiresAt,
      );

      expect(
        dto.toDomain(),
        NearbyPerson(
          kind: NearbyEntryKind.person,
          intentId: '507f1f77bcf86cd799439011',
          userId: '507f1f77bcf86cd799439099',
          firstName: 'Aarav',
          avatarColor: AvatarColorId.teal,
          platform: DeliveryPlatform.blinkit,
          cartValueInr: 150,
          freeDeliveryGapInr: 49,
          closesMyGap: true,
          distanceM: 35,
          landmark: 'Gate 2',
          ratingUp: 12,
          ratingDown: 1,
          createdAt: postedAt,
          expiresAt: expiresAt,
        ),
      );
    });

    test('maps group entry with null user and group fields', () {
      final dto = api.NearbyPerson(
        kind: api.NearbyPersonKind.group,
        intentId: const api.ObjectId('507f1f77bcf86cd799439013'),
        user: null,
        platform: api.Platform.blinkit,
        cartValueInr: 110,
        freeDeliveryGapInr: 89,
        closesMyGap: true,
        distanceM: 25,
        landmark: null,
        circleName: null,
        groupId: const api.ObjectId('507f1f77bcf86cd799439055'),
        memberCount: 3,
        memberFirstNames: const ['Riya', 'Kunal', 'Neha'],
        hasHost: false,
        postedAt: postedAt,
        expiresAt: expiresAt,
      );

      expect(
        dto.toDomain(),
        NearbyPerson(
          kind: NearbyEntryKind.group,
          intentId: '507f1f77bcf86cd799439013',
          platform: DeliveryPlatform.blinkit,
          cartValueInr: 110,
          freeDeliveryGapInr: 89,
          closesMyGap: true,
          distanceM: 25,
          groupId: '507f1f77bcf86cd799439055',
          memberCount: 3,
          memberFirstNames: const ['Riya', 'Kunal', 'Neha'],
          createdAt: postedAt,
          expiresAt: expiresAt,
        ),
      );
    });

    test('maps null optionals and unsupported avatar to null', () {
      final dto = api.NearbyPerson(
        kind: api.NearbyPersonKind.person,
        intentId: const api.ObjectId('507f1f77bcf86cd799439012'),
        user: const api.PublicUser(
          id: api.ObjectId('507f1f77bcf86cd799439098'),
          name: 'Priya',
          avatar: api.Avatar(type: api.AvatarType.preset, value: 'fox'),
          ratingUp: 0,
          ratingDown: 0,
          verifiedCircleName: null,
        ),
        platform: api.Platform.zepto,
        cartValueInr: 80,
        freeDeliveryGapInr: 0,
        closesMyGap: false,
        distanceM: 120,
        landmark: null,
        circleName: 'Kaveri Hostel',
        groupId: null,
        memberCount: null,
        memberFirstNames: const [],
        hasHost: false,
        postedAt: postedAt,
        expiresAt: expiresAt,
      );

      final result = dto.toDomain();
      expect(result.photoUrl, isNull);
      expect(result.avatarColor, isNull);
      expect(result.cartValueInr, 80);
      expect(result.freeDeliveryGapInr, 0);
      expect(result.closesMyGap, isFalse);
      expect(result.landmark, isNull);
      expect(result.circleName, 'Kaveri Hostel');
      expect(result.distanceM, 120);
    });

    test('throws FormatException on unknown kind or platform', () {
      final unknownKind = api.NearbyPerson(
        kind: const api.NearbyPersonKindUnknown('unknown'),
        intentId: const api.ObjectId('507f1f77bcf86cd799439012'),
        user: null,
        platform: api.Platform.zepto,
        cartValueInr: 80,
        freeDeliveryGapInr: 20,
        closesMyGap: false,
        distanceM: 120,
        landmark: null,
        circleName: null,
        groupId: null,
        memberCount: null,
        memberFirstNames: const [],
        hasHost: false,
        postedAt: postedAt,
        expiresAt: expiresAt,
      );
      final unknownPlatform = api.NearbyPerson(
        kind: api.NearbyPersonKind.person,
        intentId: const api.ObjectId('507f1f77bcf86cd799439012'),
        user: null,
        platform: const api.PlatformUnknown('future'),
        cartValueInr: 80,
        freeDeliveryGapInr: 20,
        closesMyGap: false,
        distanceM: 120,
        landmark: null,
        circleName: null,
        groupId: null,
        memberCount: null,
        memberFirstNames: const [],
        hasHost: false,
        postedAt: postedAt,
        expiresAt: expiresAt,
      );

      expect(unknownKind.toDomain, throwsFormatException);
      expect(unknownPlatform.toDomain, throwsFormatException);
    });
  });
}
