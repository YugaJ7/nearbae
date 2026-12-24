import 'package:nearbae_api_client/nearbae_api_client.dart';

export 'package:nearbae_api_client/nearbae_api_client.dart'
    show
        IntentStatus,
        IntentStatusKnown,
        IntentStatusUnknown,
        IntentStatusValue,
        NearbyPerson,
        RtCounterpart,
        RtEnvelopeV,
        RtEnvelopeVKnown,
        RtEnvelopeVUnknown,
        RtEnvelopeVValue,
        RtEventName,
        RtEventNameKnown,
        RtEventNameUnknown,
        RtEventNameValue,
        RtGroupChangeKind,
        RtGroupChangeKindKnown,
        RtGroupChangeKindUnknown,
        RtGroupChangeKindValue,
        RtGroupUpdated,
        RtGroupUpdatedChange,
        RtGroupUpdatedEvent,
        RtIntentUpdated,
        RtIntentUpdatedEvent,
        RtIntentUpdatedOp,
        RtIntentUpdatedOpKnown,
        RtIntentUpdatedOpUnknown,
        RtIntentUpdatedOpValue,
        RtMessageCreated,
        RtMessageCreatedEvent,
        RtNearbyChanged,
        RtNearbyChangedEvent,
        RtNearbyOp,
        RtNearbyOpKnown,
        RtNearbyOpUnknown,
        RtNearbyOpValue,
        RtNotificationCreated,
        RtNotificationCreatedEvent,
        RtRequestIncoming,
        RtRequestIncomingEvent,
        RtRequestUpdated,
        RtRequestUpdatedEvent,
        RtRequestUpdatedStatus,
        RtRequestUpdatedStatusKnown,
        RtRequestUpdatedStatusUnknown,
        RtRequestUpdatedStatusValue,
        RtSessionRevoked,
        RtSessionRevokedEvent,
        RtSessionRevokedReason,
        RtSessionRevokedReasonKnown,
        RtSessionRevokedReasonUnknown,
        RtSessionRevokedReasonValue;

/// Connection state of the realtime Socket.IO client.
enum RealtimeConnectionState {
  /// Socket is not connected.
  disconnected,

  /// Socket is establishing or re-establishing a connection.
  connecting,

  /// Socket is connected to the `/v1` namespace.
  connected,
}

/// Typed `nearby.changed` event (envelope + payload).
typedef NearbyChangedEvent = RtNearbyChangedEvent;

/// Typed `intent.updated` event (envelope + payload).
typedef IntentUpdatedEvent = RtIntentUpdatedEvent;

/// Typed `session.revoked` event (envelope + payload).
typedef SessionRevokedEvent = RtSessionRevokedEvent;

/// Typed `request.incoming` event (envelope + payload).
typedef RequestIncomingEvent = RtRequestIncomingEvent;

/// Typed `request.updated` event (envelope + payload).
typedef RequestUpdatedEvent = RtRequestUpdatedEvent;

/// Typed `group.updated` event (envelope + payload).
typedef GroupUpdatedEvent = RtGroupUpdatedEvent;

/// Typed `message.created` event (envelope + payload).
typedef MessageCreatedEvent = RtMessageCreatedEvent;

/// Payload of a `notification.created` event (the inbox mirror of a push).
typedef NotificationCreatedEvent = RtNotificationCreatedEvent;
