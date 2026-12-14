import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';
import 'package:nearbae/features/location/presentation/pages/location_off_view.dart';
import 'package:nearbae/features/location/presentation/pages/set_location_page.dart';

import '../../../../helpers/golden_app.dart';

class _MockStorage extends Mock implements Storage;

class _MockLocationService extends Mock implements LocationService;

void _noop() {}

Widget _locationPageWithState(LocationState state) {
  final storage = _MockStorage();
  when(() => storage.read(any())).thenReturn(null);
  when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
  when(() => storage.delete(any())).thenAnswer((_) async {});
  when(storage.clear).thenAnswer((_) async {});
  HydratedBloc.storage = storage;

  return BlocProvider<LocationCubit>(
    create: (_) => LocationCubit(_MockLocationService())..emit(state),
    child: const SetLocationPage(onSaved: _noop, onBack: _noop),
  );
}

void main() {
  tearDown(() {
    HydratedBloc.storage = null;
  });

  mobileScreenGoldenTest(
    'SetLocationPage',
    fileName: 'set_location_page',
    scenarios: {
      'idle': () => _locationPageWithState(const LocationState()),
      'fixing': () => _locationPageWithState(
        const LocationState(status: LocationStatus.fixing()),
      ),
    },
  );

  mobileScreenGoldenTest(
    'LocationOffView',
    fileName: 'location_off_view',
    scenarios: {
      'service_off': () => const LocationOffView(
        status: LocationStatus.serviceOff(),
        onRetry: _noop,
        onOpenSettings: _noop,
        onBack: _noop,
        onSkip: _noop,
      ),
      'denied_forever': () => const LocationOffView(
        status: LocationStatus.deniedForever(),
        onRetry: _noop,
        onOpenSettings: _noop,
        onBack: _noop,
        onSkip: _noop,
      ),
      'denied': () => const LocationOffView(
        status: LocationStatus.denied(),
        onRetry: _noop,
        onOpenSettings: _noop,
        onBack: _noop,
        onSkip: _noop,
      ),
      'timeout': () => const LocationOffView(
        status: LocationStatus.timeout(),
        onRetry: _noop,
        onOpenSettings: _noop,
        onBack: _noop,
        onSkip: _noop,
      ),
    },
  );
}
