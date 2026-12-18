import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

List<WidgetbookComponent> bottomNavOrganismComponents() => [
  component('NbBottomNav', [
    useCase('Interactive', (context) {
      final index = context.knobs.int.slider(label: 'currentIndex', max: 2);
      final useAccent = context.knobs.boolean(label: 'use accent color');
      return Align(
        alignment: Alignment.bottomCenter,
        child: NbBottomNav(
          currentIndex: index,
          activeColor: useAccent ? context.nbColors.bgAccent : null,
          onTap: (_) {},
          items: const [
            NbBottomNavItem(icon: NbIcons.home, label: 'Home'),
            NbBottomNavItem(icon: NbIcons.mapPin, label: 'Nearby'),
            NbBottomNavItem(icon: NbIcons.user, label: 'Profile'),
          ],
        ),
      );
    }),
  ]),
];
