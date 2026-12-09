import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Pickup point tile: warning-tinted pin, overline and place name.
class MeetingPointCard extends StatelessWidget {
  const new({
    required this.overline,
    required this.place,
    super.key,
    this.onTap,
  });

  /// For example "Pickup point" (shown uppercase).
  final String overline;

  /// For example "Hostel C · Main gate".
  final String place;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final content = Row(
      children: [
        Container(
          width: NbSizes.minTapTarget,
          height: NbSizes.minTapTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.bgWarning,
            borderRadius: NbRadius.all(NbRadius.control),
          ),
          child: NbIcon(NbIcons.mapPin, color: c.textWarning),
        ),
        const SizedBox(width: NbSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                overline.toUpperCase(),
                style: t.monoOverline.copyWith(color: c.textWarning),
              ),
              const SizedBox(height: NbSpacing.xxs),
              Text(place, style: t.bodyStrong.copyWith(color: c.textPrimary)),
            ],
          ),
        ),
        if (onTap != null) NbIcon(NbIcons.arrowRight, color: c.textWarning),
      ],
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      child: NbPressable(onTap: onTap, child: content),
    );
  }
}
