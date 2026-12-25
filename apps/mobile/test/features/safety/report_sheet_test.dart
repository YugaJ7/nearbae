import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/features/safety/domain/report_reason.dart';
import 'package:nearbae/features/safety/presentation/widgets/report_sheet.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../../helpers/routed_page.dart';
import 'fake_safety_repository.dart';

void main() {
  late FakeSafetyRepository repo;
  bool? blocked;

  setUp(() {
    repo = FakeSafetyRepository();
    blocked = null;
  });

  Future<void> open(
    WidgetTester tester, {
    String? groupId,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      routedPage(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => unawaited(
                showReportSheet(
                  context,
                  target: (userId: 'u-neha', name: 'Neha'),
                  groupId: groupId,
                  repository: repo,
                ).then((value) => blocked = value),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        textScale: textScale,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('asks for a reason, then sends the report with the group', (
    tester,
  ) async {
    await open(tester, groupId: 'g1');
    expect(find.textContaining('group chat are sent'), findsOneWidget);

    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a reason.'), findsOneWidget);
    expect(repo.reports, isEmpty);

    await tester.tap(find.text('Payment issue'));
    await tester.enterText(find.byType(TextField), '  Never paid  ');
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();

    expect(repo.reports, [
      (
        userId: 'u-neha',
        groupId: 'g1',
        reason: ReportReason.paymentIssue,
        details: 'Never paid',
      ),
    ]);
    expect(find.text('Report sent'), findsOneWidget);

    // The person can still be blocked after reporting.
    await tester.tap(find.text('Block Neha'));
    await tester.pumpAndSettle();
    expect(repo.blockCalls, ['u-neha']);
    expect(blocked, isTrue);
    expect(find.textContaining('You both stay in this group'), findsOneWidget);
  });

  testWidgets('blocks without a report; outside a group no chat is sent', (
    tester,
  ) async {
    await open(tester);
    expect(find.textContaining('group chat are sent'), findsNothing);

    await tester.tap(find.text('Block Neha'));
    await tester.pumpAndSettle();

    expect(repo.reports, isEmpty);
    expect(find.text('Neha is blocked.'), findsOneWidget);
    expect(find.byType(ReportSheet), findsNothing);
  });

  testWidgets('says so when the person was already reported', (tester) async {
    await open(tester);
    repo.failure = const ApiFailure(
      statusCode: 409,
      code: 'REPORT_ALREADY_OPEN',
    );
    await tester.tap(find.text('Spam'));
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();
    expect(find.text('Already reported'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(blocked, isFalse);
  });

  testWidgets('shows a failure inside the sheet and keeps the input', (
    tester,
  ) async {
    await open(tester);
    repo.failure = const NetworkFailure();
    await tester.tap(find.text('Harassment'));
    await tester.enterText(find.byType(TextField), 'Rude');
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Rude'), findsOneWidget);

    repo.failure = null;
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();
    expect(find.text('Report sent'), findsOneWidget);
  });

  testWidgets('stays open until the answer is in', (tester) async {
    await open(tester);
    final gate = repo.gate = Completer<void>();
    await tester.tap(find.text('Block Neha'));
    await tester.pump();

    await tester.tap(find.bySemanticsLabel('Cancel'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(seconds: 1));
    await tester.fling(
      find.text('Report or block'),
      const Offset(0, 600),
      3000,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ReportSheet), findsOneWidget);

    repo.failure = const NetworkFailure();
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('No internet connection.'), findsOneWidget);

    // Idle again: a drag closes it.
    await tester.fling(
      find.text('Report or block'),
      const Offset(0, 600),
      3000,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ReportSheet), findsNothing);
    expect(blocked, isFalse);
  });

  testWidgets('no overflow at 360 px and 1.3x text', (tester) async {
    await open(
      tester,
      groupId: 'g1',
      size: const Size(360, 640),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(NbChip), findsWidgets);
  });
}
