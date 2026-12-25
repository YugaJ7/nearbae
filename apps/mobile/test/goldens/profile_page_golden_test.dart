import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_page.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';

import '../helpers/golden_app.dart';
import '../helpers/session_harness.dart';

class _GoldenStorage extends Mock implements Storage;

const _user = SessionUser(
  id: 'u1',
  email: 'aman@hostel.edu',
  displayName: 'Aman Kumar',
  verified: true,
  avatarColor: AvatarColorId.amber,
  feesSavedInr: 240,
  ordersPooled: 8,
  ratingUp: 24,
  ratingDown: 1,
);

Widget _buildProfile() {
  final storage = _GoldenStorage();
  when(() => storage.read(any())).thenReturn(null);
  when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
  HydratedBloc.storage = storage;

  return MultiBlocProvider(
    providers: [
      BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
      BlocProvider<SessionBloc>(
        create: (_) {
          final session = SessionHarness(user: _user);
          unawaited(session.start());
          return session.bloc;
        },
      ),
    ],
    child: const ProfilePage(),
  );
}

void main() {
  mobileScreenGoldenTest(
    'ProfilePage',
    fileName: 'profile_page',
    scenarios: {'default': _buildProfile},
  );

  storeScreenshot('6_profile', builder: _buildProfile);

  keyScreenTest('Profile', fileName: 'sizes_profile', builder: _buildProfile);
}
