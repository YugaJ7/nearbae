import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/templates/responsive_body.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Base page: edge-to-edge canvas, safe-area insets, responsive body, an
/// optional sticky header, bottom actions and bottom navigation.
///
/// System bars stay transparent; only their icon brightness follows the
/// theme (ADR 0002, ADR 0013).
class ScreenScaffold extends StatelessWidget {
  const new({
    required this.body,
    super.key,
    this.header,
    this.bottomActions,
    this.bottomNavigation,
    this.isScrollable = true,
    this.banner,
  });

  /// Top row, for example back button + title + menu button.
  final Widget? header;
  final Widget body;

  /// Pinned above the keyboard/gesture area (primary buttons, composer).
  final Widget? bottomActions;

  /// `NbBottomNav` on tab screens (added with organisms).
  final Widget? bottomNavigation;

  /// Wraps [body] in a scroll view so nothing overflows at 1.3× text.
  final bool isScrollable;

  /// Non-blocking banner above the content, for example "Connecting…".
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final head = header;
    final actions = bottomActions;
    final top = banner;
    final content = isScrollable
        ? SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: NbSpacing.xl),
            child: body,
          )
        : body;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: const Color(0x00000000),
        systemNavigationBarColor: const Color(0x00000000),
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: c.bgCanvas,
        bottomNavigationBar: bottomNavigation,
        body: SafeArea(
          bottom: bottomNavigation == null,
          child: Column(
            children: [
              ?top,
              if (head != null)
                ResponsiveBody(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: NbSpacing.lg),
                    child: head,
                  ),
                ),
              Expanded(child: ResponsiveBody(child: content)),
              if (actions != null)
                ResponsiveBody(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: NbSpacing.sm,
                      bottom: NbSpacing.lg,
                    ),
                    child: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
