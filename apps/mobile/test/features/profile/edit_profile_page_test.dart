import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';

import '../../helpers/routed_page.dart';
import '../../helpers/session_harness.dart';

const _draft = ProfileDraft(
  name: 'Aman K',
  gender: ProfileGender.preferNot,
  avatarColor: AvatarColorId.amber,
  upiId: 'aman@upi',
);

void main() {
  late SessionHarness session;

  setUpAll(() => registerFallbackValue(_draft));

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    session = SessionHarness();
    addTearDown(session.dispose);
    await tester.runAsync(session.start);
    await tester.pumpWidget(
      routedPage(
        const EditProfilePage(),
        textScale: 1.3,
        wrap: (child) =>
            BlocProvider<SessionBloc>.value(value: session.bloc, child: child),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('is filled in, saves the change and goes back to Profile', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Aman Kumar'), findsOneWidget);
    expect(find.text('aman@upi'), findsOneWidget);
    when(() => session.sessions.updateProfile(any()))
        .thenAnswer((_) async => const Ok(testUser));

    await tester.enterText(find.byType(TextField).first, 'Aman K');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    final sent = verify(() => session.sessions.updateProfile(captureAny()))
        .captured
        .single;
    expect(sent, _draft);
    expect(find.text('at:/profile'), findsOneWidget);
    expect(find.text('Profile saved.'), findsOneWidget);
  });

  testWidgets('stays open with the input when saving fails', (tester) async {
    await pump(tester);
    when(() => session.sessions.updateProfile(any()))
        .thenAnswer((_) async => const Err(NetworkFailure()));

    await tester.enterText(find.byType(TextField).first, 'Aman K');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Aman K'), findsOneWidget);
  });
}
