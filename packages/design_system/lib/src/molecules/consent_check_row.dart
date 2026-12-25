import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_checkbox.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// A segment of inline text inside a [ConsentCheckRow].
///
/// Segments with a non-null [onTap] render as underlined accent links with
/// their own button semantics node.
class NbTextSegment {
  const new(this.text, {this.onTap});

  /// Visible text for this segment.
  final String text;

  /// Optional tap handler; when non-null, the segment acts as a link.
  final VoidCallback? onTap;
}

/// Consent checkbox paired with rich text containing inline links.
///
/// Tapping any non-link text (or the checkbox itself) toggles [value] via
/// [onChanged]. Tapping a link segment invokes that segment's
/// [NbTextSegment.onTap] and does not toggle the checkbox.
/// `onChanged == null` disables the row.
class ConsentCheckRow extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.segments,
    super.key,
  });

  /// Current checked state.
  final bool value;

  /// Called when the user toggles the consent row; `null` disables it.
  final ValueChanged<bool>? onChanged;

  /// Ordered plain-text and link segments.
  final List<NbTextSegment> segments;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final enabled = onChanged != null;
    final plainStyle = t.bodyDefault.copyWith(color: c.textPrimary);
    final linkStyle = t.bodyStrong.copyWith(
      color: c.textAccent,
      decoration: TextDecoration.underline,
      decorationColor: c.textAccent,
    );
    final checkboxLabel = segments.map((s) => s.text).join(' ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NbCheckbox(
          value: value,
          onChanged: onChanged,
          semanticLabel: checkboxLabel,
        ),
        const SizedBox(width: NbSpacing.xs),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // The checkbox next to it already offers this to screen readers.
            excludeFromSemantics: true,
            onTap: onChanged == null ? null : () => onChanged!(!value),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: NbSpacing.md),
              child: Text.rich(
                TextSpan(
                  style: plainStyle,
                  children: [
                    for (final seg in segments)
                      if (seg.onTap case final onLinkTap?)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: Semantics(
                            container: true,
                            button: true,
                            link: true,
                            enabled: enabled,
                            label: seg.text,
                            excludeSemantics: true,
                            onTap: enabled ? onLinkTap : null,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: enabled ? onLinkTap : null,
                              child: Text(seg.text, style: linkStyle),
                            ),
                          ),
                        )
                      else
                        TextSpan(text: seg.text),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
