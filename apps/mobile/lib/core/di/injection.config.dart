// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:app_links/app_links.dart' as _i327;
import 'package:dio/dio.dart' as _i362;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:injectable/injectable.dart' as _i526;
import 'package:nearbae/app/theme/theme_cubit.dart' as _i247;
import 'package:nearbae/core/config/app_env.dart' as _i532;
import 'package:nearbae/core/config/app_info.dart' as _i645;
import 'package:nearbae/core/di/api_module.dart' as _i460;
import 'package:nearbae/core/di/firebase_module.dart' as _i231;
import 'package:nearbae/core/di/links_module.dart' as _i731;
import 'package:nearbae/core/di/network_module.dart' as _i229;
import 'package:nearbae/core/network/auth_interceptor.dart' as _i425;
import 'package:nearbae/core/platform/link_launcher.dart' as _i361;
import 'package:nearbae/core/platform/upi_launcher.dart' as _i803;
import 'package:nearbae/core/push/api_device_token_repository.dart' as _i874;
import 'package:nearbae/core/push/device_token_repository.dart' as _i200;
import 'package:nearbae/core/push/push_service.dart' as _i407;
import 'package:nearbae/core/realtime/event_dedupe.dart' as _i517;
import 'package:nearbae/core/realtime/realtime_client.dart' as _i226;
import 'package:nearbae/core/realtime/realtime_lifecycle_controller.dart'
    as _i642;
import 'package:nearbae/core/realtime/socket_io_realtime_client.dart' as _i1017;
import 'package:nearbae/core/status/server_status_cubit.dart' as _i934;
import 'package:nearbae/core/status/update_required_notifier.dart' as _i305;
import 'package:nearbae/features/account/data/api_account_repository.dart'
    as _i445;
import 'package:nearbae/features/account/domain/account_repository.dart'
    as _i439;
import 'package:nearbae/features/account/presentation/cubit/delete_account_cubit.dart'
    as _i149;
import 'package:nearbae/features/auth/data/firebase_auth_repository.dart'
    as _i632;
import 'package:nearbae/features/auth/domain/auth_repository.dart' as _i115;
import 'package:nearbae/features/circles/data/api_circles_repository.dart'
    as _i1049;
import 'package:nearbae/features/circles/domain/circles_repository.dart'
    as _i987;
import 'package:nearbae/features/circles/presentation/bloc/circle_search_bloc.dart'
    as _i615;
import 'package:nearbae/features/circles/presentation/cubit/circle_onboarding_cubit.dart'
    as _i293;
import 'package:nearbae/features/circles/presentation/cubit/invite_cubit.dart'
    as _i551;
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart'
    as _i633;
import 'package:nearbae/features/circles/presentation/cubit/pending_invite_cubit.dart'
    as _i168;
import 'package:nearbae/features/circles/presentation/cubit/request_circle_cubit.dart'
    as _i410;
import 'package:nearbae/features/dev/data/dev_seed_repository.dart' as _i779;
import 'package:nearbae/features/dev/domain/location_override.dart' as _i554;
import 'package:nearbae/features/dev/presentation/cubit/dev_menu_cubit.dart'
    as _i896;
import 'package:nearbae/features/group/data/api_chat_repository.dart' as _i197;
import 'package:nearbae/features/group/data/api_group_repository.dart' as _i98;
import 'package:nearbae/features/group/data/delivery_app_launcher.dart'
    as _i1004;
import 'package:nearbae/features/group/data/hydrated_outbox_store.dart'
    as _i892;
import 'package:nearbae/features/group/domain/chat_outbox.dart' as _i960;
import 'package:nearbae/features/group/domain/chat_repository.dart' as _i961;
import 'package:nearbae/features/group/domain/group_repository.dart' as _i372;
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart'
    as _i630;
import 'package:nearbae/features/intent/data/api_intent_repository.dart'
    as _i997;
import 'package:nearbae/features/intent/domain/intent_repository.dart'
    as _i1050;
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart'
    as _i1010;
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart'
    as _i176;
import 'package:nearbae/features/location/data/geolocator_adapter.dart'
    as _i959;
import 'package:nearbae/features/location/data/geolocator_location_service.dart'
    as _i341;
import 'package:nearbae/features/location/domain/location_service.dart'
    as _i225;
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart'
    as _i902;
import 'package:nearbae/features/match/data/api_match_repository.dart' as _i430;
import 'package:nearbae/features/match/domain/match_repository.dart' as _i103;
import 'package:nearbae/features/match/presentation/cubit/match_cubit.dart'
    as _i928;
import 'package:nearbae/features/nearby/data/api_nearby_repository.dart'
    as _i797;
import 'package:nearbae/features/nearby/domain/nearby_repository.dart' as _i386;
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart'
    as _i949;
import 'package:nearbae/features/notifications/data/api_notifications_repository.dart'
    as _i510;
import 'package:nearbae/features/notifications/domain/notifications_repository.dart'
    as _i970;
import 'package:nearbae/features/notifications/presentation/cubit/inbox_cubit.dart'
    as _i337;
import 'package:nearbae/features/notifications/presentation/cubit/unread_notifications_cubit.dart'
    as _i385;
import 'package:nearbae/features/orders/data/api_orders_repository.dart'
    as _i230;
import 'package:nearbae/features/orders/domain/orders_repository.dart' as _i941;
import 'package:nearbae/features/orders/presentation/cubit/order_history_cubit.dart'
    as _i114;
import 'package:nearbae/features/ratings/data/api_ratings_repository.dart'
    as _i806;
import 'package:nearbae/features/ratings/domain/ratings_repository.dart'
    as _i446;
import 'package:nearbae/features/ratings/presentation/cubit/rating_cubit.dart'
    as _i634;
import 'package:nearbae/features/requests/data/api_requests_repository.dart'
    as _i227;
import 'package:nearbae/features/requests/domain/requests_repository.dart'
    as _i935;
import 'package:nearbae/features/requests/presentation/cubit/incoming_request_cubit.dart'
    as _i17;
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart'
    as _i148;
import 'package:nearbae/features/safety/data/api_safety_repository.dart'
    as _i727;
import 'package:nearbae/features/safety/domain/safety_repository.dart' as _i435;
import 'package:nearbae/features/safety/presentation/cubit/blocked_users_cubit.dart'
    as _i36;
import 'package:nearbae/features/session/data/api_session_repository.dart'
    as _i761;
import 'package:nearbae/features/session/domain/session_repository.dart'
    as _i58;
import 'package:nearbae/features/settings/data/api_settings_repository.dart'
    as _i649;
import 'package:nearbae/features/settings/domain/settings_repository.dart'
    as _i453;
import 'package:nearbae/features/settings/presentation/cubit/notification_settings_cubit.dart'
    as _i1037;
import 'package:nearbae_api_client/nearbae_api_client.dart' as _i583;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final firebaseModule = _$FirebaseModule();
    final linksModule = _$LinksModule();
    final networkModule = _$NetworkModule();
    final apiModule = _$ApiModule();
    gh.factory<_i293.CircleOnboardingCubit>(
      () => _i293.CircleOnboardingCubit(),
    );
    gh.factory<_i168.PendingInviteCubit>(() => _i168.PendingInviteCubit());
    gh.lazySingleton<_i247.ThemeCubit>(() => _i247.ThemeCubit());
    gh.lazySingleton<_i59.FirebaseAuth>(() => firebaseModule.firebaseAuth);
    gh.lazySingleton<_i116.GoogleSignIn>(() => firebaseModule.googleSignIn);
    gh.lazySingleton<_i327.AppLinks>(() => linksModule.appLinks);
    gh.lazySingleton<_i517.EventDedupe>(() => _i517.EventDedupe());
    gh.lazySingleton<_i934.ServerStatusCubit>(() => _i934.ServerStatusCubit());
    gh.lazySingleton<_i305.UpdateRequiredNotifier>(
      () => _i305.UpdateRequiredNotifier(),
    );
    gh.lazySingleton<_i554.LocationOverride>(() => _i554.LocationOverride());
    gh.lazySingleton<_i959.GeolocatorAdapter>(() => _i959.GeolocatorAdapter());
    gh.lazySingleton<_i803.AndroidIntentRunner>(
      () => const _i803.AndroidIntentPlusRunner(),
    );
    gh.lazySingleton<_i407.LocalNotificationsClient>(
      () => const _i407.FlutterLocalNotificationsClient(),
    );
    gh.lazySingleton<_i407.PushMessagingClient>(
      () => const _i407.FirebasePushMessagingClient(),
    );
    gh.lazySingleton<_i1017.SocketFactory>(
      () => const _i1017.SocketIoSocketFactory(),
    );
    gh.lazySingleton<_i642.RealtimeSessionGate>(
      () => const _i642.DefaultRealtimeSessionGate(),
    );
    gh.lazySingleton<_i226.RealtimeAuthProvider>(
      () =>
          _i226.CredentialsRealtimeAuthProvider(gh<_i425.RequestCredentials>()),
    );
    gh.lazySingleton<_i226.RealtimeClient>(
      () => _i1017.SocketIoRealtimeClient(
        env: gh<_i532.AppEnv>(),
        authProvider: gh<_i226.RealtimeAuthProvider>(),
        socketFactory: gh<_i1017.SocketFactory>(),
        dedupe: gh<_i517.EventDedupe>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i960.OutboxStore>(() => _i892.HydratedOutboxStore());
    gh.lazySingleton<_i361.LinkLauncher>(
      () => _i361.AndroidLinkLauncher(gh<_i803.AndroidIntentRunner>()),
    );
    gh.lazySingleton<_i115.AuthRepository>(
      () => _i632.FirebaseAuthRepository(
        gh<_i59.FirebaseAuth>(),
        gh<_i116.GoogleSignIn>(),
        gh<_i532.AppEnv>(),
      ),
    );
    gh.lazySingleton<_i1004.DeliveryAppLauncher>(
      () => _i1004.DeliveryAppLauncher(gh<_i803.AndroidIntentRunner>()),
    );
    gh.lazySingleton<_i362.Dio>(
      () => networkModule.dio(
        gh<_i532.AppEnv>(),
        gh<_i645.AppInfo>(),
        gh<_i934.ServerStatusCubit>(),
        gh<_i305.UpdateRequiredNotifier>(),
        gh<_i425.RequestCredentials>(),
      ),
    );
    gh.lazySingleton<_i803.UpiLauncher>(
      () => _i803.AndroidUpiLauncher(gh<_i803.AndroidIntentRunner>()),
    );
    gh.lazySingleton<_i642.RealtimeLifecycleController>(
      () => _i642.RealtimeLifecycleController(
        client: gh<_i226.RealtimeClient>(),
        authProvider: gh<_i226.RealtimeAuthProvider>(),
        sessionGate: gh<_i642.RealtimeSessionGate>(),
        serverStatusCubit: gh<_i934.ServerStatusCubit>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i225.LocationService>(
      () => _i341.GeolocatorLocationService(gh<_i959.GeolocatorAdapter>()),
    );
    gh.lazySingleton<_i803.PlatformAppLauncher>(
      () => _i803.AndroidPlatformAppLauncher(gh<_i803.AndroidIntentRunner>()),
    );
    gh.factory<_i902.LocationCubit>(
      () => _i902.LocationCubit(gh<_i225.LocationService>()),
    );
    gh.lazySingleton<_i583.NearbaeApiClient>(
      () => apiModule.nearbaeApiClient(gh<_i362.Dio>()),
    );
    gh.lazySingleton<_i970.NotificationsRepository>(
      () => _i510.ApiNotificationsRepository(
        gh<_i583.NearbaeApiClient>(),
        gh<_i226.RealtimeClient>(),
      ),
    );
    gh.lazySingleton<_i372.GroupRepository>(
      () => _i98.ApiGroupRepository(
        gh<_i583.NearbaeApiClient>(),
        gh<_i226.RealtimeClient>(),
      ),
    );
    gh.lazySingleton<_i435.SafetyRepository>(
      () => _i727.ApiSafetyRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i935.RequestsRepository>(
      () => _i227.ApiRequestsRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i987.CirclesRepository>(
      () => _i1049.ApiCirclesRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.factory<_i17.IncomingRequestCubit>(
      () => _i17.IncomingRequestCubit(
        gh<_i935.RequestsRepository>(),
        gh<_i226.RealtimeClient>(),
      ),
    );
    gh.factory<_i148.OutgoingRequestsCubit>(
      () => _i148.OutgoingRequestsCubit(
        gh<_i935.RequestsRepository>(),
        gh<_i226.RealtimeClient>(),
      ),
    );
    gh.lazySingleton<_i961.ChatRepository>(
      () => _i197.ApiChatRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i941.OrdersRepository>(
      () => _i230.ApiOrdersRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i439.AccountRepository>(
      () => _i445.ApiAccountRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i1050.IntentRepository>(
      () => _i997.ApiIntentRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i779.DevSeedRepository>(
      () => _i779.DevSeedRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i103.MatchRepository>(
      () => _i430.ApiMatchRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i386.NearbyRepository>(
      () => _i797.ApiNearbyRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i453.SettingsRepository>(
      () => _i649.ApiSettingsRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i583.AuthClient>(
      () => apiModule.authClient(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i583.MeClient>(
      () => apiModule.meClient(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i583.LegalClient>(
      () => apiModule.legalClient(gh<_i583.NearbaeApiClient>()),
    );
    gh.lazySingleton<_i200.DeviceTokenRepository>(
      () => _i874.ApiDeviceTokenRepository(
        gh<_i583.MeClient>(),
        gh<_i645.AppInfo>(),
      ),
    );
    gh.lazySingleton<_i446.RatingsRepository>(
      () => _i806.ApiRatingsRepository(gh<_i583.NearbaeApiClient>()),
    );
    gh.factory<_i337.InboxCubit>(
      () => _i337.InboxCubit(gh<_i970.NotificationsRepository>()),
    );
    gh.factory<_i385.UnreadNotificationsCubit>(
      () => _i385.UnreadNotificationsCubit(gh<_i970.NotificationsRepository>()),
    );
    gh.factory<_i114.OrderHistoryCubit>(
      () => _i114.OrderHistoryCubit(gh<_i941.OrdersRepository>()),
    );
    gh.factory<_i949.NearbyBloc>(
      () => _i949.NearbyBloc(
        gh<_i386.NearbyRepository>(),
        gh<_i1050.IntentRepository>(),
        gh<_i226.RealtimeClient>(),
      ),
    );
    gh.factory<_i928.MatchCubit>(
      () => _i928.MatchCubit(gh<_i103.MatchRepository>()),
    );
    gh.factory<_i36.BlockedUsersCubit>(
      () => _i36.BlockedUsersCubit(gh<_i435.SafetyRepository>()),
    );
    gh.factory<_i149.DeleteAccountCubit>(
      () => _i149.DeleteAccountCubit(gh<_i439.AccountRepository>()),
    );
    gh.lazySingleton<_i58.SessionRepository>(
      () => _i761.ApiSessionRepository(
        gh<_i583.AuthClient>(),
        gh<_i583.MeClient>(),
        gh<_i583.LegalClient>(),
      ),
    );
    gh.factory<_i1010.IntentSheetCubit>(
      () => _i1010.IntentSheetCubit(
        gh<_i1050.IntentRepository>(),
        gh<_i225.LocationService>(),
        gh<_i554.LocationOverride>(),
      ),
    );
    gh.factory<_i176.LiveIntentCubit>(
      () => _i176.LiveIntentCubit(
        gh<_i1050.IntentRepository>(),
        gh<_i226.RealtimeClient>(),
      ),
    );
    gh.factory<_i410.RequestCircleCubit>(
      () => _i410.RequestCircleCubit(
        gh<_i987.CirclesRepository>(),
        gh<_i225.LocationService>(),
      ),
    );
    gh.factory<_i615.CircleSearchBloc>(
      () => _i615.CircleSearchBloc(gh<_i987.CirclesRepository>()),
    );
    gh.factory<_i551.InviteCubit>(
      () => _i551.InviteCubit(gh<_i987.CirclesRepository>()),
    );
    gh.factory<_i633.JoinCircleCubit>(
      () => _i633.JoinCircleCubit(gh<_i987.CirclesRepository>()),
    );
    gh.factory<_i1037.NotificationSettingsCubit>(
      () => _i1037.NotificationSettingsCubit(gh<_i453.SettingsRepository>()),
    );
    gh.factory<_i630.GroupBloc>(
      () => _i630.GroupBloc(
        gh<_i372.GroupRepository>(),
        gh<_i226.RealtimeClient>(),
        gh<_i803.UpiLauncher>(),
        gh<_i225.LocationService>(),
        gh<_i446.RatingsRepository>(),
      ),
    );
    gh.factory<_i634.RatingCubit>(
      () => _i634.RatingCubit(gh<_i446.RatingsRepository>()),
    );
    gh.factory<_i896.DevMenuCubit>(
      () => _i896.DevMenuCubit(
        gh<_i532.AppEnv>(),
        gh<_i226.RealtimeClient>(),
        gh<_i554.LocationOverride>(),
        gh<_i225.LocationService>(),
        gh<_i779.DevSeedRepository>(),
      ),
    );
    gh.lazySingleton<_i407.PushService>(
      () => _i407.PushService(
        messaging: gh<_i407.PushMessagingClient>(),
        localNotifications: gh<_i407.LocalNotificationsClient>(),
        deviceTokenRepository: gh<_i200.DeviceTokenRepository>(),
        eventDedupe: gh<_i517.EventDedupe>(),
      ),
      dispose: (i) => i.dispose(),
    );
    return this;
  }
}

class _$FirebaseModule extends _i231.FirebaseModule {}

class _$LinksModule extends _i731.LinksModule {}

class _$NetworkModule extends _i229.NetworkModule {}

class _$ApiModule extends _i460.ApiModule {}
