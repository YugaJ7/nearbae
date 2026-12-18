import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/features/match/presentation/pages/group_placeholder_page.dart';
import 'package:nearbae/l10n/gen/app_localizations.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('renders group placeholder title and body', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const GroupPlaceholderPage(groupId: 'grp_1'),
      ),
    );

    expect(find.text(l10n.group_placeholder_title), findsWidgets);
    expect(find.text(l10n.group_placeholder_body), findsOneWidget);
  });
}
