import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';

/// Fades [child] back in each time [trigger] changes, for example when the
/// selected tab does (§9.6). The first build and reduce motion do not animate.
class NbFadeThrough extends StatefulWidget {
  const new({required this.trigger, required this.child, super.key});

  final Object trigger;
  final Widget child;

  @override
  State<NbFadeThrough> createState() => _NbFadeThroughState();
}

class _NbFadeThroughState extends State<NbFadeThrough>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: NbMotion.medium,
    value: 1,
  );
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _controller,
    curve: NbMotion.mediumCurve,
  );

  @override
  void didUpdateWidget(NbFadeThrough oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger == widget.trigger) return;
    if (NbMotion.reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacity,
    alwaysIncludeSemantics: true,
    child: widget.child,
  );
}
