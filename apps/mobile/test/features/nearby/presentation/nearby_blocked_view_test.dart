import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/widgets/nearby_state_views.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

void main() {
  Future<int Function()> pump(
    WidgetTester tester,
    NearbyBlockedReason reason,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NearbyBlockedView(reason: reason, onOpenGroup: () => opened++),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return () => opened;
  }

  testWidgets('already in a group offers the way back to it', (tester) async {
    final opened = await pump(tester, NearbyBlockedReason.alreadyInGroup);

    await tester.tap(find.text('Open your group'));

    expect(opened(), 1);
  });

  testWidgets('other block reasons do not offer a group', (tester) async {
    await pump(tester, NearbyBlockedReason.intentNotActive);

    expect(find.text('Open your group'), findsNothing);
  });
}
