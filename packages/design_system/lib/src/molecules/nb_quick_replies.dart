import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_chip.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Horizontal scrollable row of quick-reply chips (e.g. "On my way").
class NbQuickReplies extends StatelessWidget {
  const new({required this.replies, required this.onSelected, super.key});

  final List<String> replies;

  /// `null` disables all chips.
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    final onTap = onSelected;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < replies.length; i++) ...[
              if (i > 0) const SizedBox(width: NbSpacing.sm),
              NbChip(
                label: replies[i],
                isSelected: false,
                onSelected: onTap == null ? null : () => onTap(replies[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
