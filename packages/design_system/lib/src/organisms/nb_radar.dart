import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/organisms/nb_radar_painter.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Immutable data model for a neighbour blip rendered on [NbRadar].
@immutable
class NbRadarBlip {
  const new({
    required this.id,
    required this.label,
    required this.distanceM,
    required this.maxRangeM,
    required this.seed,
  });

  /// Unique identifier passed back to [NbRadar.onBlipTap].
  final String id;

  /// Display name shown on the radar tag.
  final String label;

  /// Approximate distance in metres.
  final int distanceM;

  /// Maximum range in metres used to normalise radius placement.
  final int maxRangeM;

  /// Deterministic seed hashed to derive approximate bearing.
  final int seed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NbRadarBlip &&
          other.id == id &&
          other.label == label &&
          other.distanceM == distanceM &&
          other.maxRangeM == maxRangeM &&
          other.seed == seed;

  @override
  int get hashCode => Object.hash(id, label, distanceM, maxRangeM, seed);
}

/// Nearby radar organism with faded street illustration, concentric rings,
/// rotating sweep, centre "You" pill, and interactive neighbour blips.
///
/// Radius scaling uses each blip's [NbRadarBlip.maxRangeM] when positive,
/// falling back to [scanRangeM] (or [NbRadar.maxRangeM] if non-positive).
/// When platform reduce motion is enabled, the sweep and pop-in animations are
/// disabled and no animation ticker runs.
class NbRadar extends StatefulWidget {
  const new({
    required this.blips,
    required this.scanRangeM,
    required this.onBlipTap,
    required this.youLabel,
    required this.formatDistance,
    required this.semanticLabel,
    super.key,
    this.size = defaultSize,
  });

  /// Default square dimension in logical px.
  static const double defaultSize = 342;

  /// Fallback maximum range in metres when neither blip nor scan range is > 0.
  static const int maxRangeM = 500;

  final List<NbRadarBlip> blips;
  final int scanRangeM;
  final ValueChanged<String> onBlipTap;
  final String youLabel;
  final String Function(int distanceM) formatDistance;
  final String semanticLabel;
  final double size;

  @override
  State<NbRadar> createState() => _NbRadarState();
}

class _NbRadarState extends State<NbRadar> with SingleTickerProviderStateMixin {
  late final AnimationController _sweepController;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: NbMotion.radar,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (NbMotion.reduceMotion(context)) {
      if (_sweepController.isAnimating) {
        _sweepController.stop();
      }
    } else {
      if (!_sweepController.isAnimating) {
        _sweepController.repeat();
      }
    }
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  int _effectiveMaxRange(NbRadarBlip blip) {
    if (blip.maxRangeM > 0) return blip.maxRangeM;
    if (widget.scanRangeM > 0) return widget.scanRangeM;
    return NbRadar.maxRangeM;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final reduceMotion = NbMotion.reduceMotion(context);
    final size = widget.size;
    final center = size / 2;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: ClipRRect(
        borderRadius: NbRadius.all(NbRadius.xl),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: NbRadius.all(NbRadius.xl),
            border: Border.all(color: c.borderDefault),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ExcludeSemantics(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _sweepController,
                    builder: (context, _) => CustomPaint(
                      size: Size.square(size),
                      painter: NbRadarPainter(
                        sweepProgress: _sweepController.value,
                        reduceMotion: reduceMotion,
                        baseColor: c.bgRaised,
                        blockColor: c.bgSelected,
                        roadColor: c.bgCanvas,
                        roadBorderColor: c.borderDefault,
                        ringColor: c.borderAccent,
                        sweepColor: c.bgAccent,
                      ),
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.bgAccent,
                  borderRadius: NbRadius.all(NbRadius.xxl),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NbSpacing.lg,
                    vertical: NbSpacing.sm,
                  ),
                  child: Text(
                    widget.youLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelDefault.copyWith(color: c.textOnInverse),
                  ),
                ),
              ),
              for (final blip in widget.blips)
                _buildBlip(
                  context: context,
                  blip: blip,
                  center: center,
                  size: size,
                  reduceMotion: reduceMotion,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlip({
    required BuildContext context,
    required NbRadarBlip blip,
    required double center,
    required double size,
    required bool reduceMotion,
  }) {
    final maxRange = _effectiveMaxRange(blip);
    final offset = nbRadarBlipOffset(
      distanceM: blip.distanceM,
      maxRangeM: maxRange,
      seed: blip.seed,
      radarSize: size,
    );
    final diameter = nbRadarBlipDiameter(blip.distanceM, maxRange);
    final formattedDistance = widget.formatDistance(blip.distanceM);

    // Keep the whole tag inside the radar, using its measured size (1.3x safe).
    final anchor = Offset(
      center + offset.dx - NbSizes.minTapTarget,
      center + offset.dy - NbSizes.minTapTarget / 2,
    );

    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: _NbBlipLayoutDelegate(anchor),
        child: TweenAnimationBuilder<double>(
          key: ValueKey<String>(blip.id),
          tween: Tween<double>(begin: reduceMotion ? 1 : 0.6, end: 1),
          duration: NbMotion.durationOf(context, NbMotion.slow),
          curve: NbMotion.slowCurve,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: _NbRadarBlipTag(
            label: blip.label,
            distanceLabel: formattedDistance,
            diameter: diameter,
            onTap: () => widget.onBlipTap(blip.id),
          ),
        ),
      ),
    );
  }
}

/// Places a blip tag at [anchor], clamped so the tag never leaves the radar.
class _NbBlipLayoutDelegate extends SingleChildLayoutDelegate {
  const new(this.anchor);

  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = size.width - childSize.width - NbSpacing.xs;
    final maxTop = size.height - childSize.height - NbSpacing.xs;
    return Offset(
      anchor.dx.clamp(
        NbSpacing.xs,
        maxLeft < NbSpacing.xs ? NbSpacing.xs : maxLeft,
      ),
      anchor.dy.clamp(
        NbSpacing.xs,
        maxTop < NbSpacing.xs ? NbSpacing.xs : maxTop,
      ),
    );
  }

  @override
  bool shouldRelayout(_NbBlipLayoutDelegate oldDelegate) =>
      oldDelegate.anchor != anchor;
}

class _NbRadarBlipTag extends StatelessWidget {
  const new({
    required this.label,
    required this.distanceLabel,
    required this.diameter,
    required this.onTap,
  });

  final String label;
  final String distanceLabel;
  final double diameter;
  final VoidCallback onTap;

  String get _initial {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return '?';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '$label, $distanceLabel',
      child: NbPressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: NbSizes.minTapTarget,
            minHeight: NbSizes.minTapTarget,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgCanvas,
              borderRadius: NbRadius.all(NbRadius.lg),
              border: Border.all(color: c.borderDefault),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NbSpacing.sm,
                vertical: NbSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: diameter,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.bgSelected,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.borderAccent),
                      ),
                      child: Center(
                        child: MediaQuery.withNoTextScaling(
                          child: Text(
                            _initial,
                            style: t.labelCompact.copyWith(color: c.textAccent),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: NbSpacing.xs),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: NbSizes.iconBadge + NbSpacing.xl,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.labelCompact.copyWith(color: c.textAccent),
                        ),
                        Text(
                          distanceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.captionSmall.copyWith(color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
