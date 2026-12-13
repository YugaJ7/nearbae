import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_divider.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Scrollable onboarding slide with an illustration, left-aligned title and
/// body, and an optional divider + icon hint row.
///
/// Scrolls vertically when constrained so large text scales never overflow.
class NbOnboardingSlide extends StatelessWidget {
  const new({
    required this.illustration,
    required this.title,
    required this.body,
    super.key,
    this.hint,
    this.hintIcon,
  });

  /// Illustration widget shown at the top of the slide; sized by the caller.
  final Widget illustration;

  /// Slide headline; exposed with header semantics.
  final String title;

  /// Supporting copy below the title.
  final String body;

  /// Optional short highlight shown below a divider with an icon.
  final String? hint;

  /// Optional icon shown before [hint]. Defaults to a stroked bag icon.
  final Widget? hintIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: illustration),
          const SizedBox(height: NbSpacing.xl),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.start,
              style: t.displayHero.copyWith(color: c.textPrimary),
            ),
          ),
          const SizedBox(height: NbSpacing.md),
          Text(
            body,
            textAlign: TextAlign.start,
            style: t.bodyDefault.copyWith(color: c.textMuted),
          ),
          if (hint case final hintText?) ...[
            const SizedBox(height: NbSpacing.lg),
            const NbDivider(),
            const SizedBox(height: NbSpacing.md),
            Row(
              children: [
                hintIcon ??
                    NbOnboardingBagIcon(
                      color: c.textWarning,
                    ),
                const SizedBox(width: NbSpacing.sm),
                Expanded(
                  child: Text(
                    hintText,
                    textAlign: TextAlign.start,
                    style: t.captionDefault.copyWith(color: c.textWarning),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Receipt card illustration with a zigzag bottom edge and accent "+".
class NbReceiptIllustration extends StatelessWidget {
  /// Creates the receipt illustration sized to [width] by [height].
  const new({
    this.width = defaultWidth,
    this.height = defaultHeight,
    super.key,
  });

  /// Default card width matching the onboarding frame.
  static const double defaultWidth = 176;

  /// Default card height including the zigzag edge and shadow lines.
  static const double defaultHeight = 164;

  /// Width of the receipt illustration.
  final double width;

  /// Height of the receipt illustration.
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;

    return RepaintBoundary(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size(width, height),
          painter: _ReceiptPainter(
            paperColor: c.bgCanvas,
            inkColor: c.illustrationInk,
            lineColor: c.borderDefault,
            accentColor: c.textWarning,
            shadowLineColor: c.textMuted,
          ),
        ),
      ),
    );
  }
}

class _ReceiptPainter extends CustomPainter {
  new({
    required this.paperColor,
    required this.inkColor,
    required this.lineColor,
    required this.accentColor,
    required this.shadowLineColor,
  });

  final Color paperColor;
  final Color inkColor;
  final Color lineColor;
  final Color accentColor;
  final Color shadowLineColor;

  static const int _teeth = 5;
  static const double _strokeWidth = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cardTop = h * 0.04;
    final zigzagBaseY = h * 0.78;
    final toothDepth = h * 0.08;
    final left = w * 0.04;
    final right = w * 0.96;
    final cardWidth = right - left;
    final toothWidth = cardWidth / _teeth;

    final path = Path()
      ..moveTo(left, cardTop)
      ..lineTo(right, cardTop)
      ..lineTo(right, zigzagBaseY + toothDepth);

    for (var i = _teeth - 1; i >= 0; i--) {
      final peakX = left + (i + 0.5) * toothWidth;
      final valleyX = left + i * toothWidth;
      path
        ..lineTo(peakX, zigzagBaseY)
        ..lineTo(valleyX, zigzagBaseY + toothDepth);
    }
    path.close();

    canvas
      ..drawPath(path, Paint()..color = paperColor)
      ..drawPath(
        path,
        Paint()
          ..color = inkColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = _strokeWidth
          ..strokeJoin = StrokeJoin.miter,
      );

    // Receipt content bars.
    final barPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final barLeft = left + cardWidth * 0.12;
    canvas
      ..drawLine(
        Offset(barLeft, cardTop + h * 0.18),
        Offset(barLeft + cardWidth * 0.30, cardTop + h * 0.18),
        barPaint,
      )
      ..drawLine(
        Offset(barLeft, cardTop + h * 0.27),
        Offset(barLeft + cardWidth * 0.58, cardTop + h * 0.27),
        barPaint,
      )
      ..drawLine(
        Offset(barLeft, cardTop + h * 0.43),
        Offset(barLeft + cardWidth * 0.72, cardTop + h * 0.43),
        barPaint,
      )
      ..drawLine(
        Offset(barLeft, cardTop + h * 0.52),
        Offset(barLeft + cardWidth * 0.72, cardTop + h * 0.52),
        barPaint,
      );

    // Accent "+" mark in the upper-right quadrant.
    final plusCenter = Offset(left + cardWidth * 0.74, cardTop + h * 0.20);
    final plusArm = cardWidth * 0.13;
    final plusPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(plusCenter.dx - plusArm, plusCenter.dy),
        Offset(plusCenter.dx + plusArm, plusCenter.dy),
        plusPaint,
      )
      ..drawLine(
        Offset(plusCenter.dx, plusCenter.dy - plusArm),
        Offset(plusCenter.dx, plusCenter.dy + plusArm),
        plusPaint,
      );

    // Subtle horizontal shadow lines beneath the zigzag bottom edge.
    final shadowPaint = Paint()
      ..color = shadowLineColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(left + cardWidth * 0.18, h * 0.93),
        Offset(left + cardWidth * 0.84, h * 0.93),
        shadowPaint,
      )
      ..drawLine(
        Offset(left + cardWidth * 0.40, h * 0.98),
        Offset(left + cardWidth * 0.84, h * 0.98),
        shadowPaint,
      );
  }

  @override
  bool shouldRepaint(_ReceiptPainter oldDelegate) =>
      oldDelegate.paperColor != paperColor ||
      oldDelegate.inkColor != inkColor ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.shadowLineColor != shadowLineColor;
}

/// Stroked shopping bag icon used by default in [NbOnboardingSlide] hint rows.
class NbOnboardingBagIcon extends StatelessWidget {
  /// Creates a stroked shopping bag icon.
  const new({
    required this.color,
    this.size = NbSizes.iconSm,
    super.key,
  });

  /// Stroke colour token.
  final Color color;

  /// Square icon dimension.
  final double size;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _BagIconPainter(color: color),
        ),
      ),
    );
  }
}

class _BagIconPainter extends CustomPainter {
  new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = NbSizes.iconStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final body = Path()
      ..moveTo(6 * s, 7 * s)
      ..lineTo(18 * s, 7 * s)
      ..lineTo(19.5 * s, 19 * s)
      ..quadraticBezierTo(19.6 * s, 20.5 * s, 18 * s, 20.5 * s)
      ..lineTo(6 * s, 20.5 * s)
      ..quadraticBezierTo(4.4 * s, 20.5 * s, 4.5 * s, 19 * s)
      ..close();

    final handle = Path()
      ..moveTo(8.5 * s, 7 * s)
      ..cubicTo(8.5 * s, 2.5 * s, 15.5 * s, 2.5 * s, 15.5 * s, 7 * s);

    canvas
      ..drawPath(body, paint)
      ..drawPath(handle, paint);
  }

  @override
  bool shouldRepaint(_BagIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
