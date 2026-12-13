import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/bloc/circle_search_bloc.dart';
import 'package:nearbae/features/circles/presentation/cubit/invite_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/request_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/women_only_cubit.dart';
import 'package:nearbae/features/circles/presentation/pages/choose_circle_page.dart';
import 'package:nearbae/features/circles/presentation/pages/invite_friends_page.dart';
import 'package:nearbae/features/circles/presentation/pages/request_circle_page.dart';
import 'package:nearbae/features/circles/presentation/pages/verify_circle_page.dart';
import 'package:nearbae/features/circles/presentation/pages/women_only_circle_page.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';

import '../../../../helpers/golden_app.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

class _MockLocationService extends Mock implements LocationService;

class _MockSettingsRepository extends Mock implements SettingsRepository;

void _noop() {}
void _noopCircle(Circle _) {}
void _noopMyCircle(MyCircle _) {}

const _hostelC = Circle(
  id: 'c1',
  name: 'Hostel C',
  type: CircleType.hostel,
  city: 'Delhi NCR',
  womenOnly: false,
  memberCount: 24,
  isMember: false,
);

const _inviteLink = InviteLink(
  code: '7KQ2M9XR',
  url: 'https://nearbae.app/i/7KQ2M9XR',
);

void main() {
  final repo = _MockCirclesRepository();
  final location = _MockLocationService();
  final settings = _MockSettingsRepository();

  when(repo.mine).thenAnswer((_) async => const Ok([]));
  when(
    () => repo.search(
      query: any(named: 'query'),
      near: any(named: 'near'),
    ),
  ).thenAnswer((_) async => const Ok([_hostelC]));
  when(() => repo.inviteLink('c1'))
      .thenAnswer((_) async => const Ok(_inviteLink));

  mobileScreenGoldenTest(
    'ChooseCirclePage',
    fileName: 'circles_choose_default',
    scenarios: {
      'results': () => BlocProvider<CircleSearchBloc>(
        create: (_) =>
            CircleSearchBloc(repo)..add(const CircleSearchEvent.started()),
        child: const ChooseCirclePage(
          onSkip: _noop,
          onCircleSelected: _noopCircle,
          onRequestCircle: _noop,
          onWomenOnly: _noop,
          onBack: _noop,
        ),
      ),
    },
  );

  mobileScreenGoldenTest(
    'VerifyCirclePage',
    fileName: 'circles_verify_default',
    scenarios: {
      'default': () => BlocProvider<JoinCircleCubit>(
        create: (_) => JoinCircleCubit(repo),
        child: const VerifyCirclePage(
          circleId: 'c1',
          circleName: 'Hostel C',
          onJoined: _noopMyCircle,
          onBack: _noop,
        ),
      ),
    },
  );

  mobileScreenGoldenTest(
    'RequestCirclePage',
    fileName: 'circles_request_default',
    scenarios: {
      'default': () => BlocProvider<RequestCircleCubit>(
        create: (_) => RequestCircleCubit(repo, location),
        child: const RequestCirclePage(
          canCreateWomenOnly: true,
          onCreated: _noopMyCircle,
          onBack: _noop,
        ),
      ),
    },
  );

  mobileScreenGoldenTest(
    'WomenOnlyCirclePage',
    fileName: 'circles_women_default',
    scenarios: {
      'default': () => BlocProvider<WomenOnlyCubit>(
        create: (_) => WomenOnlyCubit(
          settings,
          repo,
          gender: ProfileGender.female,
          initialRadar: true,
        ),
        child: const WomenOnlyCirclePage(
          onJoined: _noopMyCircle,
          onBack: _noop,
        ),
      ),
    },
  );

  mobileScreenGoldenTest(
    'InviteFriendsPage',
    fileName: 'circles_invite_default',
    scenarios: {
      'loaded': () => BlocProvider<InviteCubit>(
        create: (_) {
          final cubit = InviteCubit(repo);
          unawaited(cubit.load('c1'));
          return cubit;
        },
        child: const InviteFriendsPage(
          circleId: 'c1',
          circleName: 'Hostel C',
          onDone: _noop,
        ),
      ),
    },
  );
}
