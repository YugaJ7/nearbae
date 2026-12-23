import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_colors.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Visual tone of an [NbSystemMessage].
enum NbSystemMessageTone { neutral, info, success, warning, danger }

/// Centered system row with an optional leading icon and caption text.
class NbSystemMessage extends StatelessWidget {
  const new({
    required this.text,
    super.key,
    this.icon,
    this.tone = NbSystemMessageTone.neutral,
  });

  final String text;
  final NbIcons? icon;
  final NbSystemMessageTone tone;

  Color _color(NbColors c) => switch (tone) {
    NbSystemMessageTone.neutral => c.textMuted,
    NbSystemMessageTone.info => c.textAccent,
    NbSystemMessageTone.success => c.textSuccess,
    NbSystemMessageTone.warning => c.textWarning,
    NbSystemMessageTone.danger => c.textDanger,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final fg = _color(c);
    final leading = icon;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NbSpacing.sm),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              NbIcon(
                leading,
                size: NbSizes.iconSm,
                color: tone == NbSystemMessageTone.neutral ? c.iconMuted : fg,
              ),
              const SizedBox(width: NbSpacing.xs),
            ],
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: t.captionDefault.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
