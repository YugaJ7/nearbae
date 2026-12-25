import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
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
    this.isGroup = false,
    this.subtitle,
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

  /// Whether this blip represents an open group rather than a single person.
  final bool isGroup;

  /// Optional secondary line (for example, `'₹110 cart'` on a group blip).
  ///
  /// When null, [NbRadar.formatDistance] is used with [distanceM].
  final String? subtitle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NbRadarBlip &&
          other.id == id &&
          other.label == label &&
          other.distanceM == distanceM &&
          other.maxRangeM == maxRangeM &&
          other.seed == seed &&
          other.isGroup == isGroup &&
          other.subtitle == subtitle;

  @override
  int get hashCode =>
      Object.hash(id, label, distanceM, maxRangeM, seed, isGroup, subtitle);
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

  /// Default width in logical px (height scales to ~250 at 342 wide).
  static const double defaultSize = 342;

  static const double _defaultHeight = 250;
  static const double _aspectRatio = defaultSize / _defaultHeight;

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

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.size),
      child: AspectRatio(
        aspectRatio: NbRadar._aspectRatio,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: widget.semanticLabel,
          child: ClipRRect(
            borderRadius: NbRadius.all(NbRadius.xl),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: NbRadius.all(NbRadius.xl),
                border: Border.all(color: c.borderDefault),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _sweepController,
                          builder: (context, _) => CustomPaint(
                            painter: NbRadarPainter(
                              sweepProgress: _sweepController.value,
                              reduceMotion: reduceMotion,
                              baseColor: c.bgCanvas,
                              blockColor: c.bgRaised,
                              roadColor: c.bgSurface,
                              roadBorderColor: c.borderDefault,
                              ringColor: c.borderAccent,
                              sweepColor: c.bgAccent,
                            ),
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
                        horizontal: NbSpacing.xl,
                        vertical: NbSpacing.md,
                      ),
                      child: Text(
                        widget.youLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyStrong.copyWith(color: c.textOnInverse),
                      ),
                    ),
                  ),
                  for (final blip in widget.blips)
                    _buildBlip(
                      context: context,
                      blip: blip,
                      reduceMotion: reduceMotion,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBlip({
    required BuildContext context,
    required NbRadarBlip blip,
    required bool reduceMotion,
  }) {
    final maxRange = _effectiveMaxRange(blip);
    final subtitleLabel =
        blip.subtitle ?? widget.formatDistance(blip.distanceM);

    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: _NbBlipLayoutDelegate(
          distanceM: blip.distanceM,
          maxRangeM: maxRange,
          seed: blip.seed,
        ),
        child: TweenAnimationBuilder<double>(
          key: ValueKey<String>(blip.id),
          tween: Tween<double>(begin: reduceMotion ? 1 : 0.6, end: 1),
          duration: NbMotion.durationOf(context, NbMotion.slow),
          curve: NbMotion.slowCurve,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: _NbRadarBlipTag(
            label: blip.label,
            distanceLabel: subtitleLabel,
            isGroup: blip.isGroup,
            onTap: () => widget.onBlipTap(blip.id),
          ),
        ),
      ),
    );
  }
}

/// Places a blip tag using polar coordinates, clamped inside the radar.
class _NbBlipLayoutDelegate extends SingleChildLayoutDelegate {
  const new({
    required this.distanceM,
    required this.maxRangeM,
    required this.seed,
  });

  final int distanceM;
  final int maxRangeM;
  final int seed;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final offset = nbRadarBlipOffset(
      distanceM: distanceM,
      maxRangeM: maxRangeM,
      seed: seed,
      radarSize: size.width,
    );
    final anchor = Offset(
      size.width / 2 + offset.dx - childSize.width / 2,
      size.height / 2 + offset.dy - childSize.height / 2,
    );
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
      oldDelegate.distanceM != distanceM ||
      oldDelegate.maxRangeM != maxRangeM ||
      oldDelegate.seed != seed;
}

class _NbRadarBlipTag extends StatelessWidget {
  const new({
    required this.label,
    required this.distanceLabel,
    required this.onTap,
    this.isGroup = false,
  });

  final String label;
  final String distanceLabel;
  final bool isGroup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '$label, $distanceLabel',
      onTap: onTap,
      child: NbPressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: NbSizes.minTapTarget,
            minHeight: NbSizes.minTapTarget,
            maxWidth: NbSizes.mapCardCompactHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSurface,
              borderRadius: NbRadius.all(NbRadius.lg),
              border: Border.all(
                color: isGroup ? c.borderStrong : c.borderDefault,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NbSpacing.md,
                vertical: NbSpacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isGroup) ...[
                        NbIcon(
                          NbIcons.users,
                          size: NbSizes.iconSm,
                          color: c.textAccent,
                        ),
                        const SizedBox(width: NbSpacing.xs),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: t.bodyStrong.copyWith(color: c.textAccent),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    distanceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: t.captionSmall.copyWith(color: c.textMuted),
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
