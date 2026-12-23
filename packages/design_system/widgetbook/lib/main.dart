import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/atoms.dart';
import 'package:nearbae_widgetbook/use_cases/bottom_nav_use_cases.dart';
import 'package:nearbae_widgetbook/use_cases/circles_use_cases.dart';
import 'package:nearbae_widgetbook/use_cases/countdown_ring_use_cases.dart';
import 'package:nearbae_widgetbook/use_cases/group_order_use_cases.dart';
import 'package:nearbae_widgetbook/use_cases/molecules.dart';
import 'package:nearbae_widgetbook/use_cases/radar_use_cases.dart';
import 'package:nearbae_widgetbook/use_cases/templates.dart';
import 'package:nearbae_widgetbook/use_cases/tokens.dart';
import 'package:widgetbook/widgetbook.dart';

void main() => runApp(const NearbaeWidgetbook());

/// Catalog of every Nearbae design-system token and component (SPEC §8.2).
///
/// Uses the generic [ThemeAddon] because Widgetbook's MaterialThemeAddon
/// targets the legacy `package:flutter/material.dart` ThemeData, while the
/// design system is built on `package:material_ui` (ADR 0003).
class NearbaeWidgetbook extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      appBuilder: _appBuilder,
      directories: [
        WidgetbookCategory(name: 'Tokens', children: tokenComponents()),
        WidgetbookCategory(name: 'Atoms', children: atomComponents()),
        WidgetbookCategory(
          name: 'Molecules',
          children: [
            ...moleculeComponents(),
            ...circlesComponents(),
            ...radarMoleculeComponents(),
            ...groupOrderMoleculeComponents(),
          ],
        ),
        WidgetbookCategory(
          name: 'Organisms',
          children: [
            ...bottomNavOrganismComponents(),
            ...radarOrganismComponents(),
            ...countdownRingOrganismComponents(),
            ...groupOrderOrganismComponents(),
          ],
        ),
        WidgetbookCategory(name: 'Templates', children: templateComponents()),
      ],
      addons: [
        ThemeAddon<ThemeData>(
          themes: [
            WidgetbookTheme(name: 'Light', data: NbTheme.light()),
            WidgetbookTheme(name: 'Dark', data: NbTheme.dark()),
          ],
          themeBuilder: (context, theme, child) => Theme(
            data: theme,
            child: Builder(
              builder: (context) =>
                  ColoredBox(color: context.nbColors.bgCanvas, child: child),
            ),
          ),
        ),
        TextScaleAddon(min: NbSizes.minTextScale, max: NbSizes.maxTextScale),
      ],
    );
  }
}

Widget _appBuilder(BuildContext context, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: NbTheme.light(),
  home: Material(child: child),
);
