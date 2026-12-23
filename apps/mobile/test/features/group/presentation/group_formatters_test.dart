import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/presentation/group_formatters.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';

ChatMessage _system(String? code, [Map<String, Object?> params = const {}]) =>
    ChatMessage(
      id: 'm1',
      type: ChatMessageType.system,
      body: '',
      createdAt: DateTime.utc(2026, 12, 23),
      systemCode: code,
      params: params,
    );

void main() {
  final l10n = AppLocalizationsEn();

  group('systemMessageText', () {
    test('renders every server system key (realtime-events §3.6)', () {
      final cases = <ChatMessage, String>{
        _system('group_created'): l10n.group_system_group_created,
        _system('host_changed', {'name': 'Riya'}): 'Riya is the host now',
        _system('member_joined', {'name': 'Kunal'}): 'Kunal joined',
        _system('member_left', {'name': 'Kunal'}): 'Kunal left',
        _system('meeting_point_set', {'label': 'Gate 2'}):
            'Meeting point: Gate 2',
        _system('share_changed', {'name': 'Kunal'}): l10n
            .group_system_share_changed('Kunal'),
        _system('payment_confirmed', {'name': 'Kunal'}):
            "Kunal's payment is confirmed",
        _system('item_unavailable', {'name': 'Kunal'}): l10n
            .group_system_item_unavailable('Kunal'),
        _system('order_placed', {'name': 'Riya'}): 'Riya placed the order',
        _system('refund_reminder', {'name': 'Riya'}): l10n
            .group_system_refund_reminder('Riya'),
        _system('refund_due', {'name': 'Riya'}): l10n.group_system_refund_due(
          'Riya',
        ),
        _system('refund_item_unavailable', {'name': 'Riya'}): l10n
            .group_system_refund_item_unavailable('Riya'),
      };
      for (final MapEntry(key: message, value: text) in cases.entries) {
        expect(
          systemMessageText(l10n, message),
          text,
          reason: message.systemCode,
        );
      }
    });

    test('accepts firstName as the name param', () {
      expect(
        systemMessageText(
          l10n,
          _system('member_joined', {'firstName': 'Asha'}),
        ),
        'Asha joined',
      );
    });

    test('falls back to a generic line for unknown or missing keys', () {
      expect(
        systemMessageText(l10n, _system('something_new')),
        l10n.group_system_unknown,
      );
      expect(systemMessageText(l10n, _system(null)), l10n.group_system_unknown);
    });

    test('never shows a raw non-string param', () {
      expect(
        systemMessageText(l10n, _system('meeting_point_set', {'label': 42})),
        'Meeting point: ',
      );
    });
  });
}
