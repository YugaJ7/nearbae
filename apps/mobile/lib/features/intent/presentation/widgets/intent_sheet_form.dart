import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Form body for creating or editing a live intent inside the intent sheet.
class IntentSheetForm extends StatefulWidget {
  /// Creates an [IntentSheetForm].
  const new({
    required this.state,
    required this.isBusy,
    required this.onPlatformChanged,
    required this.onCartValueChanged,
    required this.onGapChanged,
    required this.onLandmarkChanged,
    required this.onMoveLocationChanged,
    super.key,
  });

  final IntentSheetState state;
  final bool isBusy;
  final ValueChanged<DeliveryPlatform> onPlatformChanged;
  final ValueChanged<int?> onCartValueChanged;
  final ValueChanged<int?> onGapChanged;
  final ValueChanged<String> onLandmarkChanged;
  final ValueChanged<bool> onMoveLocationChanged;

  @override
  State<IntentSheetForm> createState() => _IntentSheetFormState();
}

class _IntentSheetFormState extends State<IntentSheetForm> {
  late final TextEditingController _cartValueController;
  late final TextEditingController _gapController;
  late final TextEditingController _landmarkController;

  @override
  void initState() {
    super.initState();
    final s = widget.state;
    _cartValueController = TextEditingController(
      text: s.cartValueInr?.toString() ?? '',
    );
    _gapController = TextEditingController(
      text: s.freeDeliveryGapInr?.toString() ?? '',
    );
    _landmarkController = TextEditingController(text: s.landmark);
  }

  @override
  void didUpdateWidget(IntentSheetForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIntController(_cartValueController, widget.state.cartValueInr);
    _syncIntController(_gapController, widget.state.freeDeliveryGapInr);
    _syncController(_landmarkController, widget.state.landmark);
  }

  void _syncController(TextEditingController controller, String value) {
    if (controller.text == value) return;
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _syncIntController(TextEditingController controller, int? value) {
    final parsed = _parseOptionalInt(controller.text);
    if (parsed == value) return;
    final text = value?.toString() ?? '';
    _syncController(controller, text);
  }

  static int? _parseOptionalInt(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }

  @override
  void dispose() {
    _cartValueController.dispose();
    _gapController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;
    final state = widget.state;
    final invalid = switch (state.status) {
      final IntentSheetInvalid value => value,
      _ => null,
    };

    final platformEntries = <(DeliveryPlatform, String)>[
      for (final p in DeliveryPlatform.values) (p, formatPlatformName(l10n, p)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            NbIcon(NbIcons.clock, size: NbSizes.iconSm, color: c.iconMuted),
            const SizedBox(width: NbSpacing.xs),
            Expanded(
              child: Text(
                l10n.intent_sheet_ttl_note,
                style: t.captionDefault.copyWith(color: c.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: NbSpacing.lg),
        _SectionLabel(l10n.intent_sheet_platform_label),
        const SizedBox(height: NbSpacing.sm),
        NbPlatformChipGroup(
          platforms: [for (final entry in platformEntries) entry.$2],
          selected: formatPlatformName(l10n, state.platform),
          onSelected: (label) {
            if (widget.isBusy) return;
            for (final (platform, platformLabel) in platformEntries) {
              if (platformLabel == label) {
                widget.onPlatformChanged(platform);
                return;
              }
            }
          },
        ),
        const SizedBox(height: NbSpacing.lg),
        _SectionLabel(l10n.intent_sheet_cart_label),
        const SizedBox(height: NbSpacing.sm),
        NbUnderlineField(
          hint: l10n.intent_sheet_cart_hint,
          controller: _cartValueController,
          isEnabled: !widget.isBusy,
          prefixText: '₹',
          aside: l10n.intent_sheet_cart_aside,
          semanticsLabel: l10n.intent_sheet_cart_label,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          errorText: invalid?.cartValueInvalid == true
              ? l10n.intent_sheet_cart_error
              : null,
          onChanged: (v) => widget.onCartValueChanged(_parseOptionalInt(v)),
        ),
        const SizedBox(height: NbSpacing.lg),
        _SectionLabel(l10n.intent_sheet_gap_label),
        const SizedBox(height: NbSpacing.sm),
        NbUnderlineField(
          hint: l10n.intent_sheet_gap_hint,
          controller: _gapController,
          isEnabled: !widget.isBusy,
          prefixText: '₹',
          aside: l10n.intent_sheet_gap_aside,
          semanticsLabel: l10n.intent_sheet_gap_label,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          size: NbUnderlineFieldSize.medium,
          errorText: invalid?.freeDeliveryGapInvalid == true
              ? l10n.intent_sheet_gap_error
              : null,
          onChanged: (v) => widget.onGapChanged(_parseOptionalInt(v)),
        ),
        const SizedBox(height: NbSpacing.lg),
        _SectionLabel(l10n.intent_sheet_landmark_label),
        const SizedBox(height: NbSpacing.sm),
        NbInput(
          hint: l10n.intent_sheet_landmark_hint,
          controller: _landmarkController,
          isEnabled: !widget.isBusy,
          leadingIcon: NbIcons.mapPin,
          maxLength: IntentSheetCubit.maxLandmarkLength,
          textInputAction: TextInputAction.done,
          onChanged: widget.onLandmarkChanged,
        ),
        if (state.isEditing) ...[
          const SizedBox(height: NbSpacing.lg),
          NbToggleCard(
            label: l10n.intent_sheet_move_location_label,
            footnote: l10n.intent_sheet_move_location_subtitle,
            footnoteIcon: NbIcons.locateFixed,
            value: state.moveLocation,
            onChanged: widget.isBusy ? null : widget.onMoveLocationChanged,
          ),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    return Text(
      text.toUpperCase(),
      style: t.monoOverline.copyWith(color: c.textMuted),
    );
  }
}
