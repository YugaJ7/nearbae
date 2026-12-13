import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Launch splash screen with animated neighbourhood radar and "Get started"
/// CTA.
class SplashPage extends StatelessWidget {
  /// Creates the splash screen calling [onGetStarted] when the user taps the
  /// primary button.
  const new({required this.onGetStarted, super.key});

  static const double _dotSize = 10;

  /// Called when the user taps the primary "Get started" button.
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return ScreenScaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: NbSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NbMapBackdrop(
              child: Stack(
                children: [
                  Center(
                    child: NbRadarPing(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.bgCanvas,
                          borderRadius: NbRadius.all(NbRadius.xl),
                          border: Border.all(color: c.borderDefault),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(NbSpacing.md),
                          child: NbLogo(
                            semanticLabel: l10n.splash_logo_label,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _NearbyDot(
                    alignment: const Alignment(0.48, 0.22),
                    color: c.brandBlue,
                    index: 0,
                    size: _dotSize,
                  ),
                  _NearbyDot(
                    alignment: const Alignment(-0.52, -0.34),
                    color: c.brandTeal,
                    index: 1,
                    size: _dotSize,
                  ),
                  _NearbyDot(
                    alignment: const Alignment(-0.36, 0.48),
                    color: c.illustrationCoral,
                    index: 2,
                    size: _dotSize,
                  ),
                ],
              ),
            ),
            const SizedBox(height: NbSpacing.xl),
            Semantics(
              header: true,
              child: Text(
                l10n.app_title,
                style: t.displayScreen.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: NbSpacing.sm),
            Text(
              l10n.splash_tagline,
              style: t.bodyDefault.copyWith(color: c.textMuted),
            ),
          ],
        ),
      ),
      bottomActions: NbButton(
        label: l10n.splash_get_started,
        onPressed: onGetStarted,
      ),
    );
  }
}

class _NearbyDot extends StatelessWidget {
  const new({
    required this.alignment,
    required this.color,
    required this.index,
    required this.size,
  });

  final Alignment alignment;
  final Color color;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = NbMotion.reduceMotion(context);
    final duration = reduceMotion
        ? Duration.zero
        : NbMotion.slow + NbMotion.staggerDelay(index);

    return Align(
      alignment: alignment,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: reduceMotion ? 1 : 0, end: 1),
          duration: duration,
          curve: NbMotion.slowCurve,
          builder: (context, value, child) {
            return Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: Transform.scale(scale: value, child: child),
            );
          },
          child: SizedBox.square(
            dimension: size,
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }
}
