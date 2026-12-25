import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Fades and lifts a list item in, each one slightly after the last (§9.6).
///
/// An item enters once per screen: scrolling back to it, or a refresh that
/// moves it, does not replay the entrance. Items further down than
/// [NbMotion.staggerMaxItems] and everything under reduce motion show at once.
class NbEntrance extends StatefulWidget {
  const new({
    required this.id,
    required this.index,
    required this.child,
    super.key,
  });

  /// Identifies the item on its screen.
  final String id;

  /// Position in the list, which sets the delay.
  final int index;
  final Widget child;

  @override
  State<NbEntrance> createState() => _NbEntranceState();
}

class _NbEntranceState extends State<NbEntrance>
    with SingleTickerProviderStateMixin {
  late final Duration _delay = NbMotion.staggerDelay(widget.index);
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _delay + NbMotion.medium,
  );
  late final CurvedAnimation _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _delay.inMicroseconds / _controller.duration!.inMicroseconds,
      1,
      curve: NbMotion.mediumCurve,
    ),
  );
  bool _isStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isStarted) return;
    _isStarted = true;
    final storage = PageStorage.maybeOf(context);
    final key = (NbEntrance, widget.id);
    final hasEntered = storage?.readState(context, identifier: key) == true;
    storage?.writeState(context, true, identifier: key);
    if (hasEntered ||
        widget.index >= NbMotion.staggerMaxItems ||
        NbMotion.reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _progress,
    // Screen readers get the whole list from the first frame.
    alwaysIncludeSemantics: true,
    child: AnimatedBuilder(
      animation: _progress,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, (1 - _progress.value) * NbSpacing.sm),
        child: child,
      ),
      child: widget.child,
    ),
  );
}
