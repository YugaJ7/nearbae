import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';

/// Avatar sizes from SPEC §9.5.
enum NbAvatarSize {
  sm(NbSizes.avatarSm),
  md(NbSizes.avatarMd),
  lg(NbSizes.avatarLg),
  xl(NbSizes.avatarXl);

  new(this.dimension);

  final double dimension;
}

/// Circle on people lists (Nearby), rounded square in groups and chats.
enum NbAvatarShape { circle, rounded }

/// Initial avatar. No photos in v1 (SPEC §3).
class NbAvatar extends StatelessWidget {
  const new({
    required this.name,
    super.key,
    this.size = NbAvatarSize.lg,
    this.shape = NbAvatarShape.circle,
    this.isHighlighted = true,
    this.fillColor,
    this.foregroundColor,
  });

  /// Display name; the first letter is shown.
  final String name;
  final NbAvatarSize size;
  final NbAvatarShape shape;

  /// `bg/selected` fill when true, `bg/canvas` when false.
  final bool isHighlighted;

  /// Optional background colour override (replaces [isHighlighted] fill).
  final Color? fillColor;

  /// Optional initial letter colour override (replaces `text/primary`).
  final Color? foregroundColor;

  String get initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final style = switch (size) {
      NbAvatarSize.sm => t.labelCompact,
      NbAvatarSize.md || NbAvatarSize.lg => t.headingSection,
      NbAvatarSize.xl => t.titleLarge,
    };
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size.dimension,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fillColor ?? (isHighlighted ? c.bgSelected : c.bgCanvas),
            shape: shape == NbAvatarShape.circle
                ? BoxShape.circle
                : BoxShape.rectangle,
            borderRadius: shape == NbAvatarShape.rounded
                ? NbRadius.all(NbRadius.control)
                : null,
            border: Border.all(color: c.borderStrong, width: 1.5),
          ),
          child: Center(
            child: MediaQuery.withNoTextScaling(
              child: Text(
                initial,
                style: style.copyWith(color: foregroundColor ?? c.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
