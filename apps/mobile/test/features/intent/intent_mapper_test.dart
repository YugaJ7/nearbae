import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

void main() {
  final createdAt = DateTime.utc(2026, 12, 14, 10);
  final expiresAt = DateTime.utc(2026, 12, 14, 10, 30);

  group('ApiIntentMapper', () {
    test('maps all fields', () {
      final dto = api.Intent(
        id: const api.ObjectId('507f1f77bcf86cd799439011'),
        groupId: const api.ObjectId('507f1f77bcf86cd799439022'),
        mode: api.IntentMode.ordering,
        platform: api.Platform.blinkit,
        itemName: 'Amul milk 500 ml',
        amountInr: const api.Inr(34),
        cartValueInr: 140,
        freeDeliveryThresholdInr: 199,
        deliveryFeeInr: 25,
        radiusM: api.RadiusM.field100,
        landmark: 'Block C lobby',
        status: api.IntentStatus.active,
        renewCount: 1,
        expiresAt: expiresAt,
        createdAt: createdAt,
      );

      expect(
        dto.toDomain(),
        LiveIntent(
          id: '507f1f77bcf86cd799439011',
          groupId: '507f1f77bcf86cd799439022',
          mode: IntentMode.ordering,
          platform: DeliveryPlatform.blinkit,
          itemName: 'Amul milk 500 ml',
          amountInr: 34,
          cartValueInr: 140,
          freeDeliveryThresholdInr: 199,
          deliveryFeeInr: 25,
          radiusM: RadiusM.m100,
          landmark: 'Block C lobby',
          status: IntentStatus.active,
          renewCount: 1,
          expiresAt: expiresAt,
          createdAt: createdAt,
        ),
      );
    });

    test('preserves null optional fields', () {
      final dto = api.Intent(
        id: const api.ObjectId('507f1f77bcf86cd799439011'),
        mode: api.IntentMode.needItem,
        platform: api.Platform.zepto,
        itemName: 'Eggs',
        amountInr: const api.Inr(80),
        radiusM: api.RadiusM.field50,
        status: api.IntentStatus.active,
        renewCount: 0,
        expiresAt: expiresAt,
        createdAt: createdAt,
      );

      final result = dto.toDomain();
      expect(result.groupId, isNull);
      expect(result.cartValueInr, isNull);
      expect(result.freeDeliveryThresholdInr, isNull);
      expect(result.deliveryFeeInr, isNull);
      expect(result.landmark, isNull);
    });
  });

  group('enum mappers', () {
    test('IntentMode round-trips every value', () {
      for (final mode in IntentMode.values) {
        expect(mode.toApi().toDomain(), mode);
      }
    });

    test('unknown IntentMode throws FormatException', () {
      expect(
        () => const api.IntentModeUnknown('browsing').toDomain(),
        throwsFormatException,
      );
    });

    test('DeliveryPlatform round-trips every value', () {
      for (final platform in DeliveryPlatform.values) {
        expect(platform.toApi().toDomain(), platform);
      }
    });

    test('unknown Platform throws FormatException', () {
      expect(
        () => const api.PlatformUnknown('dunzo').toDomain(),
        throwsFormatException,
      );
    });

    test('IntentStatus maps all known values and rejects unknown', () {
      expect(api.IntentStatus.active.toDomain(), IntentStatus.active);
      expect(api.IntentStatus.matched.toDomain(), IntentStatus.matched);
      expect(api.IntentStatus.cancelled.toDomain(), IntentStatus.cancelled);
      expect(api.IntentStatus.expired.toDomain(), IntentStatus.expired);
      expect(
        () => const api.IntentStatusUnknown('paused').toDomain(),
        throwsFormatException,
      );
    });

    test('RadiusM round-trips every value', () {
      for (final radius in RadiusM.values) {
        expect(radius.toApi().toDomain(), radius);
      }
    });

    test('unknown RadiusM throws FormatException', () {
      expect(
        () => const api.RadiusMUnknown(1000).toDomain(),
        throwsFormatException,
      );
    });
  });

  group('write mappers', () {
    const draft = IntentDraft(
      mode: IntentMode.ordering,
      platform: DeliveryPlatform.swiggyInstamart,
      itemName: 'Cold coffee',
      amountInr: 95,
      cartValueInr: 150,
      freeDeliveryThresholdInr: 249,
      deliveryFeeInr: 30,
      radiusM: RadiusM.m200,
      location: GeoPoint(lat: 28.633149, lng: 77.446561),
      landmark: 'Main gate',
    );

    test('IntentDraft.toCreateApi maps all fields and rounds location', () {
      final request = draft.toCreateApi();
      expect(request.mode, api.IntentMode.ordering);
      expect(request.platform, api.Platform.swiggyInstamart);
      expect(request.itemName, 'Cold coffee');
      expect(request.amountInr, 95);
      expect(request.cartValueInr, 150);
      expect(request.freeDeliveryThresholdInr, 249);
      expect(request.deliveryFeeInr, 30);
      expect(request.radiusM, api.RadiusM.field200);
      expect(request.location.lat, 28.6331);
      expect(request.location.lng, 77.4466);
      expect(request.landmark, 'Main gate');
    });

    test('IntentDraft.toUpdateApi omits location by default', () {
      final request = draft.toUpdateApi();
      expect(request.platform, api.Platform.swiggyInstamart);
      expect(request.itemName, 'Cold coffee');
      expect(request.amountInr, 95);
      expect(request.cartValueInr, 150);
      expect(request.freeDeliveryThresholdInr, 249);
      expect(request.deliveryFeeInr, 30);
      expect(request.radiusM, api.RadiusM.field200);
      expect(request.location, isNull);
      expect(request.landmark, 'Main gate');
    });

    test(
      'IntentDraft.toUpdateApi includes rounded location when moveLocation is '
      'true',
      () {
        final request = draft.toUpdateApi(moveLocation: true);
        expect(request.location?.lat, 28.6331);
        expect(request.location?.lng, 77.4466);
      },
    );
  });
}
