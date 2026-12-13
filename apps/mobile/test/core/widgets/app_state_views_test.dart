import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/widgets/app_state_views.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

const _supportEmail = 'support@nearbae.in';

Widget _wrap({
  required Widget child,
  ThemeData? theme,
  bool disableAnimations = true,
  TextScaler? textScaler,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, inner) {
      final data = MediaQuery.of(context);
      return MediaQuery(
        data: data.copyWith(
          disableAnimations: disableAnimations,
          textScaler: textScaler ?? data.textScaler,
        ),
        child: inner!,
      );
    },
    home: Scaffold(body: child),
  );
}

void main() {
  final l10n = AppLocalizationsEn();

  group('LoadingStateView', () {
    testWidgets('renders NbSkeleton blocks and settles under reduce-motion', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(child: const LoadingStateView()));
      await tester.pumpAndSettle();

      expect(find.byType(NbSkeleton), findsWidgets);
    });

    testWidgets(
      'announces localized loading label as liveRegion and excludes skeletons',
      (tester) async {
        final handle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(_wrap(child: const LoadingStateView()));
          await tester.pumpAndSettle();

          expect(find.bySemanticsLabel('Loading'), findsOneWidget);
          expect(
            find.byWidgetPredicate(
              (w) => w is Semantics && (w.properties.liveRegion ?? false),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byType(ExcludeSemantics),
              matching: find.byType(NbSkeleton),
            ),
            findsWidgets,
          );
        } finally {
          handle.dispose();
        }
      },
    );

    testWidgets('uses semanticLabel override when provided', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _wrap(
            child: const LoadingStateView(semanticLabel: 'Loading profile'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Loading profile'), findsOneWidget);
        expect(find.bySemanticsLabel('Loading'), findsNothing);
      } finally {
        handle.dispose();
      }
    });
  });

  group('ErrorStateView', () {
    testWidgets('renders message and fires onRetry when tapped', (
      tester,
    ) async {
      var retryCount = 0;
      await tester.pumpWidget(
        _wrap(
          child: ErrorStateView(
            message: 'Custom error message',
            onRetry: () => retryCount++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Custom error message'), findsOneWidget);
      await tester.tap(find.text(l10n.common_retry));
      await tester.pump();
      expect(retryCount, 1);
    });

    testWidgets('hides retry button when onRetry is null', (tester) async {
      await tester.pumpWidget(
        _wrap(child: const ErrorStateView(message: 'No retry here')),
      );
      await tester.pumpAndSettle();

      expect(find.text('No retry here'), findsOneWidget);
      expect(find.text(l10n.common_retry), findsNothing);
    });
  });

  group('OfflineStateView', () {
    testWidgets('renders network error copy and fires onRetry', (tester) async {
      var retryCount = 0;
      await tester.pumpWidget(
        _wrap(child: OfflineStateView(onRetry: () => retryCount++)),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.error_network), findsOneWidget);
      await tester.tap(find.text(l10n.common_retry));
      await tester.pump();
      expect(retryCount, 1);
    });
  });

  group('ServerWakingStateView', () {
    testWidgets(
      'renders waking copy, liveRegion Semantics, progress indicator, and '
      'settles under reduce-motion',
      (tester) async {
        var retryCount = 0;
        await tester.pumpWidget(
          _wrap(
            child: ServerWakingStateView(onRetry: () => retryCount++),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(l10n.app_connecting_banner), findsOneWidget);
        expect(find.text(l10n.error_server_waking), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.liveRegion ?? false),
          ),
          findsOneWidget,
        );

        await tester.tap(find.text(l10n.common_retry));
        await tester.pump();
        expect(retryCount, 1);
      },
    );
  });

  group('FailureStateView', () {
    testWidgets('picks OfflineStateView for NetworkFailure', (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const FailureStateView(
            failure: NetworkFailure(),
            supportEmail: _supportEmail,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OfflineStateView), findsOneWidget);
      expect(find.text(l10n.error_network), findsOneWidget);
    });

    testWidgets('picks ServerWakingStateView for ServerUnavailableFailure', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          child: const FailureStateView(
            failure: ServerUnavailableFailure(),
            supportEmail: _supportEmail,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ServerWakingStateView), findsOneWidget);
      expect(find.text(l10n.error_server_waking), findsOneWidget);
    });

    testWidgets('picks ErrorStateView with mapped message for ApiFailure', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          child: const FailureStateView(
            failure: ApiFailure(statusCode: 403, code: 'ACCOUNT_SUSPENDED'),
            supportEmail: _supportEmail,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(
        find.text(l10n.error_account_suspended(_supportEmail)),
        findsOneWidget,
      );
    });

    testWidgets('picks ErrorStateView with error_unknown for UnknownFailure', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          child: const FailureStateView(
            failure: UnknownFailure(),
            supportEmail: _supportEmail,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text(l10n.error_unknown), findsOneWidget);
    });
  });

  for (final themeEntry in <String, ThemeData>{
    'light': NbTheme.light(),
    'dark': NbTheme.dark(),
  }.entries) {
    final views = <String, Widget>{
      'LoadingStateView': const LoadingStateView(),
      'ErrorStateView': ErrorStateView(
        message: l10n.error_unknown,
        onRetry: () {},
      ),
      'OfflineStateView': OfflineStateView(onRetry: () {}),
      'ServerWakingStateView': ServerWakingStateView(onRetry: () {}),
      'FailureStateView': FailureStateView(
        failure: const ApiFailure(statusCode: 429, code: 'THROTTLED'),
        supportEmail: _supportEmail,
        onRetry: () {},
      ),
    };

    for (final viewEntry in views.entries) {
      testWidgets(
        '${viewEntry.key} does not overflow at 360x640 with 1.3x text scale '
        '(${themeEntry.key})',
        (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            _wrap(
              theme: themeEntry.value,
              textScaler: const TextScaler.linear(1.3),
              child: viewEntry.value,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
