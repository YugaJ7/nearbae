import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/app/theme/theme_cubit.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/auth/domain/auth_account.dart';
import 'package:nearbae/features/auth/domain/auth_repository.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_page.dart';
import 'package:nearbae/features/session/domain/session_repository.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';

import '../helpers/golden_app.dart';

class _GoldenStorage extends Mock implements Storage;

class _GoldenAuthRepo extends Mock implements AuthRepository;

class _GoldenSessionRepo extends Mock implements SessionRepository;

Widget _buildProfile() {
  final storage = _GoldenStorage();
  when(() => storage.read(any())).thenReturn(null);
  when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
  when(() => storage.delete(any())).thenAnswer((_) async {});
  when(storage.clear).thenAnswer((_) async {});
  HydratedBloc.storage = storage;

  final authRepo = _GoldenAuthRepo();
  final sessionRepo = _GoldenSessionRepo();
  const account = AuthAccount(
    uid: 'uid-1',
    email: 'aman@hostel.edu',
    emailVerified: true,
  );
  const user = SessionUser(
    id: 'u1',
    email: 'aman@hostel.edu',
    displayName: 'Aman Kumar',
    verified: true,
  );

  when(authRepo.accountChanges)
      .thenAnswer((_) => const Stream<AuthAccount?>.empty());
  when(() => authRepo.currentAccount).thenReturn(account);
  when(sessionRepo.startSession).thenAnswer(
    (_) async => const Ok(
      SessionStart(
        user: user,
        onboarding: OnboardingStatus(
          needsLegal: false,
          needsProfile: false,
          needsCircle: false,
        ),
        isNewUser: false,
      ),
    ),
  );

  return MultiBlocProvider(
    providers: [
      BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
      BlocProvider<SessionBloc>(
        create: (_) => SessionBloc(
          authRepository: authRepo,
          sessionRepository: sessionRepo,
        )..add(const SessionStarted()),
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
}
