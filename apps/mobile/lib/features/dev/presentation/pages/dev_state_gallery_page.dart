import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart'
    hide IntentStatus, NearbyPerson;
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/pages/intent_sheet.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/domain/nearby_repository.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/pages/nearby_page.dart';
import 'package:nearbae/features/nearby/presentation/widgets/nearby_state_views.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Debug/profile-only state gallery opening [NearbyPage] in every [NearbyState]
/// and [IntentSheet] in every [IntentSheetStatus] using fake data only.
class DevStateGalleryPage extends StatelessWidget {
  /// Creates a [DevStateGalleryPage].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;

    final nearbyEntries = <_GalleryEntry>[
      _GalleryEntry(
        label: 'Initial',
        onTap: () => _openNearby(context, mode: _NearbyPreviewMode.initial),
      ),
      _GalleryEntry(
        label: 'Loading (50 m)',
        onTap: () => _openNearby(context, mode: _NearbyPreviewMode.loading),
      ),
      _GalleryEntry(
        label: 'Scanning (50 m)',
        onTap: () => _openNearby(context, mode: _NearbyPreviewMode.scanning),
      ),
      _GalleryEntry(
        label: 'Scanning (100 m)',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.scanning,
          radius: RadiusM.m100,
        ),
      ),
      _GalleryEntry(
        label: 'Scanning (200 m)',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.scanning,
          radius: RadiusM.m200,
        ),
      ),
      _GalleryEntry(
        label: 'Scanning (500 m)',
        onTap: () => _openScanning500(context),
      ),
      _GalleryEntry(
        label: 'Nobody nearby',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.scanning,
          radius: RadiusM.m500,
        ),
      ),
      _GalleryEntry(
        label: 'Loaded (6 fake people)',
        onTap: () => _openNearby(context, mode: _NearbyPreviewMode.loaded),
      ),
      _GalleryEntry(
        label: 'Intent required',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.error,
          failure: const ApiFailure(statusCode: 403, code: 'INTENT_REQUIRED'),
        ),
      ),
      _GalleryEntry(
        label: 'Offline',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.error,
          failure: const NetworkFailure(),
        ),
      ),
      _GalleryEntry(
        label: 'Server waking',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.error,
          failure: const ServerUnavailableFailure(),
        ),
      ),
      _GalleryEntry(
        label: 'Blocked: intentNotActive',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.error,
          failure: const ApiFailure(statusCode: 403, code: 'INTENT_NOT_ACTIVE'),
        ),
      ),
      _GalleryEntry(
        label: 'Blocked: alreadyInGroup',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.error,
          failure: const ApiFailure(statusCode: 409, code: 'ALREADY_IN_GROUP'),
        ),
      ),
      _GalleryEntry(
        label: 'Blocked: legalAcceptanceRequired',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.error,
          failure: const ApiFailure(
            statusCode: 403,
            code: 'LEGAL_ACCEPTANCE_REQUIRED',
          ),
        ),
      ),
      _GalleryEntry(
        label: 'Blocked: onboardingIncomplete',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.error,
          failure: const ApiFailure(
            statusCode: 403,
            code: 'ONBOARDING_INCOMPLETE',
          ),
        ),
      ),
      _GalleryEntry(
        label: 'Failure (unexpected)',
        onTap: () => _openNearby(
          context,
          mode: _NearbyPreviewMode.error,
          failure: UnknownFailure(StateError('Gallery preview error')),
        ),
      ),
    ];

    final sheetEntries = <_GalleryEntry>[
      _GalleryEntry(
        label: 'Editing',
        onTap: () => _openSheet(context, _SheetPreviewMode.editing),
      ),
      _GalleryEntry(
        label: 'Invalid',
        onTap: () => _openSheet(context, _SheetPreviewMode.invalid),
      ),
      _GalleryEntry(
        label: 'Fixing location',
        onTap: () => _openSheet(context, _SheetPreviewMode.fixingLocation),
      ),
      _GalleryEntry(
        label: 'Saved location fallback',
        onTap: () =>
            _openSheet(context, _SheetPreviewMode.savedLocationFallback),
      ),
      _GalleryEntry(
        label: 'Location failed (service off)',
        onTap: () => _openSheet(context, _SheetPreviewMode.locationServiceOff),
      ),
      _GalleryEntry(
        label: 'Location failed (denied forever)',
        onTap: () =>
            _openSheet(context, _SheetPreviewMode.locationDeniedForever),
      ),
      _GalleryEntry(
        label: 'Submitting',
        onTap: () => _openSheet(context, _SheetPreviewMode.submitting),
      ),
      _GalleryEntry(
        label: 'Submitted',
        onTap: () => _openSheet(context, _SheetPreviewMode.submitted),
      ),
      _GalleryEntry(
        label: 'Throttled (42 s)',
        onTap: () => _openSheet(context, _SheetPreviewMode.throttled),
      ),
      _GalleryEntry(
        label: 'Offline',
        onTap: () => _openSheet(context, _SheetPreviewMode.offline),
      ),
      _GalleryEntry(
        label: 'Server waking',
        onTap: () => _openSheet(context, _SheetPreviewMode.serverWaking),
      ),
      _GalleryEntry(
        label: 'Blocked (intentAlreadyActive)',
        onTap: () => _openSheet(context, _SheetPreviewMode.blocked),
      ),
      _GalleryEntry(
        label: 'Failure (unexpected)',
        onTap: () => _openSheet(context, _SheetPreviewMode.failure),
      ),
    ];

    return ScreenScaffold(
      header: Row(
        children: [
          NbIconButton(
            icon: NbIcons.arrowLeft,
            semanticLabel: l10n.common_back,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: NbSpacing.sm),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                l10n.dev_gallery_title,
                style: t.displayScreen.copyWith(color: c.textPrimary),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.dev_gallery_nearby_section,
            style: t.headingSection.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: NbSpacing.sm),
          for (final entry in nearbyEntries) ...[
            NbButton(
              label: entry.label,
              variant: NbButtonVariant.secondary,
              onPressed: entry.onTap,
            ),
            const SizedBox(height: NbSpacing.xs),
          ],
          const SizedBox(height: NbSpacing.sectionGap),
          Text(
            l10n.dev_gallery_sheet_section,
            style: t.headingSection.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: NbSpacing.sm),
          for (final entry in sheetEntries) ...[
            NbButton(
              label: entry.label,
              variant: NbButtonVariant.secondary,
              onPressed: entry.onTap,
            ),
            const SizedBox(height: NbSpacing.xs),
          ],
        ],
      ),
    );
  }

  void _openScanning500(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => ScreenScaffold(
          header: Text(
            l10n.nearby_page_title,
            style: t.displayScreen.copyWith(color: c.textPrimary),
          ),
          body: NearbyScanningView(
            radiusM: RadiusM.m500,
            onWaitInBackground: () => Navigator.of(pageContext).pop(),
          ),
        ),
      ),
    );
  }

  void _openNearby(
    BuildContext context, {
    required _NearbyPreviewMode mode,
    RadiusM radius = RadiusM.m50,
    AppFailure? failure,
  }) {
    final nearbyRepo = _FakeNearbyRepository(mode: mode, failure: failure);
    final intentRepo = _FakeIntentRepository();
    final realtime = _FakeRealtimeClient();

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => MultiBlocProvider(
          providers: [
            BlocProvider<LiveIntentCubit>(
              create: (_) =>
                  LiveIntentCubit(intentRepo, realtime)
                    ..setIntent(_fakeIntent(radiusM: radius)),
            ),
            BlocProvider<NearbyBloc>(
              create: (_) {
                final bloc = NearbyBloc(nearbyRepo, intentRepo, realtime);
                if (mode != _NearbyPreviewMode.initial) {
                  bloc.add(
                    NearbyEvent.started(
                      intentId: 'gallery-intent',
                      initialRadius: radius,
                      at: const GeoPoint(lat: 12.9716, lng: 77.5946),
                    ),
                  );
                }
                return bloc;
              },
            ),
          ],
          child: NearbyPage(
            onPersonTap: (_) => NbSnackBar.show(
              pageContext,
              pageContext.l10n.nearby_requests_phase5_stub,
            ),
            onCreateIntent: () => Navigator.of(pageContext).pop(),
            onEditIntent: (_) {},
            onPostAgain: (_) => Navigator.of(pageContext).pop(),
            onWaitInBackground: () => Navigator.of(pageContext).pop(),
          ),
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context, _SheetPreviewMode mode) async {
    final intentRepo = _FakeIntentRepository(sheetMode: mode);
    final locationService = _FakeLocationService(sheetMode: mode);
    final cubit = IntentSheetCubit(intentRepo, locationService)
      ..initForCreate(
        savedLocation: mode == _SheetPreviewMode.savedLocationFallback
            ? SavedLocation(
                point: const GeoPoint(lat: 12.9716, lng: 77.5946),
                landmark: 'Hostel C gate',
                savedAt: DateTime.utc(2026, 12, 14),
              )
            : null,
      );

    switch (mode) {
      case _SheetPreviewMode.editing:
        break;
      case _SheetPreviewMode.invalid:
        unawaited(cubit.submit());
      case _SheetPreviewMode.fixingLocation:
      case _SheetPreviewMode.savedLocationFallback:
      case _SheetPreviewMode.locationServiceOff:
      case _SheetPreviewMode.locationDeniedForever:
      case _SheetPreviewMode.submitting:
      case _SheetPreviewMode.submitted:
      case _SheetPreviewMode.throttled:
      case _SheetPreviewMode.offline:
      case _SheetPreviewMode.serverWaking:
      case _SheetPreviewMode.blocked:
      case _SheetPreviewMode.failure:
        cubit
          ..setCartValueInr(140)
          ..setFreeDeliveryGapInr(59);
        unawaited(cubit.submit());
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider<IntentSheetCubit>.value(
        value: cubit,
        child: IntentSheet(
          onClose: () => Navigator.of(sheetContext).pop(),
          onSubmitted: (_) {},
          onOpenAppSettings: () {},
          onOpenLocationSettings: () {},
        ),
      ),
    );
    await cubit.close();
  }
}

class _GalleryEntry {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;
}

enum _NearbyPreviewMode { initial, loading, scanning, loaded, error }

enum _SheetPreviewMode {
  editing,
  invalid,
  fixingLocation,
  savedLocationFallback,
  locationServiceOff,
  locationDeniedForever,
  submitting,
  submitted,
  throttled,
  offline,
  serverWaking,
  blocked,
  failure,
}

LiveIntent _fakeIntent({RadiusM radiusM = RadiusM.m50}) {
  final now = DateTime.now().toUtc();
  return LiveIntent(
    id: 'gallery-intent',
    platform: DeliveryPlatform.blinkit,
    cartValueInr: 140,
    freeDeliveryGapInr: 59,
    radiusM: radiusM,
    status: IntentStatus.active,
    renewCount: 0,
    expiresAt: now.add(const Duration(minutes: 24)),
    createdAt: now,
  );
}

List<NearbyPerson> _fakePeople() {
  final now = DateTime.now().toUtc();
  const names = [
    'Riya M.',
    'Kunal S.',
    'Aarav P.',
    'Meera K.',
    'Dev R.',
    'Sanya T.',
  ];
  return List<NearbyPerson>.generate(6, (i) {
    final platform =
        DeliveryPlatform.values[i % DeliveryPlatform.values.length];
    return NearbyPerson(
      kind: NearbyEntryKind.person,
      intentId: 'gallery-person-$i',
      userId: 'gallery-user-$i',
      firstName: names[i],
      platform: platform,
      cartValueInr: 45 + (i * 25),
      freeDeliveryGapInr: i.isEven ? 39 : 59,
      closesMyGap: i.isEven,
      distanceM: 25 + (i * 40),
      ratingUp: 4 + i,
      createdAt: now,
      expiresAt: now.add(const Duration(minutes: 25)),
    );
  });
}

class _FakeNearbyRepository implements NearbyRepository {
  new({required this.mode, this.failure});

  final _NearbyPreviewMode mode;
  final AppFailure? failure;

  @override
  Future<Result<List<NearbyPerson>, AppFailure>> list({
    required int radiusM,
    required GeoPoint at,
  }) {
    return switch (mode) {
      _NearbyPreviewMode.initial || _NearbyPreviewMode.loading =>
        Completer<Result<List<NearbyPerson>, AppFailure>>().future,
      _NearbyPreviewMode.scanning => Future.syncValue(const Ok([])),
      _NearbyPreviewMode.loaded => Future.syncValue(Ok(_fakePeople())),
      _NearbyPreviewMode.error => Future.syncValue(
        Err(failure ?? const NetworkFailure()),
      ),
    };
  }
}

class _FakeIntentRepository implements IntentRepository {
  new({this.sheetMode = _SheetPreviewMode.editing});

  final _SheetPreviewMode sheetMode;

  @override
  Future<Result<LiveIntent, AppFailure>> create(IntentDraft draft) {
    return switch (sheetMode) {
      _SheetPreviewMode.submitting =>
        Completer<Result<LiveIntent, AppFailure>>().future,
      _SheetPreviewMode.submitted => Future.syncValue(Ok(_fakeIntent())),
      _SheetPreviewMode.throttled => Future.syncValue(
        const Err(
          ApiFailure(
            statusCode: 429,
            code: 'THROTTLED',
            details: <String, Object?>{'retryAfterS': 42},
          ),
        ),
      ),
      _SheetPreviewMode.offline => Future.syncValue(
        const Err(NetworkFailure()),
      ),
      _SheetPreviewMode.serverWaking => Future.syncValue(
        const Err(ServerUnavailableFailure()),
      ),
      _SheetPreviewMode.blocked => Future.syncValue(
        const Err(ApiFailure(statusCode: 409, code: 'INTENT_ALREADY_ACTIVE')),
      ),
      _SheetPreviewMode.failure => Future.syncValue(
        Err(UnknownFailure(StateError('Gallery preview error'))),
      ),
      _ => Future.syncValue(Ok(_fakeIntent())),
    };
  }

  @override
  Future<Result<LiveIntent?, AppFailure>> current() async => Ok(_fakeIntent());

  @override
  Future<Result<LiveIntent, AppFailure>> renew(String intentId) async =>
      Ok(_fakeIntent());

  @override
  Future<Result<LiveIntent, AppFailure>> setRadius(
    String intentId,
    RadiusM radiusM,
  ) async => Ok(_fakeIntent(radiusM: radiusM));

  @override
  Future<Result<void, AppFailure>> stop(String intentId) async =>
      const Ok(null);

  @override
  Future<Result<LiveIntent, AppFailure>> update(
    String intentId,
    IntentDraft draft, {
    bool moveLocation = false,
  }) async => Ok(_fakeIntent());
}

class _FakeLocationService implements LocationService {
  new({required this.sheetMode});

  final _SheetPreviewMode sheetMode;

  @override
  Future<LocationFix> currentFix() {
    return switch (sheetMode) {
      _SheetPreviewMode.fixingLocation => Completer<LocationFix>().future,
      _SheetPreviewMode.savedLocationFallback => Future.syncValue(
        const LocationTimeout(),
      ),
      _SheetPreviewMode.locationServiceOff => Future.syncValue(
        const LocationServiceOff(),
      ),
      _SheetPreviewMode.locationDeniedForever => Future.syncValue(
        const LocationDeniedForever(),
      ),
      _ => Future.syncValue(
        const LocationFixed(GeoPoint(lat: 12.9716, lng: 77.5946)),
      ),
    };
  }

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

class _FakeRealtimeClient implements RealtimeClient {
  @override
  Stream<void> get appCheckFailed => const Stream.empty();

  @override
  Future<void> connect() async {}

  @override
  Stream<RealtimeConnectionState> get connectionState => const Stream.empty();

  @override
  RealtimeConnectionState get currentState =>
      RealtimeConnectionState.disconnected;

  @override
  void disconnect() {}

  @override
  Future<void> dispose() async {}

  @override
  Stream<GroupUpdatedEvent> get groupUpdated => const Stream.empty();

  @override
  Stream<IntentUpdatedEvent> get intentUpdated => const Stream.empty();

  @override
  Stream<MessageCreatedEvent> get messageCreated => const Stream.empty();

  @override
  Stream<NotificationCreatedEvent> get notificationCreated =>
      const Stream.empty();

  @override
  Stream<NearbyChangedEvent> get nearbyChanged => const Stream.empty();

  @override
  Stream<void> get onConnected => const Stream.empty();

  @override
  Stream<RequestIncomingEvent> get requestIncoming => const Stream.empty();

  @override
  Stream<RequestUpdatedEvent> get requestUpdated => const Stream.empty();

  @override
  Stream<SessionRevokedEvent> get sessionRevoked => const Stream.empty();

  @override
  Stream<void> get unauthenticated => const Stream.empty();
}
