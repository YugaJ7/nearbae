import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_typography.dart';

/// Which brand file to draw (SPEC §10). Never recolour the logo.
enum NbLogoVariant {
  color('assets/brand/nearbae-logo.svg'),
  white('assets/brand/nearbae-logo-white.svg'),
  black('assets/brand/nearbae-logo-black.svg');

  new(this.asset);

  final String asset;
}

/// Nearbae logo mark. Minimum size 24 px (SPEC §10).
class NbLogo extends StatelessWidget {
  const new({
    required this.semanticLabel,
    super.key,
    this.size = 64,
    this.variant = NbLogoVariant.color,
  }) : assert(size >= NbSizes.logoMin, 'Logo must be at least 24 px');

  final double size;
  final NbLogoVariant variant;

  /// Usually the app name from ARB.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      variant.asset,
      package: nbPackage,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
    );
  }
}
