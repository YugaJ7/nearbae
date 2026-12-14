import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/bloc/circle_search_bloc.dart';
import 'package:nearbae/features/circles/presentation/pages/choose_circle_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

const _sampleCircle = Circle(
  id: 'c1',
  name: 'Hostel C',
  type: CircleType.hostel,
  city: 'Delhi NCR',
  womenOnly: false,
  memberCount: 24,
  isMember: false,
  approxDistanceM: 120,
);

const _sampleMyCircle = MyCircle(
  circle: _sampleCircle,
  role: CircleRole.member,
  verifiedBy: CircleVerifiedBy.code,
);

Widget _wrap({
  required CircleSearchBloc bloc,
  VoidCallback? onSkip,
  ValueChanged<Circle>? onCircleSelected,
  VoidCallback? onRequestCircle,
  VoidCallback? onWomenOnly,
  VoidCallback? onBack,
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
    home: BlocProvider<CircleSearchBloc>.value(
      value: bloc,
      child: ChooseCirclePage(
        onSkip: onSkip ?? () {},
        onCircleSelected: onCircleSelected ?? (_) {},
        onRequestCircle: onRequestCircle ?? () {},
        onWomenOnly: onWomenOnly ?? () {},
        onBack: onBack ?? () {},
      ),
    ),
  );
}

void main() {
  late _MockCirclesRepository repo;

  setUp(() {
    repo = _MockCirclesRepository();
  });

  CircleSearchBloc createBloc() {
    final bloc = CircleSearchBloc(repo);
    addTearDown(bloc.close);
    return bloc;
  }

  testWidgets('idle/loading state shows skeleton placeholders', (tester) async {
    final bloc = createBloc();
    await tester.pumpWidget(_wrap(bloc: bloc));
    await tester.pump();

    expect(find.byType(NbSkeleton), findsWidgets);
    expect(find.text('Find your people.'), findsOneWidget);
    expect(find.text('Women-only circle'), findsOneWidget);
  });

  testWidgets('results state renders circles, member badge, and callbacks', (
    tester,
  ) async {
    Circle? selected;
    var skipped = 0;
    var womenOnly = 0;
    var requested = 0;
    var backed = 0;

    when(() => repo.mine())
        .thenAnswer((_) async => const Ok([_sampleMyCircle]));
    when(
      () => repo.search(
        query: any(named: 'query'),
        near: any(named: 'near'),
      ),
    ).thenAnswer((_) async => const Ok([_sampleCircle]));

    final bloc = createBloc();
    await tester.pumpWidget(
      _wrap(
        bloc: bloc,
        onSkip: () => skipped++,
        onCircleSelected: (circle) => selected = circle,
        onRequestCircle: () => requested++,
        onWomenOnly: () => womenOnly++,
        onBack: () => backed++,
      ),
    );
    bloc.add(const CircleSearchEvent.started());
    await tester.pumpAndSettle();

    expect(bloc.state, isA<CircleSearchResults>());
    expect(find.byType(NbCircleTile), findsNWidgets(2));
    expect(find.text('MEMBER'), findsOneWidget);
    expect(find.textContaining('~120 m away'), findsOneWidget);

    await tester.tap(find.byType(NbCircleTile).first);
    expect(selected, _sampleCircle);

    await tester.tap(find.text('Women-only circle'));
    expect(womenOnly, 1);

    await tester.ensureVisible(
      find.text('Can’t find your circle? Request one'),
    );
    await tester.tap(find.text('Can’t find your circle? Request one'));
    expect(requested, 1);

    await tester.tap(find.text('Skip, use location only'));
    expect(skipped, 1);

    await tester.tap(find.bySemanticsLabel('Back'));
    expect(backed, 1);
  });

  testWidgets('search input dispatches debounced queryChanged search', (
    tester,
  ) async {
    when(() => repo.mine()).thenAnswer((_) async => const Ok([]));
    when(
      () => repo.search(
        query: any(named: 'query'),
        near: any(named: 'near'),
      ),
    ).thenAnswer((_) async => const Ok([_sampleCircle]));

    final bloc = createBloc();
    await tester.pumpWidget(_wrap(bloc: bloc));
    bloc.add(const CircleSearchEvent.started());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput), 'Sunrise');
    await tester.pump(
      CircleSearchBloc.searchDebounce + const Duration(milliseconds: 50),
    );
    await tester.pumpAndSettle();

    verify(() => repo.search(query: 'Sunrise')).called(1);
  });

  testWidgets('empty state shows EmptyHint and triggers onRequestCircle', (
    tester,
  ) async {
    var requested = 0;
    when(() => repo.mine()).thenAnswer((_) async => const Ok([]));
    when(
      () => repo.search(
        query: any(named: 'query'),
        near: any(named: 'near'),
      ),
    ).thenAnswer((_) async => const Ok([]));

    final bloc = createBloc();
    await tester.pumpWidget(
      _wrap(bloc: bloc, onRequestCircle: () => requested++),
    );
    bloc.add(const CircleSearchEvent.started());
    await tester.pumpAndSettle();

    expect(find.text('No circles found'), findsOneWidget);
    await tester.ensureVisible(
      find.text('Can’t find your circle? Request one'),
    );
    await tester.tap(find.text('Can’t find your circle? Request one'));
    expect(requested, 1);
  });

  testWidgets('failure state shows retry and reloads circles', (tester) async {
    var calls = 0;
    when(() => repo.mine()).thenAnswer((_) async {
      calls++;
      if (calls == 1) return const Err(NetworkFailure());
      return const Ok([]);
    });
    when(
      () => repo.search(
        query: any(named: 'query'),
        near: any(named: 'near'),
      ),
    ).thenAnswer((_) async => const Ok([_sampleCircle]));

    final bloc = createBloc();
    await tester.pumpWidget(_wrap(bloc: bloc));
    bloc.add(const CircleSearchEvent.started());
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(NbCircleTile), findsNWidgets(2));
    expect(calls, 2);
  });

  testWidgets('does not overflow at 360px wide and 1.3x text scale (dark)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => repo.mine())
        .thenAnswer((_) async => const Ok([_sampleMyCircle]));
    when(
      () => repo.search(
        query: any(named: 'query'),
        near: any(named: 'near'),
      ),
    ).thenAnswer((_) async => const Ok([_sampleCircle]));

    final bloc = createBloc();
    await tester.pumpWidget(
      _wrap(
        bloc: bloc,
        theme: NbTheme.dark(),
        textScaler: const TextScaler.linear(1.3),
      ),
    );
    bloc.add(const CircleSearchEvent.started());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
