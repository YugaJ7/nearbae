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
    required this.onModeChanged,
    required this.onPlatformChanged,
    required this.onItemNameChanged,
    required this.onAmountChanged,
    required this.onCartValueChanged,
    required this.onThresholdChanged,
    required this.onDeliveryFeeChanged,
    required this.onLandmarkChanged,
    required this.onRadiusChanged,
    required this.onMoveLocationChanged,
    super.key,
  });

  final IntentSheetState state;
  final bool isBusy;
  final ValueChanged<IntentMode> onModeChanged;
  final ValueChanged<DeliveryPlatform> onPlatformChanged;
  final ValueChanged<String> onItemNameChanged;
  final ValueChanged<int?> onAmountChanged;
  final ValueChanged<int?> onCartValueChanged;
  final ValueChanged<int?> onThresholdChanged;
  final ValueChanged<int?> onDeliveryFeeChanged;
  final ValueChanged<String> onLandmarkChanged;
  final ValueChanged<RadiusM> onRadiusChanged;
  final ValueChanged<bool> onMoveLocationChanged;

  @override
  State<IntentSheetForm> createState() => _IntentSheetFormState();
}

class _IntentSheetFormState extends State<IntentSheetForm> {
  late final TextEditingController _itemController;
  late final TextEditingController _amountController;
  late final TextEditingController _cartValueController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _deliveryFeeController;
  late final TextEditingController _landmarkController;

  @override
  void initState() {
    super.initState();
    final s = widget.state;
    _itemController = TextEditingController(text: s.itemName);
    _amountController = TextEditingController(
      text: s.amountInr?.toString() ?? '',
    );
    _cartValueController = TextEditingController(
      text: s.cartValueInr?.toString() ?? '',
    );
    _thresholdController = TextEditingController(
      text: s.freeDeliveryThresholdInr?.toString() ?? '',
    );
    _deliveryFeeController = TextEditingController(
      text: s.deliveryFeeInr?.toString() ?? '',
    );
    _landmarkController = TextEditingController(text: s.landmark);
  }

  @override
  void didUpdateWidget(IntentSheetForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncController(_itemController, widget.state.itemName);
    _syncIntController(_amountController, widget.state.amountInr);
    _syncIntController(_cartValueController, widget.state.cartValueInr);
    _syncIntController(
      _thresholdController,
      widget.state.freeDeliveryThresholdInr,
    );
    _syncIntController(_deliveryFeeController, widget.state.deliveryFeeInr);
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
    _itemController.dispose();
    _amountController.dispose();
    _cartValueController.dispose();
    _thresholdController.dispose();
    _deliveryFeeController.dispose();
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
        _SectionLabel(l10n.intent_sheet_mode_label),
        const SizedBox(height: NbSpacing.sm),
        NbChoiceChipGroup<IntentMode>(
          options: [
            (IntentMode.needItem, l10n.intent_sheet_mode_need_item),
            (IntentMode.ordering, l10n.intent_sheet_mode_ordering),
          ],
          selected: state.mode,
          onSelected: widget.isBusy ? null : widget.onModeChanged,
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
        _SectionLabel(l10n.intent_sheet_item_label),
        const SizedBox(height: NbSpacing.sm),
        NbInput(
          hint: l10n.intent_sheet_item_hint,
          controller: _itemController,
          isEnabled: !widget.isBusy,
          maxLength: IntentSheetCubit.maxItemNameLength,
          textInputAction: TextInputAction.next,
          errorText: invalid?.itemNameInvalid == true
              ? l10n.intent_sheet_item_error
              : null,
          onChanged: widget.onItemNameChanged,
        ),
        const SizedBox(height: NbSpacing.lg),
        _SectionLabel(l10n.intent_sheet_amount_label),
        const SizedBox(height: NbSpacing.sm),
        NbInput(
          hint: l10n.intent_sheet_amount_hint,
          controller: _amountController,
          isEnabled: !widget.isBusy,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          errorText: invalid?.amountInvalid == true
              ? l10n.intent_sheet_amount_error
              : null,
          onChanged: (v) => widget.onAmountChanged(_parseOptionalInt(v)),
        ),
        if (state.mode == IntentMode.ordering) ...[
          const SizedBox(height: NbSpacing.lg),
          _SectionLabel(l10n.intent_sheet_cart_value_label),
          const SizedBox(height: NbSpacing.sm),
          NbInput(
            hint: l10n.intent_sheet_cart_value_hint,
            controller: _cartValueController,
            isEnabled: !widget.isBusy,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            errorText: invalid?.cartValueInvalid == true
                ? l10n.intent_sheet_cart_value_error
                : null,
            onChanged: (v) => widget.onCartValueChanged(_parseOptionalInt(v)),
          ),
          const SizedBox(height: NbSpacing.lg),
          _SectionLabel(l10n.intent_sheet_threshold_label),
          const SizedBox(height: NbSpacing.sm),
          NbInput(
            hint: l10n.intent_sheet_threshold_hint,
            controller: _thresholdController,
            isEnabled: !widget.isBusy,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            errorText: invalid?.thresholdInvalid == true
                ? l10n.intent_sheet_cart_value_error
                : null,
            onChanged: (v) => widget.onThresholdChanged(_parseOptionalInt(v)),
          ),
          const SizedBox(height: NbSpacing.lg),
          _SectionLabel(l10n.intent_sheet_delivery_fee_label),
          const SizedBox(height: NbSpacing.sm),
          NbInput(
            hint: l10n.intent_sheet_delivery_fee_hint,
            controller: _deliveryFeeController,
            isEnabled: !widget.isBusy,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            errorText: invalid?.deliveryFeeInvalid == true
                ? l10n.intent_sheet_cart_value_error
                : null,
            onChanged: (v) => widget.onDeliveryFeeChanged(_parseOptionalInt(v)),
          ),
        ],
        const SizedBox(height: NbSpacing.lg),
        _SectionLabel(l10n.intent_sheet_landmark_label),
        const SizedBox(height: NbSpacing.sm),
        NbInput(
          hint: l10n.intent_sheet_landmark_hint,
          controller: _landmarkController,
          isEnabled: !widget.isBusy,
          leadingIcon: NbIcons.mapPin,
          textInputAction: TextInputAction.done,
          onChanged: widget.onLandmarkChanged,
        ),
        const SizedBox(height: NbSpacing.lg),
        _SectionLabel(l10n.intent_sheet_radius_label),
        const SizedBox(height: NbSpacing.sm),
        NbChoiceChipGroup<RadiusM>(
          options: [
            for (final r in RadiusM.values) (r, formatRangeStep(l10n, r)),
          ],
          selected: state.radiusM,
          onSelected: widget.isBusy ? null : widget.onRadiusChanged,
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
      style: t.captionSmall.copyWith(color: c.textMuted),
    );
  }
}
