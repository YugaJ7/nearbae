import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Scrollable onboarding slide with an illustration, title, body, and optional
/// hint pill.
///
/// Scrolls vertically when constrained so large text scales never overflow.
class NbOnboardingSlide extends StatelessWidget {
  const new({
    required this.illustration,
    required this.title,
    required this.body,
    super.key,
    this.hint,
  });

  /// Illustration widget shown at the top of the slide; sized by the caller.
  final Widget illustration;

  /// Slide headline; exposed with header semantics.
  final String title;

  /// Supporting copy below the title.
  final String body;

  /// Optional short highlight shown inside a pill below the body.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: illustration),
          const SizedBox(height: NbSpacing.xl),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              // titleLarge (32 px) matches the two-line display heading
              // in the onboarding frame without clipping at 1.3x scale.
              style: t.titleLarge.copyWith(color: c.textPrimary),
            ),
          ),
          const SizedBox(height: NbSpacing.md),
          Text(
            body,
            textAlign: TextAlign.center,
            style: t.bodyDefault.copyWith(color: c.textMuted),
          ),
          if (hint case final hintText?) ...[
            const SizedBox(height: NbSpacing.lg),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.bgSelected,
                borderRadius: NbRadius.all(NbRadius.xxl),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NbSpacing.lg,
                  vertical: NbSpacing.sm,
                ),
                child: Text(
                  hintText,
                  textAlign: TextAlign.center,
                  style: t.captionDefault.copyWith(color: c.textSecondary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
