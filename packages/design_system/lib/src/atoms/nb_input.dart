import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_sizes.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Text input, 52 px, with an optional leading icon (SPEC §9.5).
class NbInput extends StatelessWidget {
  const new({
    required this.hint,
    super.key,
    this.controller,
    this.focusNode,
    this.leadingIcon,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.isEnabled = true,
    this.maxLength,
    this.maxLines = 1,
    this.autofillHints,
    this.inputFormatters,
  });

  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final NbIcons? leadingIcon;

  /// Shown under the field in `text/danger`; also turns the border red.
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool isEnabled;
  final int? maxLength;

  /// Grows from one line up to this many.
  final int maxLines;
  final Iterable<String>? autofillHints;

  /// Optional formatters, e.g. digits only for amounts.
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: NbRadius.all(NbRadius.sm),
      borderSide: BorderSide(color: color),
    );
    final hasError = errorText != null;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: isEnabled,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      maxLength: maxLength,
      minLines: 1,
      maxLines: maxLines,
      autofillHints: autofillHints,
      style: t.bodyDefault.copyWith(color: c.textPrimary),
      cursorColor: c.textAccent,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: c.bgSurface,
        hintText: hint,
        hintStyle: t.bodyDefault.copyWith(color: c.textMuted),
        errorText: errorText,
        errorStyle: t.captionDefault.copyWith(color: c.textDanger),
        counterText: '',
        constraints: const BoxConstraints(minHeight: NbSizes.inputHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NbSpacing.lg,
          vertical: NbSpacing.inputVertical,
        ),
        prefixIcon: switch (leadingIcon) {
          final icon? => Padding(
            padding: const EdgeInsetsDirectional.only(
              start: NbSpacing.md,
              end: NbSpacing.sm,
            ),
            child: NbIcon(icon, size: NbSizes.iconSm, color: c.iconMuted),
          ),
          null => null,
        },
        prefixIconConstraints: const BoxConstraints(),
        border: border(c.borderDefault),
        enabledBorder: border(hasError ? c.borderDanger : c.borderDefault),
        disabledBorder: border(c.borderDefault),
        focusedBorder: border(hasError ? c.borderDanger : c.borderStrong),
        errorBorder: border(c.borderDanger),
        focusedErrorBorder: border(c.borderDanger),
      ),
    );
  }
}
