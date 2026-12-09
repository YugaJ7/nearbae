import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_button.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Full-screen state: illustration + title + body + actions (SPEC §8.2).
///
/// Used for empty, error, offline, server-waking and confirm screens.
class StateScreen extends StatelessWidget {
  const new({
    required this.title,
    super.key,
    this.icon = NbIcons.info,
    this.illustration,
    this.body,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.isPrimaryLoading = false,
  });

  /// Shown in a tile when no [illustration] is given.
  final NbIcons icon;
  final Widget? illustration;
  final String title;
  final String? body;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool isPrimaryLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final text = body;
    final primary = primaryLabel;
    final secondary = secondaryLabel;
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        illustration ??
            Container(
              width: NbSizes.stateIconTile,
              height: NbSizes.stateIconTile,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.bgRaised,
                borderRadius: NbRadius.all(NbRadius.xl),
              ),
              child: NbIcon(icon, color: c.iconPrimary),
            ),
        const SizedBox(height: NbSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            title,
            style: t.titleLarge.copyWith(color: c.textPrimary),
          ),
        ),
        if (text != null) ...[
          const SizedBox(height: NbSpacing.md),
          Text(text, style: t.bodyDefault.copyWith(color: c.textMuted)),
        ],
        const Spacer(flex: 2),
        if (primary != null)
          NbButton(
            label: primary,
            onPressed: onPrimary,
            isLoading: isPrimaryLoading,
          ),
        if (secondary != null) ...[
          const SizedBox(height: NbSpacing.md),
          NbButton(
            label: secondary,
            onPressed: onSecondary,
            variant: NbButtonVariant.secondary,
          ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = IntrinsicHeight(child: column);
        return SingleChildScrollView(
          child: constraints.hasBoundedHeight
              ? ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: content,
                )
              : content,
        );
      },
    );
  }
}
