// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:nearbae/app/theme/theme_cubit.dart' as _i247;
import 'package:nearbae/core/config/app_env.dart' as _i532;
import 'package:nearbae/core/config/app_info.dart' as _i645;
import 'package:nearbae/core/di/network_module.dart' as _i229;
import 'package:nearbae/core/status/server_status_cubit.dart' as _i934;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final networkModule = _$NetworkModule();
    gh.lazySingleton<_i247.ThemeCubit>(() => _i247.ThemeCubit());
    gh.lazySingleton<_i934.ServerStatusCubit>(() => _i934.ServerStatusCubit());
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(
        gh<_i532.AppEnv>(),
        gh<_i645.AppInfo>(),
        gh<_i934.ServerStatusCubit>(),
      ),
    );
    return this;
  }
}

class _$NetworkModule extends _i229.NetworkModule {}
