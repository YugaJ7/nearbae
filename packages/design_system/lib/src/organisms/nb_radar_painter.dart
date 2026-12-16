import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';

// Geometric constants inherent to the radar illustration and blip sizing
// (exempt from spacing/size tokens per SPEC §8.2 / §9).
const int _ringCount = 3;
const double _outerRingFraction = 0.44;
const double _ringStrokeWidth = 1.5;
const double _crosshairStrokeWidth = 1;
const double _roadWidthFraction = 0.055;
const double _roadBorderExtra = 2;
const double _sweepArcRadians = math.pi / 3;
const double _maxBlipJitterRadians = 6 * math.pi / 180;
const double _maxBlipRadiusFraction = 0.95;

/// Minimum and maximum diameter (in logical px) for a radar blip circle.
const double nbRadarBlipMinDiameter = 28;
const double nbRadarBlipMaxDiameter = 44;

/// Deterministic 32-bit FNV-1a hash of [seed] as a decimal string.
///
/// Used so blip bearings are stable across rebuilds and never derived from
/// real location coordinates.
int nbRadarHashSeed(int seed) {
  var hash = 0x811c9dc5;
  for (final unit in seed.toString().codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

/// Deterministic bearing in radians for [seed], in `[0, 2π)` plus `±6°` jitter.
double nbRadarBearingForSeed(int seed) {
  final hash = nbRadarHashSeed(seed);
  final baseFraction = (hash & 0xFFFF) / 0x10000;
  final jitterFraction = (((hash >> 16) & 0xFFFF) / 0xFFFF) * 2 - 1;
  return baseFraction * math.pi * 2 + jitterFraction * _maxBlipJitterRadians;
}

/// Blip circle diameter in logical px, interpolated between 44 px (closest)
/// and 28 px (farthest), clamped.
double nbRadarBlipDiameter(int distanceM, int maxRangeM) {
  final safeMax = maxRangeM > 0 ? maxRangeM : 1;
  final t = (distanceM / safeMax).clamp(0.0, 1.0);
  return nbRadarBlipMaxDiameter -
      (nbRadarBlipMaxDiameter - nbRadarBlipMinDiameter) * t;
}

/// Polar-to-cartesian offset from the radar centre for a blip.
Offset nbRadarBlipOffset({
  required int distanceM,
  required int maxRangeM,
  required int seed,
  required double radarSize,
}) {
  final safeMax = maxRangeM > 0 ? maxRangeM : 1;
  final normalizedRadius = (distanceM / safeMax).clamp(
    0.0,
    _maxBlipRadiusFraction,
  );
  final outerRadius = radarSize * _outerRingFraction;
  final radius = normalizedRadius * outerRadius;
  final angle = nbRadarBearingForSeed(seed);
  return Offset(math.cos(angle) * radius, math.sin(angle) * radius);
}

/// Paints the faded street illustration, three concentric accent rings,
/// crosshair, and optional rotating sweep wedge for `NbRadar`.
class NbRadarPainter extends CustomPainter {
  const new({
    required this.sweepProgress,
    required this.reduceMotion,
    required this.baseColor,
    required this.blockColor,
    required this.roadColor,
    required this.roadBorderColor,
    required this.ringColor,
    required this.sweepColor,
  });

  final double sweepProgress;
  final bool reduceMotion;
  final Color baseColor;
  final Color blockColor;
  final Color roadColor;
  final Color roadBorderColor;
  final Color ringColor;
  final Color sweepColor;

  @override
  void paint(Canvas canvas, Size size) {
    _paintStreets(canvas, size);
    _paintCrosshairAndRings(canvas, size);
    if (!reduceMotion) {
      _paintSweep(canvas, size);
    }
  }

  void _paintStreets(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = baseColor);

    final blockPaint = Paint()..color = blockColor.withValues(alpha: 0.45);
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
          Rect.fromLTWH(w * 0.66, h * 0.70, w * 0.24, h * 0.20),
          const Radius.circular(NbRadius.md),
        ),
        blockPaint,
      );

    final roads = <Path>[
      Path()
        ..moveTo(-w * 0.05, h * 0.26)
        ..quadraticBezierTo(w * 0.48, h * 0.16, w * 1.05, h * 0.24),
      Path()
        ..moveTo(-w * 0.05, h * 0.68)
        ..quadraticBezierTo(w * 0.52, h * 0.58, w * 1.05, h * 0.66),
      Path()
        ..moveTo(w * 0.34, -h * 0.05)
        ..quadraticBezierTo(w * 0.40, h * 0.50, w * 0.30, h * 1.05),
      Path()
        ..moveTo(w * 0.76, -h * 0.05)
        ..quadraticBezierTo(w * 0.70, h * 0.50, w * 0.80, h * 1.05),
    ];

    final roadWidth = w * _roadWidthFraction;
    final borderPaint = Paint()
      ..color = roadBorderColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = roadWidth + _roadBorderExtra
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = roadColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = roadWidth
      ..strokeCap = StrokeCap.round;

    for (final road in roads) {
      canvas
        ..drawPath(road, borderPaint)
        ..drawPath(road, fillPaint);
    }
  }

  void _paintCrosshairAndRings(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerRadius = size.shortestSide * _outerRingFraction;

    final crosshairPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _crosshairStrokeWidth;

    canvas
      ..drawLine(
        Offset(center.dx - outerRadius, center.dy),
        Offset(center.dx + outerRadius, center.dy),
        crosshairPaint,
      )
      ..drawLine(
        Offset(center.dx, center.dy - outerRadius),
        Offset(center.dx, center.dy + outerRadius),
        crosshairPaint,
      );

    final ringPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _ringStrokeWidth;

    for (var i = 1; i <= _ringCount; i++) {
      final radius = outerRadius * (i / _ringCount);
      canvas.drawCircle(center, radius, ringPaint);
    }
  }

  void _paintSweep(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerRadius = size.shortestSide * _outerRingFraction;
    final rect = Rect.fromCircle(center: center, radius: outerRadius);
    final startAngle = sweepProgress * math.pi * 2 - math.pi / 2;

    final shader = SweepGradient(
      startAngle: 0,
      endAngle: _sweepArcRadians,
      colors: [
        sweepColor.withValues(alpha: 0),
        sweepColor.withValues(alpha: 0.26),
      ],
      transform: GradientRotation(startAngle),
    ).createShader(rect);

    final sweepPaint = Paint()..shader = shader;
    canvas.drawArc(rect, startAngle, _sweepArcRadians, true, sweepPaint);
  }

  @override
  bool shouldRepaint(NbRadarPainter oldDelegate) =>
      oldDelegate.sweepProgress != sweepProgress ||
      oldDelegate.reduceMotion != reduceMotion ||
      oldDelegate.baseColor != baseColor ||
      oldDelegate.blockColor != blockColor ||
      oldDelegate.roadColor != roadColor ||
      oldDelegate.roadBorderColor != roadBorderColor ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.sweepColor != sweepColor;
}
