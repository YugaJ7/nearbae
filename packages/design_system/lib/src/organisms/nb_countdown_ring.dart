import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Hero countdown card with tabular `mm:ss` timer, caption, and circular
/// progress ring for the 60-second request window.
///
/// Stateless: the caller passes [remaining] computed from the server's
/// `expiresAt` (never from a local timer start).
class NbCountdownRing extends StatelessWidget {
  /// Creates an [NbCountdownRing].
  const new({
    required this.remaining,
    required this.caption,
    required this.semanticLabel,
    super.key,
    this.total = const Duration(seconds: 60),
    this.ringSize = NbSizes.countdownRing,
  });

  /// Time remaining until expiry; clamped to `[Duration.zero, total]`.
  final Duration remaining;

  /// Total window duration (defaults to 60 seconds).
  final Duration total;

  /// Short label shown under the `mm:ss` timer (e.g. "47s left").
  final String caption;

  /// Screen-reader announcement for the live countdown region.
  final String semanticLabel;

  /// Diameter of the circular progress ring on the right.
  final double ringSize;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final totalSeconds = total.inSeconds <= 0 ? 1 : total.inSeconds;
    final clampedSeconds = remaining.inSeconds.clamp(0, totalSeconds);
    final minutes = (clampedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (clampedSeconds % 60).toString().padLeft(2, '0');
    final targetFraction = total.inMilliseconds <= 0
        ? 0.0
        : (remaining.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final isUrgent = clampedSeconds <= 15;
    final animDuration = NbMotion.durationOf(context, NbMotion.medium);

    return Semantics(
      // Not a live region: the label changes every second and TalkBack would
      // read each tick aloud.
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSurface,
          borderRadius: NbRadius.all(NbRadius.lg),
          border: Border.all(color: c.borderDefault),
        ),
        child: Padding(
          padding: const EdgeInsets.all(NbSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$minutes:$seconds',
                        maxLines: 1,
                        style: t.monoNumber.copyWith(
                          color: isUrgent ? c.textWarning : c.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: NbSpacing.xs),
                    Text(
                      caption.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.monoOverline.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NbSpacing.lg),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: targetFraction),
                duration: animDuration,
                curve: NbMotion.mediumCurve,
                builder: (context, fraction, _) => SizedBox.square(
                  dimension: ringSize,
                  child: CustomPaint(
                    painter: _CountdownRingPainter(
                      fraction: fraction,
                      trackColor: c.borderDefault,
                      progressColor: isUrgent ? c.borderWarning : c.textPrimary,
                      dotColor: c.borderWarning,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownRingPainter extends CustomPainter {
  new({
    required this.fraction,
    required this.trackColor,
    required this.progressColor,
    required this.dotColor,
  });

  static const double _strokeWidth = 3;
  static const double _dotRadius = 3.5;

  final double fraction;
  final Color trackColor;
  final Color progressColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_dotRadius + _strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = trackColor);

    if (fraction > 0) {
      const startAngle = -math.pi / 2;
      final sweepAngle = math.pi * 2 * fraction;
      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle,
        false,
        paint..color = progressColor,
      );

      final center = rect.center;
      final radius = rect.width / 2;
      const tipAngle = startAngle;
      final dotCenter = Offset(
        center.dx + radius * math.cos(tipAngle),
        center.dy + radius * math.sin(tipAngle),
      );
      canvas.drawCircle(dotCenter, _dotRadius, Paint()..color = dotColor);
    }
  }

  @override
  bool shouldRepaint(_CountdownRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor ||
      oldDelegate.dotColor != dotColor;
}
