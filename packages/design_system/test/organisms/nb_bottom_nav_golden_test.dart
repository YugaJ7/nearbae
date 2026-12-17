@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  const items = [
    NbBottomNavItem(icon: NbIcons.home, label: 'Home'),
    NbBottomNavItem(icon: NbIcons.mapPin, label: 'Nearby'),
    NbBottomNavItem(icon: NbIcons.user, label: 'Profile'),
  ];

  group('NbBottomNav goldens', () {
    for (final width in const [360.0, 390.0]) {
      nbGoldenTest(
        'NbBottomNav ${width.toInt()}',
        fileName: 'organisms_nb_bottom_nav_${width.toInt()}',
        width: width,
        scenarios: {
          'home selected': () =>
              NbBottomNav(items: items, currentIndex: 0, onTap: (_) {}),
          'nearby selected accent': () => Builder(
            builder: (context) => NbBottomNav(
              items: items,
              currentIndex: 1,
              activeColor: context.nbColors.bgAccent,
              onTap: (_) {},
            ),
          ),
        },
      );
    }
  });
}
