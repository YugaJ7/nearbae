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
    test('maps all fields and preserves server distanceM', () {
      final dto = api.NearbyPerson(
        intentId: const api.ObjectId('507f1f77bcf86cd799439011'),
        user: const api.PublicUser(
          id: api.ObjectId('507f1f77bcf86cd799439099'),
          name: 'Aarav',
          avatar: api.Avatar(type: api.AvatarType.initial, value: 'teal'),
          ratingUp: 12,
          ratingDown: 1,
          verifiedCircleName: null,
        ),
        mode: api.IntentMode.ordering,
        platform: api.Platform.blinkit,
        samePlatform: true,
        itemName: 'Bread',
        amountInr: const api.Inr(45),
        cartValueInr: 150,
        freeDeliveryGapInr: 49,
        distanceM: 35,
        landmark: 'Gate 2',
        circleName: null,
        postedAt: postedAt,
        expiresAt: expiresAt,
      );

      expect(
        dto.toDomain(),
        NearbyPerson(
          intentId: '507f1f77bcf86cd799439011',
          userId: '507f1f77bcf86cd799439099',
          firstName: 'Aarav',
          avatarColor: AvatarColorId.teal,
          mode: IntentMode.ordering,
          platform: DeliveryPlatform.blinkit,
          samePlatform: true,
          itemName: 'Bread',
          amountInr: 45,
          cartValueInr: 150,
          freeDeliveryGapInr: 49,
          distanceM: 35,
          landmark: 'Gate 2',
          ratingUp: 12,
          ratingDown: 1,
          createdAt: postedAt,
          expiresAt: expiresAt,
        ),
      );
    });

    test('maps null optionals and unsupported avatar to null', () {
      final dto = api.NearbyPerson(
        intentId: const api.ObjectId('507f1f77bcf86cd799439012'),
        user: const api.PublicUser(
          id: api.ObjectId('507f1f77bcf86cd799439098'),
          name: 'Priya',
          avatar: api.Avatar(type: api.AvatarType.preset, value: 'fox'),
          ratingUp: 0,
          ratingDown: 0,
          verifiedCircleName: null,
        ),
        mode: api.IntentMode.needItem,
        platform: api.Platform.zepto,
        samePlatform: false,
        itemName: 'Curd',
        amountInr: const api.Inr(30),
        cartValueInr: null,
        freeDeliveryGapInr: null,
        distanceM: 120,
        landmark: null,
        circleName: 'Kaveri Hostel',
        postedAt: postedAt,
        expiresAt: expiresAt,
      );

      final result = dto.toDomain();
      expect(result.photoUrl, isNull);
      expect(result.avatarColor, isNull);
      expect(result.cartValueInr, isNull);
      expect(result.freeDeliveryGapInr, isNull);
      expect(result.landmark, isNull);
      expect(result.circleName, 'Kaveri Hostel');
      expect(result.distanceM, 120);
    });

    test('throws FormatException on unknown mode or platform', () {
      final dto = api.NearbyPerson(
        intentId: const api.ObjectId('507f1f77bcf86cd799439012'),
        user: const api.PublicUser(
          id: api.ObjectId('507f1f77bcf86cd799439098'),
          name: 'Priya',
          avatar: api.Avatar(type: api.AvatarType.initial, value: 'blue'),
          ratingUp: 0,
          ratingDown: 0,
          verifiedCircleName: null,
        ),
        mode: const api.IntentModeUnknown('unknown'),
        platform: api.Platform.zepto,
        samePlatform: false,
        itemName: 'Curd',
        amountInr: const api.Inr(30),
        cartValueInr: null,
        freeDeliveryGapInr: null,
        distanceM: 120,
        landmark: null,
        circleName: null,
        postedAt: postedAt,
        expiresAt: expiresAt,
      );

      expect(dto.toDomain, throwsFormatException);
    });
  });
}
