import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

const double _wideningDotSize = 8;

/// Compact four-step range indicator (50 / 100 / 200 / 500 m) with an optional
/// widening pulse indicator.
class NbRangeIndicator extends StatefulWidget {
  new({
    required this.rangeM,
    required this.isWidening,
    required this.rangeLabel,
    required this.wideningLabel,
    super.key,
  }) : assert(
         steps.contains(rangeM),
         'rangeM must be one of $steps, got $rangeM',
       );

  /// Fixed range steps in metres.
  static const List<int> steps = [50, 100, 200, 500];

  final int rangeM;
  final bool isWidening;
  final String rangeLabel;
  final String wideningLabel;

  @override
  State<NbRangeIndicator> createState() => _NbRangeIndicatorState();
}

class _NbRangeIndicatorState extends State<NbRangeIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: NbMotion.medium,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(NbRangeIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isWidening != widget.isWidening) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final shouldAnimate = widget.isWidening && !NbMotion.reduceMotion(context);
    if (shouldAnimate) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final reduceMotion = NbMotion.reduceMotion(context);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: widget.rangeLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < NbRangeIndicator.steps.length; i++) ...[
                if (i > 0) const SizedBox(width: NbSpacing.xs),
                Expanded(
                  child: _RangeStepPill(
                    stepM: NbRangeIndicator.steps[i],
                    isActive: NbRangeIndicator.steps[i] == widget.rangeM,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: NbSpacing.xs),
          Row(
            children: [
              Flexible(
                child: Text(
                  widget.rangeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.captionDefault.copyWith(color: c.textMuted),
                ),
              ),
              if (widget.isWidening) ...[
                const SizedBox(width: NbSpacing.sm),
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    final opacity = reduceMotion
                        ? 1.0
                        : 0.45 + 0.55 * _pulseController.value;
                    return Opacity(
                      opacity: opacity,
                      child: SizedBox.square(
                        dimension: _wideningDotSize,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.textWarning,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: NbSpacing.xs),
                Flexible(
                  child: Text(
                    widget.wideningLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.captionDefault.copyWith(color: c.textWarning),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _RangeStepPill extends StatelessWidget {
  const new({required this.stepM, required this.isActive});

  final int stepM;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isActive ? c.bgSelected : c.bgRaised,
        borderRadius: NbRadius.all(NbRadius.sm),
        border: Border.all(color: isActive ? c.borderAccent : c.borderDefault),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NbSpacing.sm,
          vertical: NbSpacing.xs,
        ),
        child: Center(
          child: Text(
            '$stepM',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.captionDefault.copyWith(
              color: isActive ? c.textAccent : c.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
