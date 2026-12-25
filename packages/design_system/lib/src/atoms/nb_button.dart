import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_colors.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Visual style of an [NbButton] (SPEC §9.5).
enum NbButtonVariant { primary, secondary, text, tonal }

/// Button: Primary / Secondary / Text, 52 px tall, full width by default.
///
/// [onPressed] `null` disables it. [isLoading] shows a spinner, keeps the
/// size and ignores taps.
class NbButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = NbButtonVariant.primary,
    this.isLoading = false,
    this.isExpanded = true,
    this.leadingIcon,
    this.isDestructive = false,
    this.compact = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final NbButtonVariant variant;
  final bool isLoading;
  final bool isExpanded;
  final NbIcons? leadingIcon;

  /// Uses the `text/danger` colour for the label (text and secondary only).
  final bool isDestructive;

  /// 48 px tall with small side padding, for inline actions in strips.
  final bool compact;

  /// Read instead of [label], e.g. to name the person a row button acts on.
  final String? semanticLabel;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final (background, foreground, border) = _colors(c);
    final style = context.nbText.bodyStrong.copyWith(color: foreground);

    final content = isLoading
        ? SizedBox.square(
            dimension: NbSizes.iconSm,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon case final icon?) ...[
                NbIcon(icon, size: NbSizes.iconSm, color: foreground),
                const SizedBox(width: NbSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  semanticsLabel: semanticLabel,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: isLoading ? semanticLabel ?? label : null,
      excludeSemantics: isLoading,
      child: NbPressable(
        onTap: _enabled ? onPressed : null,
        child: AnimatedOpacity(
          duration: NbMotion.durationOf(context, NbMotion.fast),
          opacity: onPressed == null && !isLoading ? 0.4 : 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: compact ? NbSizes.minTapTarget : NbSizes.buttonHeight,
              minWidth: isExpanded ? double.infinity : NbSizes.minTapTarget,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                borderRadius: NbRadius.all(
                  variant == NbButtonVariant.tonal ? NbRadius.md : NbRadius.sm,
                ),
                border: border == null ? null : Border.all(color: border),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? NbSpacing.md : NbSpacing.xl,
                  vertical: compact ? NbSpacing.sm : NbSpacing.md,
                ),
                child: Center(widthFactor: 1, child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }

  (Color, Color, Color?) _colors(NbColors c) => switch (variant) {
    NbButtonVariant.primary => (c.bgInverse, c.textOnInverse, null),
    NbButtonVariant.secondary => (
      c.bgRaised,
      isDestructive ? c.textDanger : c.textPrimary,
      c.borderDefault,
    ),
    NbButtonVariant.text => (
      const Color(0x00000000),
      isDestructive ? c.textDanger : c.textAccent,
      null,
    ),
    NbButtonVariant.tonal => (
      c.bgSelected,
      isDestructive ? c.textDanger : c.textPrimary,
      c.borderStrong,
    ),
  };
}
