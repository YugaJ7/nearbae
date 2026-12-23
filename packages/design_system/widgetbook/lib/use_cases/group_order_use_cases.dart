import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

List<WidgetbookComponent> groupOrderMoleculeComponents() => [
  component('NbSystemMessage', [
    useCase(
      'All tones',
      (_) => const Column(
        children: [
          NbSystemMessage(
            icon: NbIcons.lock,
            text: 'Chat stays read-only for 48 hours.',
          ),
          NbSystemMessage(
            icon: NbIcons.check,
            text: 'Everyone has paid. Place the order in Blinkit first.',
            tone: NbSystemMessageTone.success,
          ),
          NbSystemMessage(
            icon: NbIcons.triangleAlert,
            text: 'Cold coffee is out of stock.',
            tone: NbSystemMessageTone.warning,
          ),
        ],
      ),
    ),
  ]),
  component('NbItemRow', [
    useCase(
      'Variants',
      (_) => const Column(
        children: [
          NbItemRow(name: 'Cold coffee', amount: '₹58'),
          NbItemRow(name: 'Amul Taaza 500 ml', quantity: 2, amount: '₹54'),
          NbItemRow(name: 'Cold coffee', statusBadge: 'Out of stock'),
          NbItemRow(
            name: 'Masala Maggi',
            quantity: 3,
            amount: '₹42',
            onEdit: noop,
            editSemanticLabel: 'Edit Masala Maggi',
            onRemove: noop,
            removeSemanticLabel: 'Remove Masala Maggi',
          ),
        ],
      ),
    ),
  ]),
  component('NbQuickReplies', [
    useCase(
      'Default',
      (_) => NbQuickReplies(
        replies: const ['On my way', "I'm at the gate", 'Got it, thanks'],
        onSelected: (_) {},
      ),
    ),
  ]),
  component('NbChatComposer', [
    useCase(
      'Interactive',
      (_) => NbChatComposer(
        hint: 'Message the group...',
        sendSemanticLabel: 'Send message',
        maxLength: 240,
        onSend: (_) {},
      ),
    ),
  ]),
];

List<WidgetbookComponent> groupOrderOrganismComponents() => [
  component('NbPaymentCard', [
    useCase(
      'All states',
      (_) => const Column(
        children: [
          NbPaymentCard(
            payeeLabel: 'Pay Riya M.',
            subtitle: 'UPI · Cold coffee',
            amount: '₹58',
            status: NbPaymentStatus.pending,
            statusLabel: 'Pending',
            primaryActionLabel: 'Pay with UPI',
            onPrimaryAction: noop,
            secondaryActionLabel: 'Pay in cash',
            onSecondaryAction: noop,
          ),
          SizedBox(height: NbSpacing.lg),
          NbPaymentCard(
            payeeLabel: 'Paying Riya M.',
            subtitle: 'UPI',
            amount: '₹58',
            status: NbPaymentStatus.sent,
            statusLabel: 'Sent',
            primaryActionLabel: 'I paid',
            onPrimaryAction: noop,
            secondaryActionLabel: 'Not yet',
            onSecondaryAction: noop,
          ),
          SizedBox(height: NbSpacing.lg),
          NbPaymentCard(
            payeeLabel: 'From Aman K.',
            subtitle: 'UPI · Cold coffee',
            amount: '₹58',
            status: NbPaymentStatus.confirmed,
            statusLabel: 'Confirmed',
            primaryActionLabel: 'Confirm',
            onPrimaryAction: noop,
            secondaryActionLabel: 'Not received',
            onSecondaryAction: noop,
          ),
        ],
      ),
    ),
  ]),
  component('NbOrderItemsCard', [
    useCase(
      'Grouped list',
      (_) => const NbOrderItemsCard(
        title: 'Items to add',
        groups: [
          NbOrderMemberGroup(
            memberName: 'Aman K.',
            share: '₹58',
            items: [NbOrderItem(name: 'Cold coffee', amount: '₹58')],
          ),
          NbOrderMemberGroup(
            memberName: 'Neha S.',
            share: '₹96',
            items: [
              NbOrderItem(name: 'Lays Classic', quantity: 2, amount: '₹40'),
              NbOrderItem(
                name: 'Oreo',
                amount: '₹56',
                statusBadge: 'Out of stock',
              ),
            ],
          ),
        ],
        platformActionLabel: 'Open Blinkit app',
        onOpenPlatform: noop,
      ),
    ),
  ]),
  component('NbRatingMemberRow', [
    useCase('Interactive', (context) {
      final k = context.knobs;
      final isUp = k.boolean(label: 'thumbs up', initialValue: true);
      final hasAccentAvatar = k.boolean(label: 'accent avatar');
      final c = context.nbColors;
      return NbRatingMemberRow(
        name: 'Riya M.',
        subtitle: 'Host · Blinkit',
        avatarFillColor: hasAccentAvatar ? c.bgAccent : null,
        avatarForegroundColor: hasAccentAvatar ? c.textOnInverse : null,
        thumbsUpLabel: 'Thumbs up',
        thumbsDownLabel: 'Thumbs down',
        vote: isUp ? NbRatingVote.up : NbRatingVote.down,
        onVoteChanged: (_) {},
        tagsOverline: 'What went well?',
        tags: const ['Easy handover', 'Paid on time'],
        selectedTags: const {'Easy handover'},
        onTagToggled: (_) {},
      );
    }),
  ]),
];
