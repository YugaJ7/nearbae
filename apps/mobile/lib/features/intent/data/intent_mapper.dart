import 'package:nearbae/features/circles/data/circle_mapper.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps an API [api.Intent] model to domain [LiveIntent].
extension ApiIntentMapper on api.Intent {
  LiveIntent toDomain() => LiveIntent(
    id: id.value,
    groupId: groupId?.value,
    mode: mode.toDomain(),
    platform: platform.toDomain(),
    itemName: itemName,
    amountInr: amountInr.value,
    cartValueInr: cartValueInr,
    freeDeliveryThresholdInr: freeDeliveryThresholdInr,
    deliveryFeeInr: deliveryFeeInr,
    radiusM: radiusM.toDomain(),
    landmark: landmark,
    status: status.toDomain(),
    renewCount: renewCount,
    expiresAt: expiresAt,
    createdAt: createdAt,
  );
}

/// Maps an API [api.IntentMode] to domain [IntentMode].
extension ApiIntentModeMapper on api.IntentMode {
  IntentMode toDomain() => switch (this) {
    api.IntentModeKnown(:final value) => switch (value) {
      api.IntentModeValue.needItem => IntentMode.needItem,
      api.IntentModeValue.ordering => IntentMode.ordering,
    },
    api.IntentModeUnknown() => throw FormatException(
      'Unknown intent mode: ${toJson()}',
    ),
  };
}

/// Maps a domain [IntentMode] to API [api.IntentMode].
extension IntentModeApiMapper on IntentMode {
  api.IntentMode toApi() => switch (this) {
    IntentMode.needItem => api.IntentMode.needItem,
    IntentMode.ordering => api.IntentMode.ordering,
  };
}

/// Maps an API [api.Platform] to domain [DeliveryPlatform].
extension ApiPlatformMapper on api.Platform {
  DeliveryPlatform toDomain() => switch (this) {
    api.PlatformKnown(:final value) => switch (value) {
      api.PlatformValue.blinkit => DeliveryPlatform.blinkit,
      api.PlatformValue.zepto => DeliveryPlatform.zepto,
      api.PlatformValue.swiggyInstamart => DeliveryPlatform.swiggyInstamart,
      api.PlatformValue.flipkartMinutes => DeliveryPlatform.flipkartMinutes,
      api.PlatformValue.bigbasket => DeliveryPlatform.bigbasket,
      api.PlatformValue.amazonNow => DeliveryPlatform.amazonNow,
    },
    api.PlatformUnknown() => throw FormatException(
      'Unknown platform: ${toJson()}',
    ),
  };
}

/// Maps a domain [DeliveryPlatform] to API [api.Platform].
extension DeliveryPlatformApiMapper on DeliveryPlatform {
  api.Platform toApi() => switch (this) {
    DeliveryPlatform.blinkit => api.Platform.blinkit,
    DeliveryPlatform.zepto => api.Platform.zepto,
    DeliveryPlatform.swiggyInstamart => api.Platform.swiggyInstamart,
    DeliveryPlatform.flipkartMinutes => api.Platform.flipkartMinutes,
    DeliveryPlatform.bigbasket => api.Platform.bigbasket,
    DeliveryPlatform.amazonNow => api.Platform.amazonNow,
  };
}

/// Maps an API [api.IntentStatus] to domain [IntentStatus].
extension ApiIntentStatusMapper on api.IntentStatus {
  IntentStatus toDomain() => switch (this) {
    api.IntentStatusKnown(:final value) => switch (value) {
      api.IntentStatusValue.active => IntentStatus.active,
      api.IntentStatusValue.matched => IntentStatus.matched,
      api.IntentStatusValue.cancelled => IntentStatus.cancelled,
      api.IntentStatusValue.expired => IntentStatus.expired,
    },
    api.IntentStatusUnknown() => throw FormatException(
      'Unknown intent status: ${toJson()}',
    ),
  };
}

/// Maps an API [api.RadiusM] to domain [RadiusM].
extension ApiRadiusMMapper on api.RadiusM {
  RadiusM toDomain() => switch (this) {
    api.RadiusMKnown(:final value) => switch (value) {
      api.RadiusMValue.field50 => RadiusM.m50,
      api.RadiusMValue.field100 => RadiusM.m100,
      api.RadiusMValue.field200 => RadiusM.m200,
      api.RadiusMValue.field500 => RadiusM.m500,
    },
    api.RadiusMUnknown() => throw FormatException(
      'Unknown radiusM: ${toJson()}',
    ),
  };
}

/// Maps a domain [RadiusM] to API [api.RadiusM].
extension RadiusMApiMapper on RadiusM {
  api.RadiusM toApi() => switch (this) {
    RadiusM.m50 => api.RadiusM.field50,
    RadiusM.m100 => api.RadiusM.field100,
    RadiusM.m200 => api.RadiusM.field200,
    RadiusM.m500 => api.RadiusM.field500,
  };
}

/// Maps a domain [IntentDraft] to API [api.IntentCreateRequest].
extension IntentDraftCreateMapper on IntentDraft {
  api.IntentCreateRequest toCreateApi() => api.IntentCreateRequest(
    mode: mode.toApi(),
    platform: platform.toApi(),
    itemName: itemName,
    amountInr: amountInr,
    cartValueInr: cartValueInr,
    freeDeliveryThresholdInr: freeDeliveryThresholdInr,
    deliveryFeeInr: deliveryFeeInr,
    radiusM: radiusM.toApi(),
    location: location.toApi(),
    landmark: landmark,
  );

  /// Maps a domain [IntentDraft] to API [api.IntentUpdateRequest].
  ///
  /// Includes [location] only when [moveLocation] is `true`.
  api.IntentUpdateRequest toUpdateApi({bool moveLocation = false}) =>
      api.IntentUpdateRequest(
        platform: platform.toApi(),
        itemName: itemName,
        amountInr: amountInr,
        cartValueInr: cartValueInr,
        freeDeliveryThresholdInr: freeDeliveryThresholdInr,
        deliveryFeeInr: deliveryFeeInr,
        radiusM: radiusM.toApi(),
        location: moveLocation ? location.toApi() : null,
        landmark: landmark,
      );
}
