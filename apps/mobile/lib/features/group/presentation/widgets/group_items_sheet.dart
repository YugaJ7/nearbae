import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/items/items_form.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Items and optional share override chosen in the item editor.
typedef GroupItemsSheetResult = ({List<GroupItem> items, int? shareInr});

/// Opens the item editor for [me]; resolves to `null` when dismissed.
Future<GroupItemsSheetResult?> showGroupItemsSheet(
  BuildContext context, {
  required GroupMember me,
}) => showModalBottomSheet<GroupItemsSheetResult>(
  context: context,
  isScrollControlled: true,
  builder: (sheetContext) => GroupItemsSheet(
    me: me,
    onClose: () => Navigator.of(sheetContext).pop(),
    onSaved: (result) => Navigator.of(sheetContext).pop(result),
  ),
);

/// Item editor: name, quantity (default 1) and optional price per row, plus
/// an optional share override (ADR 0034 #2–#3).
class GroupItemsSheet extends StatefulWidget {
  /// Creates a [GroupItemsSheet].
  const new({
    required this.me,
    required this.onClose,
    required this.onSaved,
    super.key,
  });

  /// The signed-in member whose items are edited.
  final GroupMember me;

  /// Dismisses without saving.
  final VoidCallback onClose;

  /// Called with valid items and the share override (or `null`).
  final ValueChanged<GroupItemsSheetResult> onSaved;

  @override
  State<GroupItemsSheet> createState() => _GroupItemsSheetState();
}

class _GroupItemsSheetState extends State<GroupItemsSheet> {
  final List<_RowControllers> _rows = [];
  late final TextEditingController _share;
  late bool _overrideShare;
  ItemsFormResult? _result;

  @override
  void initState() {
    super.initState();
    final items = widget.me.items;
    if (items.isEmpty) {
      _rows.add(_RowControllers.blank());
    } else {
      _rows.addAll(items.map(_RowControllers.fromItem));
    }
    final sum = itemsTotalInr(_drafts());
    _overrideShare = widget.me.shareInr > 0 && widget.me.shareInr != sum;
    _share = TextEditingController(
      text: _overrideShare ? '${widget.me.shareInr}' : '',
    );
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    _share.dispose();
    super.dispose();
  }

  List<ItemDraft> _drafts() => [
    for (final row in _rows)
      ItemDraft(
        name: row.name.text,
        quantity: row.quantity.text,
        amount: row.amount.text,
      ),
  ];

  void _addRow() {
    if (_rows.length >= maxGroupItems) return;
    setState(() => _rows.add(_RowControllers.blank()));
  }

  void _removeRow(int index) {
    setState(() {
      _rows.removeAt(index).dispose();
      if (_rows.isEmpty) _rows.add(_RowControllers.blank());
      _result = null;
    });
  }

  /// Drops the typed share and goes back to the sum of the item prices.
  void _useItemTotal() {
    setState(() {
      _overrideShare = false;
      _share.clear();
      _result = null;
    });
  }

  void _save() {
    final result = validateItems(
      _drafts(),
      shareOverride: _overrideShare ? _share.text : null,
    );
    if (!result.isValid) {
      setState(() => _result = result);
      return;
    }
    widget.onSaved((items: result.items, shareInr: result.shareInr));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final errors = _result?.rowErrors ?? const <int, Set<ItemFieldError>>{};
    final atLimit = _rows.length >= maxGroupItems;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SheetScaffold(
        title: l10n.group_items_title,
        closeLabel: l10n.common_cancel,
        onClose: widget.onClose,
        actions: NbButton(label: l10n.group_items_save, onPressed: _save),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < _rows.length; i++)
              _ItemRowEditor(
                key: ObjectKey(_rows[i]),
                controllers: _rows[i],
                errors: errors[i] ?? const {},
                onRemove: () => _removeRow(i),
                onChanged: () => setState(() {}),
              ),
            NbButton(
              label: atLimit ? l10n.group_items_limit : l10n.group_items_add,
              variant: NbButtonVariant.text,
              leadingIcon: NbIcons.plus,
              onPressed: atLimit ? null : _addRow,
            ),
            const SizedBox(height: NbSpacing.lg),
            Text(
              l10n.group_share_label,
              style: t.bodyStrong.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: NbSpacing.xs),
            if (_overrideShare) ...[
              NbInput(
                hint: l10n.group_share_hint,
                controller: _share,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                errorText: (_result?.shareError ?? false)
                    ? l10n.group_share_invalid
                    : null,
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NbButton(
                  label: l10n.group_items_use_total,
                  variant: NbButtonVariant.text,
                  isExpanded: false,
                  onPressed: _useItemTotal,
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.group_share_auto(itemsTotalInr(_drafts())),
                      style: t.bodyDefault.copyWith(color: c.textSecondary),
                    ),
                  ),
                  NbButton(
                    label: l10n.group_share_edit,
                    variant: NbButtonVariant.text,
                    isExpanded: false,
                    onPressed: () => setState(() => _overrideShare = true),
                  ),
                ],
              ),
              if (_result?.shareError ?? false)
                Text(
                  l10n.group_share_total_invalid,
                  style: t.captionDefault.copyWith(color: c.textDanger),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemRowEditor extends StatelessWidget {
  const new({
    required this.controllers,
    required this.errors,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final _RowControllers controllers;
  final Set<ItemFieldError> errors;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  /// Width of the quantity field (fits "99" plus padding).
  static const double _quantityWidth = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = controllers.name.text.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: NbSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NbInput(
                  hint: l10n.group_items_name_label,
                  controller: controllers.name,
                  maxLength: maxItemNameLength,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => onChanged(),
                  errorText: errors.contains(ItemFieldError.name)
                      ? l10n.group_items_name_invalid
                      : null,
                ),
              ),
              NbIconButton(
                icon: NbIcons.x,
                isOutlined: false,
                semanticLabel: l10n.group_items_remove(
                  name.isEmpty ? l10n.group_items_name_label : name,
                ),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: NbSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _quantityWidth,
                child: Semantics(
                  label: l10n.group_items_quantity_label,
                  child: NbInput(
                    hint: l10n.group_items_quantity_label,
                    controller: controllers.quantity,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    errorText: errors.contains(ItemFieldError.quantity)
                        ? l10n.group_items_quantity_invalid
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: NbSpacing.sm),
              Expanded(
                child: Semantics(
                  label: l10n.group_items_amount_label,
                  child: NbInput(
                    hint: l10n.group_items_amount_label,
                    controller: controllers.amount,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => onChanged(),
                    errorText: errors.contains(ItemFieldError.amount)
                        ? l10n.group_items_amount_invalid
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _RowControllers {
  new({required this.name, required this.quantity, required this.amount});

  factory blank() => _RowControllers(
    name: TextEditingController(),
    quantity: TextEditingController(text: '1'),
    amount: TextEditingController(),
  );

  factory fromItem(GroupItem item) {
    final draft = ItemDraft.fromItem(item);
    return _RowControllers(
      name: TextEditingController(text: draft.name),
      quantity: TextEditingController(text: draft.quantity),
      amount: TextEditingController(text: draft.amount),
    );
  }

  final TextEditingController name;
  final TextEditingController quantity;
  final TextEditingController amount;

  void dispose() {
    name.dispose();
    quantity.dispose();
    amount.dispose();
  }
}
