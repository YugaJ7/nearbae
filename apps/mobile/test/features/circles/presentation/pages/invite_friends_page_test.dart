import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/cubit/invite_cubit.dart';
import 'package:nearbae/features/circles/presentation/pages/invite_friends_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

const _link = InviteLink(
  code: '7KQ2M9XR',
  url: 'https://nearbae.app/i/7KQ2M9XR',
);

Widget _wrap({
  required InviteCubit cubit,
  VoidCallback? onDone,
  ThemeData? theme,
  TextScaler? textScaler,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: true, textScaler: textScaler),
      child: child!,
    ),
    home: BlocProvider<InviteCubit>.value(
      value: cubit,
      child: InviteFriendsPage(
        circleId: 'c1',
        circleName: 'Hostel C',
        onDone: onDone ?? () {},
      ),
    ),
  );
}

void main() {
  late _MockCirclesRepository repo;
  late InviteCubit cubit;

  setUp(() {
    repo = _MockCirclesRepository();
    cubit = InviteCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
  });

  testWidgets('loaded state shows code, link, copies code, and calls onDone', (
    tester,
  ) async {
    var doneCount = 0;
    String? copiedText;

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final args = call.arguments as Map<Object?, Object?>;
          copiedText = args['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    when(() => repo.inviteLink('c1')).thenAnswer((_) async => const Ok(_link));

    unawaited(cubit.load('c1'));
    await tester.pumpWidget(_wrap(cubit: cubit, onDone: () => doneCount++));
    await tester.pumpAndSettle();

    expect(find.text('7KQ2M9XR'), findsOneWidget);
    expect(find.text('https://nearbae.app/i/7KQ2M9XR'), findsOneWidget);
    expect(find.text('Share invite link'), findsOneWidget);

    await tester.tap(find.text('Copy code'));
    await tester.pumpAndSettle();

    expect(copiedText, '7KQ2M9XR');
    expect(find.text('Code copied'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    expect(doneCount, 1);
  });

  testWidgets('failure state shows retry and reloads invite link', (
    tester,
  ) async {
    var calls = 0;
    when(() => repo.inviteLink('c1')).thenAnswer((_) async {
      calls++;
      if (calls == 1) return const Err(NetworkFailure());
      return const Ok(_link);
    });

    unawaited(cubit.load('c1'));
    await tester.pumpWidget(_wrap(cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('7KQ2M9XR'), findsOneWidget);
    expect(calls, 2);
  });
}
