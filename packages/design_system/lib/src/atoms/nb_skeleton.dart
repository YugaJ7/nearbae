import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';

/// Loading placeholder block that pulses (static when reduce motion is on).
class NbSkeleton extends StatefulWidget {
  const new({
    super.key,
    this.width,
    this.height = NbSizes.skeletonHeight,
    this.radius = NbRadius.sm,
    this.isCircle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool isCircle;

  @override
  State<NbSkeleton> createState() => _NbSkeletonState();
}

class _NbSkeletonState extends State<NbSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: NbMotion.skeletonPulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (NbMotion.reduceMotion(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.nbColors.bgRaised;
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.5, end: 1).animate(_controller),
        child: Container(
          width: widget.isCircle ? widget.height : widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.isCircle ? null : NbRadius.all(widget.radius),
          ),
        ),
      ),
    );
  }
}
