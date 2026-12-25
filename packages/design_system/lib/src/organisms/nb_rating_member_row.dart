import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_avatar.dart';
import 'package:nearbae_design_system/src/atoms/nb_chip.dart';
import 'package:nearbae_design_system/src/atoms/nb_pressable.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_motion.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Vote direction in [NbRatingMemberRow].
enum NbRatingVote { up, down }

/// Member rating row: avatar + name + thumbs up/down toggle + tag chips
/// (shown when thumbs up is selected).
class NbRatingMemberRow extends StatelessWidget {
  const new({
    required this.name,
    required this.thumbsUpLabel,
    required this.thumbsDownLabel,
    required this.vote,
    required this.onVoteChanged,
    super.key,
    this.subtitle,
    this.avatarFillColor,
    this.avatarForegroundColor,
    this.tagsOverline,
    this.tags = const [],
    this.selectedTags = const {},
    this.onTagToggled,
  });

  final String name;
  final String? subtitle;

  /// Avatar fill (the member's chosen avatar colour); theme default if null.
  final Color? avatarFillColor;

  /// Avatar initial colour paired with [avatarFillColor].
  final Color? avatarForegroundColor;

  final String thumbsUpLabel;
  final String thumbsDownLabel;
  final NbRatingVote? vote;

  /// `null` disables the thumbs toggle.
  final ValueChanged<NbRatingVote>? onVoteChanged;

  /// Optional overline above the tag chips, e.g. `"What went well?"`.
  final String? tagsOverline;
  final List<String> tags;
  final Set<String> selectedTags;
  final ValueChanged<String>? onTagToggled;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final sub = subtitle;
    final onVote = onVoteChanged;
    final onTag = onTagToggled;
    final showTags = vote == NbRatingVote.up && tags.isNotEmpty;
    final overline = tagsOverline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            NbAvatar(
              name: name,
              shape: NbAvatarShape.rounded,
              fillColor: avatarFillColor,
              foregroundColor: avatarForegroundColor,
            ),
            const SizedBox(width: NbSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: t.bodyStrong.copyWith(color: c.textPrimary),
                  ),
                  if (sub != null) ...[
                    const SizedBox(height: NbSpacing.xxs),
                    Text(
                      sub,
                      style: t.captionDefault.copyWith(color: c.textMuted),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: NbSpacing.md),
        Row(
          children: [
            Expanded(
              child: _VoteButton(
                label: thumbsUpLabel,
                isSelected: vote == NbRatingVote.up,
                onTap: onVote == null ? null : () => onVote(NbRatingVote.up),
              ),
            ),
            const SizedBox(width: NbSpacing.sm),
            Expanded(
              child: _VoteButton(
                label: thumbsDownLabel,
                isSelected: vote == NbRatingVote.down,
                onTap: onVote == null ? null : () => onVote(NbRatingVote.down),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: NbMotion.durationOf(context, NbMotion.medium),
          curve: NbMotion.mediumCurve,
          alignment: Alignment.topLeft,
          child: showTags
              ? Padding(
                  padding: const EdgeInsets.only(top: NbSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (overline != null) ...[
                        Text(
                          overline.toUpperCase(),
                          style: t.monoOverline.copyWith(color: c.textMuted),
                        ),
                        const SizedBox(height: NbSpacing.sm),
                      ],
                      Wrap(
                        spacing: NbSpacing.sm,
                        runSpacing: NbSpacing.sm,
                        children: [
                          for (final tag in tags)
                            NbChip(
                              label: tag,
                              isSelected: selectedTags.contains(tag),
                              onSelected: onTag == null
                                  ? null
                                  : () => onTag(tag),
                            ),
                        ],
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _VoteButton extends StatelessWidget {
  const new({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: NbPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: NbMotion.durationOf(context, NbMotion.fast),
          curve: NbMotion.fastCurve,
          constraints: const BoxConstraints(
            minHeight: NbSizes.minTapTarget,
            minWidth: NbSizes.minTapTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: NbSpacing.md,
            vertical: NbSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? c.bgSelected : c.bgSurface,
            borderRadius: NbRadius.all(NbRadius.sm),
            border: Border.all(
              color: isSelected ? c.borderStrong : c.borderDefault,
            ),
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.bodyStrong.copyWith(color: c.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
