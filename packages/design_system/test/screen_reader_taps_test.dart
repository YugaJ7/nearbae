import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import 'helpers/golden.dart';

/// Controls that replace the semantics of their child must offer the tap
/// themselves, or TalkBack reads them but cannot use them.
void main() {
  late int taps;
  void tap() => taps++;

  setUp(() => taps = 0);

  final controls = <String, (String label, Widget Function())>{
    'NbCheckbox': (
      'Agree',
      () => NbCheckbox(
        value: false,
        onChanged: (_) => tap(),
        semanticLabel: 'Agree',
      ),
    ),
    'NbAvatarColorPicker': (
      NbAvatarColor.values.last.name,
      () => NbAvatarColorPicker(
        initial: 'A',
        selected: NbAvatarColor.values.first,
        onSelected: (_) => tap(),
        semanticLabelFor: (color) => color.name,
      ),
    ),
    'ConsentCheckRow link': (
      'Terms',
      () => ConsentCheckRow(
        value: false,
        onChanged: (_) {},
        segments: [
          const NbTextSegment('I agree to the '),
          NbTextSegment('Terms', onTap: tap),
        ],
      ),
    ),
    'NbGoogleButton': (
      'Continue',
      () => NbGoogleButton(label: 'Continue', onPressed: tap),
    ),
    'NbItemRow': (
      'Edit milk',
      () =>
          NbItemRow(name: 'Milk', onEdit: tap, editSemanticLabel: 'Edit milk'),
    ),
    'NbNearbyPersonTile': (
      'Riya nearby',
      () => NbNearbyPersonTile(
        name: 'Riya',
        initial: 'R',
        distanceLabel: '~50 m',
        platformLabel: 'Blinkit',
        semanticLabel: 'Riya nearby',
        onTap: tap,
      ),
    ),
    'NbToast action': (
      'Undo',
      () => NbToast(message: 'Removed', actionLabel: 'Undo', onAction: tap),
    ),
    'NbToggleCard': (
      'Quiet',
      () => NbToggleCard(label: 'Quiet', value: false, onChanged: (_) => tap()),
    ),
    'PersonCard': (
      'Ask Riya',
      () => PersonCard(
        name: 'Riya',
        activity: 'Blinkit',
        distance: '~50 m',
        askLabel: 'Ask',
        onAsk: tap,
      ),
    ),
    'NbBottomNav': (
      'Nearby',
      () => NbBottomNav(
        currentIndex: 0,
        onTap: (_) => tap(),
        items: const [
          NbBottomNavItem(icon: NbIcons.home, label: 'Home'),
          NbBottomNavItem(icon: NbIcons.mapPin, label: 'Nearby'),
        ],
      ),
    ),
    'NbRadar name': (
      'Riya, 50 m',
      () => NbRadar(
        blips: const [
          NbRadarBlip(
            id: 'a',
            label: 'Riya',
            distanceM: 50,
            maxRangeM: 100,
            seed: 1,
          ),
        ],
        scanRangeM: 100,
        onBlipTap: (_) => tap(),
        youLabel: 'You',
        formatDistance: (metres) => '$metres m',
        semanticLabel: 'Radar',
      ),
    ),
    'NbRatingMemberRow': (
      'Good',
      () => NbRatingMemberRow(
        name: 'Riya',
        thumbsUpLabel: 'Good',
        thumbsDownLabel: 'Bad',
        vote: null,
        onVoteChanged: (_) => tap(),
      ),
    ),
  };

  for (final MapEntry(key: name, value: (label, build)) in controls.entries) {
    testWidgets('$name can be tapped from a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: nbTestApp(build()),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final finder = find.semantics.byPredicate(
        (node) =>
            node.label == label &&
            node.getSemanticsData().hasAction(SemanticsAction.tap),
        describeMatch: (_) => 'a "$label" node with a tap action',
      );
      expect(finder, findsOne);
      tester.semantics.tap(finder);
      expect(taps, 1);
      handle.dispose();
    });
  }
}
