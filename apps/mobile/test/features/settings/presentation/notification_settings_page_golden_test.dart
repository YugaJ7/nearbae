import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/settings/domain/account_settings.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';
import 'package:nearbae/features/settings/presentation/cubit/notification_settings_cubit.dart';
import 'package:nearbae/features/settings/presentation/pages/notification_settings_page.dart';

import '../../../helpers/golden_app.dart';

class _GoldenSettingsRepository extends Mock implements SettingsRepository;

void main() {
  group('Notification settings goldens', () {
    mobileScreenGoldenTest(
      'Notification settings loaded',
      fileName: 'notification_settings_loaded',
      scenarios: {
        'loaded': () {
          final repo = _GoldenSettingsRepository();
          when(repo.load).thenAnswer(
            (_) async => const Ok(
              AccountSettings(
                nearbyOrders: false,
                requests: true,
                orderUpdates: true,
                messages: true,
                orderRuns: true,
                theme: 'system',
              ),
            ),
          );
          final cubit = NotificationSettingsCubit(repo);
          unawaited(cubit.load());
          return BlocProvider<NotificationSettingsCubit>.value(
            value: cubit,
            child: const NotificationSettingsPage(),
          );
        },
      },
    );
  });
}
