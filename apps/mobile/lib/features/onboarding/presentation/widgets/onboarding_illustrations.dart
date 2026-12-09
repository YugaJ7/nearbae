import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Receipt illustration for the "Save the fee" onboarding slide.
class FeeIllustration extends StatelessWidget {
  /// Creates the receipt illustration.
  const new({super.key});

  static const double _receiptWidth = 156;
  static const double _receiptHeight = 132;
  static const double _lineHeight = 8;
  static const double _lineWideFactor = 0.72;
  static const double _lineNarrowFactor = 0.48;
  static const double _strokeWidth = 2;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.onboarding_fee_illustration_label,
      image: true,
      child: ExcludeSemantics(
        child: NbMapBackdrop(
          child: Center(
            child: Container(
              width: _receiptWidth,
              height: _receiptHeight,
              padding: const EdgeInsets.all(NbSpacing.lg),
              decoration: BoxDecoration(
                color: c.illustrationPaper,
                borderRadius: NbRadius.all(NbRadius.md),
                border: Border.all(
                  color: c.illustrationInk,
                  width: _strokeWidth,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: NbIcon(
                      NbIcons.plus,
                      color: c.illustrationCoral,
                    ),
                  ),
                  _ReceiptBar(color: c.borderDefault, factor: _lineWideFactor),
                  _ReceiptBar(
                    color: c.borderDefault,
                    factor: _lineNarrowFactor,
                  ),
                  _ReceiptBar(
                    color: c.illustrationCoral,
                    factor: _lineWideFactor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptBar extends StatelessWidget {
  const new({required this.color, required this.factor});

  final Color color;
  final double factor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: factor,
      child: SizedBox(
        height: FeeIllustration._lineHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: NbRadius.all(NbRadius.full),
          ),
        ),
      ),
    );
  }
}

/// Map with neighbour pills for the "Find neighbours" onboarding slide.
class NeighboursIllustration extends StatelessWidget {
  /// Creates the nearby-neighbours map illustration.
  const new({super.key});

  static const Alignment _youAlignment = Alignment(0, -0.1);
  static const Alignment _firstNeighbourAlignment = Alignment(0.58, -0.52);
  static const Alignment _secondNeighbourAlignment = Alignment(-0.56, 0.34);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Semantics(
      label: l10n.onboarding_neighbours_illustration_label,
      image: true,
      child: ExcludeSemantics(
        child: NbMapBackdrop(
          child: Stack(
            children: [
              Align(
                alignment: _firstNeighbourAlignment,
                child: _NeighbourPill(
                  label: l10n.onboarding_neighbours_sample_name_one,
                  isYou: false,
                ),
              ),
              Align(
                alignment: _youAlignment,
                child: _NeighbourPill(
                  label: l10n.onboarding_neighbours_you,
                  isYou: true,
                ),
              ),
              Align(
                alignment: _secondNeighbourAlignment,
                child: _NeighbourPill(
                  label: l10n.onboarding_neighbours_sample_name_two,
                  isYou: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NeighbourPill extends StatelessWidget {
  const new({required this.label, required this.isYou});

  final String label;
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isYou ? c.bgAccent : c.bgCanvas,
        borderRadius: NbRadius.all(NbRadius.xxl),
        border: isYou ? null : Border.all(color: c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NbSpacing.lg,
          vertical: NbSpacing.sm,
        ),
        child: Text(
          label,
          style: t.labelDefault.copyWith(
            color: isYou ? c.textOnInverse : c.textAccent,
          ),
        ),
      ),
    );
  }
}

/// Shield with check illustration for the "Pool safely" onboarding slide.
class SafetyIllustration extends StatelessWidget {
  /// Creates the safety shield illustration.
  const new({super.key});

  static const double _badgePadding = NbSpacing.xl;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final l10n = context.l10n;

    return Semantics(
      label: l10n.onboarding_safely_illustration_label,
      image: true,
      child: ExcludeSemantics(
        child: NbMapBackdrop(
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.bgCanvas,
                shape: BoxShape.circle,
                border: Border.all(color: c.borderDefault),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_badgePadding),
                child: NbIcon(
                  NbIcons.shieldCheck,
                  size: NbSizes.avatarXl,
                  color: c.illustrationInk,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
