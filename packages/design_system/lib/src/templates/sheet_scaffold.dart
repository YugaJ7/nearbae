import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon_button.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Bottom-sheet body: handle, title with close button, content and actions.
/// Max width 480 (SPEC §9.7).
class SheetScaffold extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    required this.closeLabel,
    required this.onClose,
    super.key,
    this.actions,
  });

  final String title;
  final Widget child;
  final String closeLabel;
  final VoidCallback onClose;
  final Widget? actions;

  static const double _handleWidth = 36;
  static const double _handleHeight = 4;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final bottom = actions;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: NbSizes.contentMaxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.bgSurface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(NbRadius.xl),
            ),
            border: Border.all(color: c.borderDefault),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                NbSpacing.xl,
                NbSpacing.md,
                NbSpacing.xl,
                NbSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: _handleWidth,
                      height: _handleHeight,
                      decoration: BoxDecoration(
                        color: c.textMuted,
                        borderRadius: NbRadius.all(NbRadius.full),
                      ),
                    ),
                  ),
                  const SizedBox(height: NbSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: t.titleLarge.copyWith(color: c.textPrimary),
                          ),
                        ),
                      ),
                      const SizedBox(width: NbSpacing.md),
                      NbIconButton(
                        icon: NbIcons.x,
                        semanticLabel: closeLabel,
                        onPressed: onClose,
                      ),
                    ],
                  ),
                  const SizedBox(height: NbSpacing.lg),
                  Flexible(child: SingleChildScrollView(child: child)),
                  if (bottom != null) ...[
                    const SizedBox(height: NbSpacing.lg),
                    bottom,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
