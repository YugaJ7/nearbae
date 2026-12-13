import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';

/// Stylised street-map card used as a backdrop on splash and onboarding
/// screens.
class NbMapBackdrop extends StatelessWidget {
  /// Creates a stylised street-map backdrop with an optional [child] overlay.
  const new({
    required this.child,
    this.aspectRatio = defaultAspectRatio,
    super.key,
  });

  /// Default width-to-height aspect ratio of the map card.
  static const double defaultAspectRatio = 1.05;

  /// Optional widget laid out above the map (for example, a logo or pins).
  final Widget? child;

  /// Width-to-height aspect ratio of the card.
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;

    return ClipRRect(
      borderRadius: NbRadius.all(NbRadius.xl),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: CustomPaint(
                painter: _MapBackdropPainter(
                  baseColor: c.bgRaised,
                  blockColor: c.bgSelected,
                  roadColor: c.bgCanvas,
                  roadBorderColor: c.borderDefault,
                ),
              ),
            ),
            ?child,
          ],
        ),
      ),
    );
  }
}

class _MapBackdropPainter extends CustomPainter {
  new({
    required this.baseColor,
    required this.blockColor,
    required this.roadColor,
    required this.roadBorderColor,
  });

  final Color baseColor;
  final Color blockColor;
  final Color roadColor;
  final Color roadBorderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Map base fill.
    canvas.drawRect(Offset.zero & size, Paint()..color = baseColor);

    // Two soft city blocks matching the reference layout.
    final blockPaint = Paint()..color = blockColor;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.22, h * 0.20),
          const Radius.circular(NbRadius.md),
        ),
        blockPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.44, h * 0.68, w * 0.24, h * 0.20),
          const Radius.circular(NbRadius.md),
        ),
        blockPaint,
      );

    // Curved street paths drawn with a hairline border underneath a canvas
    // fill.
    final roads = <Path>[
      Path()
        ..moveTo(-w * 0.05, h * 0.24)
        ..quadraticBezierTo(w * 0.48, h * 0.14, w * 1.05, h * 0.22),
      Path()
        ..moveTo(-w * 0.05, h * 0.68)
        ..quadraticBezierTo(w * 0.52, h * 0.56, w * 1.05, h * 0.66),
      Path()
        ..moveTo(w * 0.34, -h * 0.05)
        ..quadraticBezierTo(w * 0.40, h * 0.50, w * 0.30, h * 1.05),
      Path()
        ..moveTo(w * 0.76, -h * 0.05)
        ..quadraticBezierTo(w * 0.70, h * 0.50, w * 0.80, h * 1.05),
    ];

    final roadWidth = w * 0.055;
    final borderPaint = Paint()
      ..color = roadBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = roadWidth + 2
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = roadColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = roadWidth
      ..strokeCap = StrokeCap.round;

    for (final road in roads) {
      canvas.drawPath(road, borderPaint);
    }
    for (final road in roads) {
      canvas.drawPath(road, fillPaint);
    }
  }

  @override
  bool shouldRepaint(_MapBackdropPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor ||
      oldDelegate.blockColor != blockColor ||
      oldDelegate.roadColor != roadColor ||
      oldDelegate.roadBorderColor != roadBorderColor;
}
