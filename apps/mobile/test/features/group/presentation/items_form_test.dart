import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/items/items_form.dart';

void main() {
  group('validateItems', () {
    test('parses names, quantities and optional prices', () {
      final result = validateItems(const [
        ItemDraft(name: '  Cold coffee ', amount: '58'),
        ItemDraft(name: 'Chips', quantity: '3'),
      ]);
      expect(result.isValid, isTrue);
      expect(result.items, const [
        GroupItem(name: 'Cold coffee', quantity: 1, amountInr: 58),
        GroupItem(name: 'Chips', quantity: 3),
      ]);
      expect(result.shareInr, isNull);
    });

    test('ignores untouched blank rows', () {
      final result = validateItems(const [
        ItemDraft(name: 'Milk'),
        ItemDraft(),
        ItemDraft(quantity: ''),
      ]);
      expect(result.isValid, isTrue);
      expect(result.items, hasLength(1));
    });

    test('flags bad name, quantity and amount per row', () {
      final longName = 'x' * (maxItemNameLength + 1);
      final result = validateItems([
        ItemDraft(name: longName),
        const ItemDraft(name: 'Bread', quantity: '0'),
        const ItemDraft(name: 'Eggs', quantity: '100'),
        const ItemDraft(name: 'Juice', amount: '20001'),
        const ItemDraft(amount: '10'),
        const ItemDraft(name: 'Tea', quantity: 'two'),
      ]);
      expect(result.isValid, isFalse);
      expect(result.rowErrors, {
        0: {ItemFieldError.name},
        1: {ItemFieldError.quantity},
        2: {ItemFieldError.quantity},
        3: {ItemFieldError.amount},
        4: {ItemFieldError.name},
        5: {ItemFieldError.quantity},
      });
    });

    test('share override must be 1–20000', () {
      const rows = [ItemDraft(name: 'Milk', amount: '30')];
      expect(validateItems(rows, shareOverride: '45').shareInr, 45);
      for (final bad in ['0', '', '20001', 'abc']) {
        final result = validateItems(rows, shareOverride: bad);
        expect(result.shareError, isTrue, reason: bad);
        expect(result.isValid, isFalse, reason: bad);
        expect(result.shareInr, isNull, reason: bad);
      }
    });
  });

  test('prices adding up to more than ₹20,000 need a share override', () {
    const rows = [
      ItemDraft(name: 'Phone', amount: '15000'),
      ItemDraft(name: 'Watch', amount: '6000'),
    ];
    expect(validateItems(rows).isValid, isFalse);
    expect(validateItems(rows).shareError, isTrue);
    expect(validateItems(rows, shareOverride: '20000').isValid, isTrue);
  });

  test('itemsTotalInr sums valid prices only', () {
    expect(
      itemsTotalInr(const [
        ItemDraft(name: 'A', amount: '58'),
        ItemDraft(name: 'B', amount: '12'),
        ItemDraft(name: 'C', amount: 'x'),
        ItemDraft(name: 'D', amount: '99999'),
        ItemDraft(name: 'E'),
      ]),
      70,
    );
  });

  test('ItemDraft.fromItem round-trips a saved item', () {
    final draft = ItemDraft.fromItem(
      const GroupItem(name: 'Milk', quantity: 2, amountInr: 60),
    );
    expect(draft.name, 'Milk');
    expect(draft.quantity, '2');
    expect(draft.amount, '60');
    expect(
      ItemDraft.fromItem(const GroupItem(name: 'Milk', quantity: 1)).amount,
      '',
    );
  });

  test('isValidMeetingPointLabel trims and bounds the label', () {
    expect(isValidMeetingPointLabel('  Main gate  '), isTrue);
    expect(isValidMeetingPointLabel('   '), isFalse);
    expect(
      isValidMeetingPointLabel('x' * (maxMeetingPointLabelLength + 1)),
      isFalse,
    );
  });
}
