import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_button.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Inline empty state: icon, title, body and an optional text action.
///
/// For full-screen empty/error/offline screens use `StateScreen`.
class EmptyHint extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    super.key,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final NbIcons icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final text = body;
    final action = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NbSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: NbSizes.avatarLg,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.bgRaised,
                shape: BoxShape.circle,
              ),
              child: Center(child: NbIcon(icon, color: c.iconMuted)),
            ),
          ),
          const SizedBox(height: NbSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: t.headingSection.copyWith(color: c.textPrimary),
          ),
          if (text != null) ...[
            const SizedBox(height: NbSpacing.xs),
            Text(
              text,
              textAlign: TextAlign.center,
              style: t.bodyDefault.copyWith(color: c.textMuted),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: NbSpacing.sm),
            NbButton(
              label: action,
              onPressed: onAction,
              variant: NbButtonVariant.text,
              isExpanded: false,
            ),
          ],
        ],
      ),
    );
  }
}
