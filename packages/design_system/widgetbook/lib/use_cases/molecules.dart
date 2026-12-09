import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

String _inr(int v) => '₹$v';

List<WidgetbookComponent> moleculeComponents() => [
  component('PersonCard', [
    useCase(
      'Nearby list',
      (context) => Column(
        children: [
          PersonCard(
            name: context.knobs.string(label: 'name', initialValue: 'Riya M.'),
            activity: 'Ordering on Blinkit',
            distance: '~28 m',
            cartGap: '₹39 to go',
            verifiedLabel: 'Verified',
            askLabel: 'Ask',
            onAsk: noop,
          ),
          const NbDivider(),
          const PersonCard(
            name: 'Kunal S.',
            activity: 'Ordering on Zepto',
            distance: '~42 m',
            cartGap: '₹52 to go',
            verifiedLabel: 'Verified',
            askLabel: 'Ask',
            onAsk: null,
          ),
        ],
      ),
    ),
  ]),
  component('ChatBubble', [
    useCase(
      'Conversation',
      (_) => const Column(
        children: [
          ChatBubble(
            kind: ChatBubbleKind.incoming,
            header: 'Riya · 9:06 PM',
            text: 'Got it, thanks. I’ll place the order now.',
          ),
          SizedBox(height: NbSpacing.sm),
          ChatBubble(
            kind: ChatBubbleKind.outgoing,
            text: 'On my way to the gate.',
            delivery: ChatBubbleDelivery.pending,
            deliveryLabel: 'Sending',
          ),
          SizedBox(height: NbSpacing.sm),
          ChatBubble(
            kind: ChatBubbleKind.outgoing,
            text: 'Paid ₹58 on UPI.',
            delivery: ChatBubbleDelivery.failed,
            deliveryLabel: 'Not sent',
          ),
          ChatBubble(
            kind: ChatBubbleKind.system,
            text: 'Aman marked the payment as sent.',
          ),
        ],
      ),
    ),
  ]),
  component('NbToast', [
    useCase(
      'Tones',
      (_) => const Column(
        children: [
          NbToast(message: 'Saved.'),
          SizedBox(height: NbSpacing.md),
          NbToast(
            message: 'Request sent to Riya.',
            tone: NbToastTone.success,
            actionLabel: 'Undo',
            onAction: noop,
          ),
          SizedBox(height: NbSpacing.md),
          NbToast(message: 'Couldn’t reach Nearbae.', tone: NbToastTone.error),
        ],
      ),
    ),
  ]),
  component('StatusStepper', [
    useCase(
      'Order progress',
      (context) => StatusStepper(
        labels: const ['Host', 'Paid', 'Ordered', 'Received'],
        currentIndex: context.knobs.int.slider(
          label: 'current step',
          initialValue: 1,
          max: 3,
        ),
      ),
    ),
  ]),
  component('CountdownRing', [
    useCase('Request window', (context) {
      final seconds = context.knobs.int.slider(
        label: 'seconds left',
        initialValue: 43,
        max: 60,
      );
      return CountdownRing(
        remaining: Duration(seconds: seconds),
        semanticLabel: '$seconds seconds left',
      );
    }),
  ]),
  component('SettingsRow', [
    useCase(
      'Profile list',
      (_) => Column(
        children: [
          const SettingsRow(
            icon: NbIcons.mapPin,
            title: 'My circles',
            subtitle: 'Hostel C',
            onTap: noop,
          ),
          SettingsRow(
            icon: NbIcons.bell,
            title: 'Nearby orders',
            subtitle: 'When someone posts near you',
            trailing: NbToggle(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Nearby orders',
            ),
          ),
          const SettingsRow(
            icon: NbIcons.trash2,
            title: 'Delete account',
            subtitle: 'Permanently remove your data',
            onTap: noop,
            isDestructive: true,
          ),
        ],
      ),
    ),
  ]),
  component('DetailRow', [
    useCase(
      'Order details',
      (_) => const Column(
        children: [
          DetailRow(label: 'Item', value: 'Cold coffee'),
          DetailRow(label: 'Platform', value: 'Blinkit'),
          DetailRow(label: 'Your share', value: '₹58', isEmphasised: true),
        ],
      ),
    ),
  ]),
  component('MeetingPointCard', [
    useCase(
      'Pickup point',
      (_) => const MeetingPointCard(
        overline: 'Pickup point',
        place: 'Hostel C · Main gate',
        onTap: noop,
      ),
    ),
  ]),
  component('LiveIntentStrip', [
    useCase(
      'Live intent',
      (_) => const LiveIntentStrip(
        title: 'You need Cold coffee · ₹58',
        subtitle: 'Blinkit · Live for 24 more min',
        editLabel: 'Edit',
        stopLabel: 'Stop',
        onEdit: noop,
        onStop: noop,
      ),
    ),
  ]),
  component('SavingsCounter', [
    useCase(
      'Home hero',
      (context) => SavingsCounter(
        overline: 'Delivery fees saved',
        amount: context.knobs.int.slider(
          label: 'amount',
          initialValue: 240,
          max: 5000,
        ),
        format: _inr,
        caption: 'Across 8 pooled orders',
      ),
    ),
  ]),
  component('EmptyHint', [
    useCase(
      'Nobody nearby',
      (_) => const EmptyHint(
        icon: NbIcons.search,
        title: 'No one nearby yet',
        body: 'We’ll let you know when a neighbour posts.',
        actionLabel: 'Widen to 100 m',
        onAction: noop,
      ),
    ),
  ]),
];
