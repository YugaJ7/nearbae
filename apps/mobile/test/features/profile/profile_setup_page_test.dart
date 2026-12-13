import 'dart:ui' show Tristate;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

Widget _wrapPage({
  required ValueChanged<ProfileDraft> onSubmit,
  ProfileDraft? initial,
  bool isSubmitting = false,
  ThemeData? theme,
  TextScaler? textScaler,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) {
      final data = MediaQuery.of(context).copyWith(
        disableAnimations: true,
        textScaler: textScaler,
      );
      return MediaQuery(data: data, child: child!);
    },
    home: ProfileSetupPage(
      onSubmit: onSubmit,
      initial: initial,
      isSubmitting: isSubmitting,
    ),
  );
}

void main() {
  testWidgets('renders all labels, 4 gender chips, and 5 colour swatches', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapPage(onSubmit: (_) {}));
    await tester.pumpAndSettle();

    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Choose a colour'), findsOneWidget);
    expect(find.text('Your initial is shown on it'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Woman'), findsOneWidget);
    expect(find.text('Man'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    expect(find.text('Prefer not to say'), findsOneWidget);
    expect(
      find.text('Gender is used for women-only circle eligibility.'),
      findsOneWidget,
    );
    expect(find.text('UPI ID · Optional'), findsOneWidget);
    expect(
      find.text(
        'Payments go directly to the host in your chosen UPI app.',
      ),
      findsOneWidget,
    );
    expect(find.text('Continue'), findsOneWidget);

    expect(find.byType(NbAvatar), findsNWidgets(NbAvatarColor.values.length));
  });

  testWidgets('Continue on empty form shows errors without submitting', (
    tester,
  ) async {
    var submittedCount = 0;
    await tester.pumpWidget(_wrapPage(onSubmit: (_) => submittedCount++));
    await tester.pumpAndSettle();

    expect(find.text('Enter your name.'), findsNothing);
    expect(find.text('Choose an option.'), findsNothing);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(submittedCount, 0);
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.text('Choose an option.'), findsOneWidget);
  });

  testWidgets('fills form and calls onSubmit once with trimmed ProfileDraft', (
    tester,
  ) async {
    final submitted = <ProfileDraft>[];
    await tester.pumpWidget(_wrapPage(onSubmit: submitted.add));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Teal'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput).first, '  Aditi Sharma  ');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Woman'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput).last, '  aditi@okicici  ');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(submitted, hasLength(1));
    expect(
      submitted.single,
      const ProfileDraft(
        name: 'Aditi Sharma',
        gender: ProfileGender.female,
        avatarColor: AvatarColorId.teal,
        upiId: 'aditi@okicici',
      ),
    );
  });

  testWidgets('shows invalid UPI error after Continue when UPI is malformed', (
    tester,
  ) async {
    var submittedCount = 0;
    await tester.pumpWidget(_wrapPage(onSubmit: (_) => submittedCount++));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(NbInput).first, 'Aman');
    await tester.tap(find.text('Man'));
    await tester.enterText(find.byType(NbInput).last, 'not-a-upi');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(submittedCount, 0);
    expect(
      find.text('Enter a valid UPI ID, like name@bank.'),
      findsOneWidget,
    );
  });

  testWidgets('avatar initial follows the typed name', (tester) async {
    await tester.pumpWidget(_wrapPage(onSubmit: (_) {}));
    await tester.pumpAndSettle();

    expect(find.text('?'), findsNWidgets(NbAvatarColor.values.length));

    await tester.enterText(find.byType(NbInput).first, '  aditi');
    await tester.pumpAndSettle();

    expect(find.text('A'), findsNWidgets(NbAvatarColor.values.length));
  });

  testWidgets('isSubmitting disables Continue and inputs', (tester) async {
    var submittedCount = 0;
    await tester.pumpWidget(
      _wrapPage(
        onSubmit: (_) => submittedCount++,
        isSubmitting: true,
        initial: const ProfileDraft(
          name: 'Aman',
          gender: ProfileGender.male,
          avatarColor: AvatarColorId.blue,
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(NbButton));
    await tester.pump();

    expect(submittedCount, 0);
    for (final input in tester.widgetList<NbInput>(find.byType(NbInput))) {
      expect(input.isEnabled, isFalse);
    }
  });

  testWidgets('does not overflow at 360x640 with 1.3x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrapPage(
        onSubmit: (_) {},
        textScaler: const TextScaler.linear(1.3),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('builds cleanly in light and dark themes', (tester) async {
    await tester.pumpWidget(
      _wrapPage(onSubmit: (_) {}, theme: NbTheme.light()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrapPage(onSubmit: (_) {}, theme: NbTheme.dark()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('header shows divider and hides back button on root route', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapPage(onSubmit: (_) {}));
    await tester.pumpAndSettle();

    expect(find.byType(NbDivider), findsOneWidget);
    expect(find.byType(NbIconButton), findsNothing);
    expect(find.bySemanticsLabel('Back'), findsNothing);
  });

  testWidgets('header shows 48px back button when route can pop', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileSetupPage(onSubmit: (_) {}),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final backButton = find.byType(NbIconButton);
    expect(backButton, findsOneWidget);
    final size = tester.getSize(backButton);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('Back'), findsOneWidget);

    await tester.tap(backButton);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileSetupPage), findsNothing);
  });

  testWidgets('inputs have leading icons and privacy note has icon', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapPage(onSubmit: (_) {}));
    await tester.pumpAndSettle();

    final inputs = tester.widgetList<NbInput>(find.byType(NbInput)).toList();
    expect(inputs, hasLength(2));
    expect(inputs[0].leadingIcon, NbIcons.user);
    expect(inputs[1].leadingIcon, NbIcons.send);

    final privacyIcons = tester
        .widgetList<NbIcon>(find.byType(NbIcon))
        .map((w) => w.icon)
        .toList();
    expect(privacyIcons, contains(NbIcons.shieldCheck));
  });

  testWidgets('gender chip selected state is visible and exclusive', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapPage(onSubmit: (_) {}));
    await tester.pumpAndSettle();

    NbChip chipNamed(String label) => tester.widget<NbChip>(
      find.byWidgetPredicate((w) => w is NbChip && w.label == label),
    );

    expect(chipNamed('Woman').isSelected, isFalse);
    expect(chipNamed('Man').isSelected, isFalse);
    expect(chipNamed('Other').isSelected, isFalse);
    expect(chipNamed('Prefer not to say').isSelected, isFalse);

    await tester.tap(find.text('Woman'));
    await tester.pumpAndSettle();

    expect(chipNamed('Woman').isSelected, isTrue);
    expect(chipNamed('Man').isSelected, isFalse);
    expect(chipNamed('Other').isSelected, isFalse);
    expect(chipNamed('Prefer not to say').isSelected, isFalse);

    final selectedSemantics = tester.getSemantics(find.text('Woman'));
    expect(selectedSemantics.flagsCollection.isSelected, Tristate.isTrue);
    final unselectedSemantics = tester.getSemantics(find.text('Man'));
    expect(unselectedSemantics.flagsCollection.isSelected, Tristate.isFalse);

    await tester.tap(find.text('Man'));
    await tester.pumpAndSettle();

    expect(chipNamed('Woman').isSelected, isFalse);
    expect(chipNamed('Man').isSelected, isTrue);
  });
}
