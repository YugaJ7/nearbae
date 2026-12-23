import 'package:nearbae/features/group/domain/group.dart';

/// Most items one member may list (ADR 0034 #2, `SetItemsRequest.maxItems`).
const int maxGroupItems = 50;

/// Longest item name, in characters (`GroupItem.name.maxLength`).
const int maxItemNameLength = 60;

/// Largest item quantity (`GroupItem.quantity.maximum`).
const int maxItemQuantity = 99;

/// Largest rupee amount for an item line or a share (`Inr` schema).
const int maxGroupInr = 20000;

/// Longest meeting point label (`MeetingPointRequest.label.maxLength`).
const int maxMeetingPointLabelLength = 60;

/// Longest meeting point note (`MeetingPointRequest.note.maxLength`).
const int maxMeetingPointNoteLength = 120;

/// Field-level validation error in the item editor.
enum ItemFieldError { name, quantity, amount }

/// One editable item row as typed by the user (raw text fields).
final class ItemDraft {
  /// Creates an [ItemDraft].
  const new({this.name = '', this.quantity = '1', this.amount = ''});

  /// Builds a draft row from a saved [GroupItem].
  factory fromItem(GroupItem item) => ItemDraft(
    name: item.name,
    quantity: '${item.quantity}',
    amount: item.amountInr == null ? '' : '${item.amountInr}',
  );

  /// Raw item name.
  final String name;

  /// Raw quantity text (defaults to `1`).
  final String quantity;

  /// Raw optional line total in rupees (empty = no price).
  final String amount;
}

/// Result of validating the whole item editor.
final class ItemsFormResult {
  /// Creates an [ItemsFormResult].
  const new({
    required this.items,
    required this.rowErrors,
    required this.shareError,
    required this.shareInr,
  });

  /// Parsed items (only meaningful when [isValid]).
  final List<GroupItem> items;

  /// Errors per row index; rows without errors are absent.
  final Map<int, Set<ItemFieldError>> rowErrors;

  /// Whether the share is invalid: a bad override, or item prices that add up
  /// to more than [maxGroupInr].
  final bool shareError;

  /// Share override to send, or `null` to let the server sum item prices.
  final int? shareInr;

  /// Whether every row and the share override are valid.
  bool get isValid => rowErrors.isEmpty && !shareError;
}

/// Sum of the parsed item prices (rows without a valid price count as 0).
int itemsTotalInr(List<ItemDraft> rows) {
  var total = 0;
  for (final row in rows) {
    final amount = _parseInt(row.amount);
    if (amount != null && amount >= 0 && amount <= maxGroupInr) total += amount;
  }
  return total;
}

/// Validates [rows] and the optional [shareOverride] text.
///
/// Rows whose name is blank and whose other fields are untouched are
/// ignored, so an empty trailing row never blocks saving. [shareOverride]
/// `null` means "use the sum of item prices"; otherwise it must be a whole
/// number from 1 to [maxGroupInr].
ItemsFormResult validateItems(List<ItemDraft> rows, {String? shareOverride}) {
  final items = <GroupItem>[];
  final errors = <int, Set<ItemFieldError>>{};
  for (var index = 0; index < rows.length; index++) {
    final row = rows[index];
    final name = row.name.trim();
    if (_isBlankRow(row)) continue;
    final rowErrors = <ItemFieldError>{};
    if (name.isEmpty || name.length > maxItemNameLength) {
      rowErrors.add(ItemFieldError.name);
    }
    final quantity = _parseInt(row.quantity);
    if (quantity == null || quantity < 1 || quantity > maxItemQuantity) {
      rowErrors.add(ItemFieldError.quantity);
    }
    final amountText = row.amount.trim();
    final amount = amountText.isEmpty ? null : _parseInt(amountText);
    if (amountText.isNotEmpty &&
        (amount == null || amount < 0 || amount > maxGroupInr)) {
      rowErrors.add(ItemFieldError.amount);
    }
    if (rowErrors.isNotEmpty) {
      errors[index] = rowErrors;
      continue;
    }
    items.add(GroupItem(name: name, quantity: quantity!, amountInr: amount));
  }

  int? share;
  var shareError =
      shareOverride == null &&
      items.fold(0, (sum, item) => sum + (item.amountInr ?? 0)) > maxGroupInr;
  if (shareOverride != null) {
    share = _parseInt(shareOverride);
    if (share == null || share < 1 || share > maxGroupInr) {
      shareError = true;
      share = null;
    }
  }

  return ItemsFormResult(
    items: List<GroupItem>.unmodifiable(items),
    rowErrors: Map<int, Set<ItemFieldError>>.unmodifiable(errors),
    shareError: shareError,
    shareInr: share,
  );
}

/// Whether a meeting point [label] is valid (1–60 characters after trim).
bool isValidMeetingPointLabel(String label) {
  final trimmed = label.trim();
  return trimmed.isNotEmpty && trimmed.length <= maxMeetingPointLabelLength;
}

bool _isBlankRow(ItemDraft row) =>
    row.name.trim().isEmpty &&
    row.amount.trim().isEmpty &&
    (row.quantity.trim().isEmpty || row.quantity.trim() == '1');

int? _parseInt(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  return int.tryParse(trimmed);
}
