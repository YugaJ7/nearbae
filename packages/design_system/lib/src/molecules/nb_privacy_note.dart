import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Inline privacy note pairing a muted icon (defaults to lock) with supporting
/// copy beneath forms and circle cards.
class NbPrivacyNote extends StatelessWidget {
  /// Creates an [NbPrivacyNote].
  const new({required this.text, this.icon = NbIcons.lock, super.key});

  /// Supporting privacy copy.
  final String text;

  /// Leading icon; defaults to [NbIcons.lock].
  final NbIcons icon;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: NbSpacing.xxs),
          child: NbIcon(icon, size: NbSizes.iconSm, color: c.iconMuted),
        ),
        const SizedBox(width: NbSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: t.captionDefault.copyWith(color: c.textMuted),
          ),
        ),
      ],
    );
  }
}
