import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_button.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Confirmation dialog styled strictly with design-system tokens.
///
/// Use [NbConfirmDialog.show] to present it modally and await the user's
/// choice (`true` for confirm, `false` for cancel, `null` if dismissed).
class NbConfirmDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    super.key,
    this.destructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  /// Presents an [NbConfirmDialog] modally using [showDialog].
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    bool destructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => NbConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return AlertDialog(
      backgroundColor: c.bgSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: NbRadius.all(NbRadius.lg),
        side: BorderSide(color: c.borderDefault),
      ),
      titlePadding: const EdgeInsets.fromLTRB(
        NbSpacing.xl,
        NbSpacing.xl,
        NbSpacing.xl,
        0,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        NbSpacing.xl,
        NbSpacing.md,
        NbSpacing.xl,
        NbSpacing.lg,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        NbSpacing.lg,
        0,
        NbSpacing.lg,
        NbSpacing.md,
      ),
      title: Text(
        title,
        style: t.titleLarge.copyWith(color: c.textPrimary),
      ),
      content: Text(
        message,
        style: t.bodyDefault.copyWith(color: c.textMuted),
      ),
      actions: [
        NbButton(
          label: cancelLabel,
          variant: NbButtonVariant.text,
          isExpanded: false,
          compact: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        NbButton(
          label: confirmLabel,
          variant: NbButtonVariant.text,
          isExpanded: false,
          isDestructive: destructive,
          compact: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
