import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';

/// Tap target that scales to [NbMotion.pressedScale] while pressed
/// (SPEC §9.6 motion/fast). No scale when reduce motion is on.
class NbPressable extends StatefulWidget {
  const new({required this.child, required this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<NbPressable> createState() => _NbPressableState();
}

class _NbPressableState extends State<NbPressable> {
  bool _pressed = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final c = context.nbColors;
    return FocusableActionDetector(
      enabled: enabled,
      onShowFocusHighlight: (focused) {
        if (_focused != focused) setState(() => _focused = focused);
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: NbRadius.all(NbRadius.control),
            border: _focused && enabled
                ? Border.all(
                    color: c.borderAccent,
                    width: NbSizes.focusRingWidth,
                  )
                : null,
          ),
          child: AnimatedScale(
            scale: _pressed ? NbMotion.pressedScale : 1,
            duration: NbMotion.durationOf(context, NbMotion.fast),
            curve: NbMotion.fastCurve,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
