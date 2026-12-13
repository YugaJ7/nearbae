import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';

/// Concentric radar rings expanding from the centre around [child].
///
/// Loops at [NbMotion.radar] with [NbMotion.radarCurve]. When platform reduce
/// motion is enabled, a single static faint ring is drawn and no ticker runs.
class NbRadarPing extends StatefulWidget {
  /// Creates an animated radar ping surrounding [child].
  const new({
    required this.child,
    this.size = defaultSize,
    super.key,
  });

  /// Default diameter of the radar ping area.
  static const double defaultSize = 220;

  /// Widget centred above the expanding rings (for example, the app logo).
  final Widget child;

  /// Outer diameter of the radar rings.
  final double size;

  @override
  State<NbRadarPing> createState() => _NbRadarPingState();
}

class _NbRadarPingState extends State<NbRadarPing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: NbMotion.radar,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (NbMotion.reduceMotion(context)) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    } else {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final reduceMotion = NbMotion.reduceMotion(context);

    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ExcludeSemantics(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    size: Size.square(widget.size),
                    painter: _RadarPingPainter(
                      progress: _controller.value,
                      color: c.brandBlue,
                      reduceMotion: reduceMotion,
                    ),
                  );
                },
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _RadarPingPainter extends CustomPainter {
  new({
    required this.progress,
    required this.color,
    required this.reduceMotion,
  });

  static const int _ringCount = 3;
  static const double _minRadiusFactor = 0.18;
  static const double _maxRadiusFactor = 0.48;
  static const double _strokeWidth = 1.5;

  final double progress;
  final Color color;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    if (reduceMotion) {
      final radius = size.width * 0.34;
      canvas.drawCircle(
        center,
        radius,
        paint..color = color.withValues(alpha: 0.22),
      );
      return;
    }

    for (var i = 0; i < _ringCount; i++) {
      final raw = (progress + i / _ringCount) % 1.0;
      final t = NbMotion.radarCurve.transform(raw);
      final radiusFactor =
          _minRadiusFactor + (_maxRadiusFactor - _minRadiusFactor) * t;
      final opacity = 0.38 * (1.0 - t);
      if (opacity <= 0) continue;

      canvas.drawCircle(
        center,
        size.width * radiusFactor,
        paint..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_RadarPingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.reduceMotion != reduceMotion;
}
