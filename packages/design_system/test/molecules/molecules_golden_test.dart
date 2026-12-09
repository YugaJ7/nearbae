@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noop() {}

String _inr(int v) => '₹$v';

void main() {
  group('molecules goldens', () {
    nbGoldenTest(
      'PersonCard',
      fileName: 'molecules_person_card',
      scenarios: {
        'verified': () => const PersonCard(
          name: 'Riya M.',
          activity: 'Ordering on Blinkit',
          distance: '~28 m',
          cartGap: '₹39 to go',
          verifiedLabel: 'Verified',
          askLabel: 'Ask',
          onAsk: _noop,
        ),
        'long name, disabled ask': () => const PersonCard(
          name: 'Siddharthkrishnan Venkataraman',
          activity: 'Needs an item on Swiggy Instamart',
          distance: '~100 m',
          askLabel: 'Ask',
          onAsk: null,
        ),
      },
    );

    nbGoldenTest(
      'ChatBubble',
      fileName: 'molecules_chat_bubble',
      scenarios: {
        'incoming': () => const ChatBubble(
          kind: ChatBubbleKind.incoming,
          header: 'Riya · 9:06 PM',
          text: 'Got it, thanks. I’ll place the order now.',
        ),
        'outgoing pending': () => const ChatBubble(
          kind: ChatBubbleKind.outgoing,
          text: 'On my way to the gate.',
          delivery: ChatBubbleDelivery.pending,
          deliveryLabel: 'Sending',
        ),
        'outgoing failed': () => const ChatBubble(
          kind: ChatBubbleKind.outgoing,
          text: 'Paid ₹58 on UPI.',
          delivery: ChatBubbleDelivery.failed,
          deliveryLabel: 'Not sent',
        ),
        'system': () => const ChatBubble(
          kind: ChatBubbleKind.system,
          text: 'Aman marked the payment as sent.',
        ),
      },
    );

    nbGoldenTest(
      'Status and countdown',
      fileName: 'molecules_status',
      scenarios: {
        'stepper paid': () => const StatusStepper(
          labels: ['Host', 'Paid', 'Ordered', 'Received'],
          currentIndex: 1,
        ),
        'stepper ordered': () => const StatusStepper(
          labels: ['Host', 'Paid', 'Ordered', 'Received'],
          currentIndex: 2,
        ),
        'countdown': () => const Row(
          children: [
            CountdownRing(
              remaining: Duration(seconds: 43),
              semanticLabel: '43 seconds left',
            ),
            SizedBox(width: NbSpacing.lg),
            CountdownRing(
              remaining: Duration(seconds: 5),
              semanticLabel: '5 seconds left',
            ),
          ],
        ),
      },
    );

    nbGoldenTest(
      'Rows and cards',
      fileName: 'molecules_rows',
      scenarios: {
        'settings row': () => const SettingsRow(
          icon: NbIcons.mapPin,
          title: 'My circles',
          subtitle: 'Hostel C',
          onTap: _noop,
        ),
        'settings destructive': () => const SettingsRow(
          icon: NbIcons.trash2,
          title: 'Delete account',
          subtitle: 'Permanently remove your data',
          onTap: _noop,
          isDestructive: true,
        ),
        'detail rows': () => const Column(
          children: [
            DetailRow(label: 'Item', value: 'Cold coffee'),
            DetailRow(label: 'Your share', value: '₹58', isEmphasised: true),
          ],
        ),
        'meeting point': () => const MeetingPointCard(
          overline: 'Pickup point',
          place: 'Hostel C · Main gate',
          onTap: _noop,
        ),
        'live intent': () => const LiveIntentStrip(
          title: 'You need Cold coffee · ₹58',
          subtitle: 'Blinkit · Live for 24 more min',
          editLabel: 'Edit',
          stopLabel: 'Stop',
          onEdit: _noop,
          onStop: _noop,
        ),
      },
    );

    nbGoldenTest(
      'Feedback',
      fileName: 'molecules_feedback',
      scenarios: {
        'savings': () => const SavingsCounter(
          overline: 'Delivery fees saved',
          amount: 240,
          format: _inr,
          caption: 'Across 8 pooled orders',
        ),
        'toast': () => const NbToast(
          message: 'Request sent to Riya.',
          tone: NbToastTone.success,
          actionLabel: 'Undo',
          onAction: _noop,
        ),
        'toast error': () => const NbToast(
          message: 'Couldn’t reach Nearbae.',
          tone: NbToastTone.error,
        ),
        'empty hint': () => const EmptyHint(
          icon: NbIcons.search,
          title: 'No one nearby yet',
          body: 'We’ll let you know when a neighbour posts.',
          actionLabel: 'Widen to 100 m',
          onAction: _noop,
        ),
      },
    );
  });
}
