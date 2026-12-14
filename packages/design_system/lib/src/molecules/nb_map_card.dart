import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/molecules/nb_map_backdrop.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';

/// Rounded bordered map card backed by [NbMapBackdrop] with a centered 64-px
/// outlined icon tile (for example pin on Set your location or home on Request
/// a new circle).
class NbMapCard extends StatelessWidget {
  /// Creates an [NbMapCard].
  const new({
    required this.icon,
    this.height = defaultHeight,
    this.semanticLabel,
    super.key,
  });

  /// Default height matching the Set your location screen.
  static const double defaultHeight = NbSizes.mapCardHeight;

  /// Icon shown inside the centered 64-px outlined box.
  final NbIcons icon;

  /// Fixed height of the map card.
  final double height;

  /// Optional accessibility label describing the map card.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;

    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: NbRadius.all(NbRadius.xl),
        border: Border.all(color: c.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: NbRadius.all(NbRadius.xl),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  constraints.maxWidth.isFinite && constraints.maxWidth > 0
                  ? constraints.maxWidth
                  : height * NbMapBackdrop.defaultAspectRatio;
              final ratio = height > 0 ? width / height : 1.0;

              return NbMapBackdrop(
                aspectRatio: ratio,
                child: Center(
                  child: Container(
                    width: NbSizes.stateIconTile,
                    height: NbSizes.stateIconTile,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.bgCanvas,
                      borderRadius: NbRadius.all(NbRadius.xl),
                      border: Border.all(color: c.borderStrong),
                    ),
                    child: NbIcon(icon, color: c.iconPrimary),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: card);
    return Semantics(
      label: label,
      image: true,
      child: ExcludeSemantics(child: card),
    );
  }
}
