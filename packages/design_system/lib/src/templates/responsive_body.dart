import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Window size class (SPEC §9.7).
enum NbWindowClass {
  compact,
  medium,
  expanded;

  static NbWindowClass of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= NbSizes.breakpointExpanded) return NbWindowClass.expanded;
    if (width >= NbSizes.breakpointMedium) return NbWindowClass.medium;
    return NbWindowClass.compact;
  }
}

/// Centres content at max 480 px on medium/expanded windows and applies the
/// 24 px screen padding (SPEC §9.7). Never scales the UI by screen size.
class ResponsiveBody extends StatelessWidget {
  const new({required this.child, super.key, this.hasHorizontalPadding = true});

  final Widget child;
  final bool hasHorizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: NbSizes.contentMaxWidth),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: hasHorizontalPadding ? NbSpacing.screenHorizontal : 0,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Clamps the system text scale to 0.9–1.3× (SPEC §9.2). Wrap the app once.
class NbTextScaleClamp extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context).clamp(
      minScaleFactor: NbSizes.minTextScale,
      maxScaleFactor: NbSizes.maxTextScale,
    );
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: scaler),
      child: child,
    );
  }
}
