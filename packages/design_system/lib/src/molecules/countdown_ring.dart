import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';

/// Circular countdown for the 60 s request window (SPEC §9.5).
///
/// Stateless: the caller passes [remaining] (computed from the server's
/// `expiresAt`, never from a local timer start).
class CountdownRing extends StatelessWidget {
  const new({
    required this.remaining,
    required this.semanticLabel,
    super.key,
    this.total = const Duration(seconds: 60),
    this.size = 64,
  });

  final Duration remaining;
  final Duration total;
  final double size;

  /// For example "43 seconds left".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final seconds = remaining.inSeconds.clamp(0, total.inSeconds);
    final fraction = total.inMilliseconds == 0
        ? 0.0
        : (remaining.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      liveRegion: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            fraction: fraction,
            track: c.borderDefault,
            progress: c.borderWarning,
          ),
          child: Center(
            child: MediaQuery.withNoTextScaling(
              child: Text(
                '$seconds',
                style: t.headingList.copyWith(
                  color: c.textWarning,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  new({required this.fraction, required this.track, required this.progress});

  static const double _stroke = 4;

  final double fraction;
  final Color track;
  final Color progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, 0, math.pi * 2, false, paint..color = track)
      ..drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * fraction,
        false,
        paint..color = progress,
      );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.track != track ||
      oldDelegate.progress != progress;
}
