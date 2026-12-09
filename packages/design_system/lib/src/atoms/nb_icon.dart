import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:path_parsing/path_parsing.dart';

/// A stroked icon from [NbIcons] (SPEC §9.5: 20–24 px, 1.8 px stroke).
///
/// Painted synchronously from path data, so it renders in the first frame
/// and in golden tests. Decorative unless [semanticLabel] is given.
class NbIcon extends StatelessWidget {
  const new(
    this.icon, {
    super.key,
    this.size = NbSizes.iconMd,
    this.color,
    this.semanticLabel,
  });

  final NbIcons icon;
  final double size;

  /// Defaults to `icon/primary`.
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final painted = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _NbIconPainter(
          path: _NbIconPathCache.of(icon),
          color: color ?? context.nbColors.iconPrimary,
          size: size,
        ),
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: painted);
    return Semantics(label: label, image: true, child: painted);
  }
}

abstract final class _NbIconPathCache {
  static final Map<NbIcons, Path> _cache = {};

  static Path of(NbIcons icon) => _cache.putIfAbsent(icon, () {
    final path = Path();
    for (final d in icon.paths) {
      writeSvgPathDataToPath(d, _PathProxy(path));
    }
    return path;
  });
}

class _PathProxy implements PathProxy {
  new(this.path);

  final Path path;

  @override
  void close() => path.close();

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
}

class _NbIconPainter extends CustomPainter {
  new({required this.path, required this.color, required this.size});

  static const double _viewBox = 24;

  final Path path;
  final Color color;
  final double size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final scale = size / _viewBox;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = NbSizes.iconStroke / scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas
      ..save()
      ..scale(scale)
      ..drawPath(path, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_NbIconPainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.color != color ||
      oldDelegate.size != size;
}
