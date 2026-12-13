import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart';

@module
abstract class ApiModule {
  @lazySingleton
  NearbaeApiClient nearbaeApiClient(Dio dio) => NearbaeApiClient(dio);

  @lazySingleton
  AuthClient authClient(NearbaeApiClient api) => api.auth;

  @lazySingleton
  MeClient meClient(NearbaeApiClient api) => api.me;

  @lazySingleton
  LegalClient legalClient(NearbaeApiClient api) => api.legal;
}
