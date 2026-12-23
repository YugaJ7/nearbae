import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Visual size for [NbUnderlineField] text, prefix, and hint.
enum NbUnderlineFieldSize {
  /// Large amount/title style (`t.titleLarge`).
  large,

  /// Medium amount style (`t.headingList`).
  medium,
}

/// Borderless large-type text field with an optional right-aligned muted aside
/// and a hairline divider below (SPEC §9.5 / Post intent sheet).
class NbUnderlineField extends StatelessWidget {
  /// Creates an [NbUnderlineField].
  const new({
    required this.hint,
    super.key,
    this.controller,
    this.focusNode,
    this.prefixText,
    this.aside,
    this.errorText,
    this.semanticsLabel,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.isEnabled = true,
    this.maxLength,
    this.autofillHints,
    this.size = NbUnderlineFieldSize.large,
  });

  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Optional prefix rendered in the same large style (e.g. `₹`).
  final String? prefixText;

  /// Optional right-aligned muted note (e.g. `1 item`, `Estimated amount`).
  final String? aside;

  /// Shown below the hairline divider in `text/danger`.
  final String? errorText;

  /// Accessible label announced for the field.
  final String? semanticsLabel;

  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool isEnabled;
  final int? maxLength;
  final Iterable<String>? autofillHints;

  /// Visual size of the input text, prefix, and hint.
  final NbUnderlineFieldSize size;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final hasError = errorText != null;
    final baseStyle = switch (size) {
      NbUnderlineFieldSize.large => t.titleLarge,
      NbUnderlineFieldSize.medium => t.headingList,
    };
    final valueStyle = baseStyle.copyWith(color: c.textPrimary);

    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: isEnabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      maxLength: maxLength,
      autofillHints: autofillHints,
      style: valueStyle,
      cursorColor: c.textAccent,
      decoration: InputDecoration(
        isDense: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: NbSpacing.xs),
        counterText: '',
        hintText: hint,
        hintStyle: baseStyle.copyWith(color: c.textMuted),
      ),
    );

    final prefix = prefixText;
    final asideText = aside;
    final semanticLabel = semanticsLabel;

    final inputRow = Row(
      children: [
        if (prefix != null && prefix.isNotEmpty)
          Text(prefix, style: valueStyle),
        Expanded(
          child: semanticLabel == null
              ? field
              : Semantics(label: semanticLabel, child: field),
        ),
        if (asideText != null) ...[
          const SizedBox(width: NbSpacing.md),
          Text(
            asideText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.bodyDefault.copyWith(color: c.textMuted),
          ),
        ],
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NbSizes.minTapTarget),
          child: inputRow,
        ),
        const SizedBox(height: NbSpacing.xs),
        Container(
          height: 1,
          color: hasError ? c.borderDanger : c.borderDefault,
        ),
        if (errorText case final error?) ...[
          const SizedBox(height: NbSpacing.xs),
          Text(error, style: t.captionDefault.copyWith(color: c.textDanger)),
        ],
      ],
    );
  }
}
