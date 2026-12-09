import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/widgets/connecting_banner.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

void main() {
  late ServerStatusCubit serverStatusCubit;

  setUp(() {
    serverStatusCubit = ServerStatusCubit();
  });

  tearDown(() async {
    await serverStatusCubit.close();
  });

  Widget buildSubject() {
    return BlocProvider<ServerStatusCubit>.value(
      value: serverStatusCubit,
      child: MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Stack(
            children: [
              Positioned(top: 0, left: 0, right: 0, child: ConnectingBanner()),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('shows on waking and hides on online', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Connecting to Nearbae\u2026'), findsNothing);

    serverStatusCubit.serverSlow();
    await tester.pumpAndSettle();
    expect(find.text('Connecting to Nearbae\u2026'), findsOneWidget);

    serverStatusCubit.serverHealthy();
    await tester.pumpAndSettle();
    expect(find.text('Connecting to Nearbae\u2026'), findsNothing);
  });
}
