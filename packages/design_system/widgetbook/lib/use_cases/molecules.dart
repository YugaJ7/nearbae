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
  component('NbStatRow', [
    useCase(
      'Profile figures',
      (_) => const NbStatRow(
        stats: [
          NbStat(value: '₹240', label: 'Fees saved', tone: NbStatTone.savings),
          NbStat(value: '8', label: 'Orders pooled'),
          NbStat(value: '96%', label: 'Positive', tone: NbStatTone.positive),
        ],
      ),
    ),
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
  component('ConsentCheckRow', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final disabled = k.boolean(label: 'disabled');
      return ConsentCheckRow(
        value: k.boolean(label: 'checked'),
        onChanged: disabled ? null : (_) {},
        segments: const [
          NbTextSegment('I agree to '),
          NbTextSegment('Option A', onTap: noop),
          NbTextSegment(' and '),
          NbTextSegment('Option B', onTap: noop),
          NbTextSegment('.'),
        ],
      );
    }),
    useCase(
      'All states',
      (_) => Column(
        children: [
          ConsentCheckRow(
            value: false,
            onChanged: (_) {},
            segments: const [
              NbTextSegment('I agree to '),
              NbTextSegment('Option A', onTap: noop),
              NbTextSegment('.'),
            ],
          ),
          const SizedBox(height: NbSpacing.md),
          ConsentCheckRow(
            value: true,
            onChanged: (_) {},
            segments: const [
              NbTextSegment('I agree to '),
              NbTextSegment('Option A', onTap: noop),
              NbTextSegment('.'),
            ],
          ),
          const SizedBox(height: NbSpacing.md),
          const ConsentCheckRow(
            value: true,
            onChanged: null,
            segments: [
              NbTextSegment('I agree to '),
              NbTextSegment('Option A', onTap: noop),
              NbTextSegment('.'),
            ],
          ),
        ],
      ),
    ),
  ]),
  component('NbGoogleButton', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final disabled = k.boolean(label: 'disabled');
      return NbGoogleButton(
        label: k.string(label: 'label', initialValue: 'Continue with Google'),
        isLoading: k.boolean(label: 'loading'),
        onPressed: disabled ? null : noop,
      );
    }),
    useCase(
      'All states',
      (_) => const Column(
        children: [
          NbGoogleButton(label: 'Continue with Google', onPressed: noop),
          SizedBox(height: NbSpacing.md),
          NbGoogleButton(
            label: 'Continue with Google',
            onPressed: noop,
            isLoading: true,
          ),
          SizedBox(height: NbSpacing.md),
          NbGoogleButton(label: 'Continue with Google', onPressed: null),
        ],
      ),
    ),
  ]),
  component('NbPageDots', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final count = k.int.slider(label: 'count', initialValue: 3, max: 5);
      final index = k.int.slider(label: 'index', max: 4);
      return NbPageDots(
        count: count,
        index: index,
        semanticLabel: count > 0
            ? 'Page ${index.clamp(0, count - 1) + 1} of $count'
            : 'No pages',
      );
    }),
    useCase(
      'All states',
      (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NbPageDots(count: 3, index: 0, semanticLabel: 'Page 1 of 3'),
          SizedBox(height: NbSpacing.md),
          NbPageDots(count: 3, index: 1, semanticLabel: 'Page 2 of 3'),
          SizedBox(height: NbSpacing.md),
          NbPageDots(count: 3, index: 2, semanticLabel: 'Page 3 of 3'),
        ],
      ),
    ),
  ]),
  component('NbOnboardingSlide', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final showHint = k.boolean(label: 'show hint', initialValue: true);
      return NbOnboardingSlide(
        illustration: const NbLogo(semanticLabel: 'Nearbae'),
        title: k.string(label: 'title', initialValue: 'Option A'),
        body: k.string(
          label: 'body',
          initialValue: 'Supporting description for Option A.',
        ),
        hint: showHint
            ? k.string(label: 'hint', initialValue: 'Option B hint')
            : null,
      );
    }),
    useCase(
      'All states',
      (_) => const Column(
        children: [
          NbOnboardingSlide(
            illustration: NbLogo(semanticLabel: 'Nearbae'),
            title: 'Option A',
            body: 'Supporting description with a hint pill.',
            hint: 'Option B hint',
          ),
          SizedBox(height: NbSpacing.xl),
          NbOnboardingSlide(
            illustration: NbLogo(semanticLabel: 'Nearbae'),
            title: 'Option B',
            body: 'Supporting description without a hint pill.',
          ),
        ],
      ),
    ),
  ]),
  component('NbAvatarColorPicker', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final selected = k.object.dropdown<NbAvatarColor>(
        label: 'selected',
        options: NbAvatarColor.values,
        labelBuilder: (c) => c.id,
      );
      final disabled = k.boolean(label: 'disabled');
      return NbAvatarColorPicker(
        initial: k.string(label: 'initial', initialValue: 'A'),
        selected: selected,
        onSelected: disabled ? null : (_) {},
        semanticLabelFor: (c) => c.id,
      );
    }),
    useCase(
      'All states',
      (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NbAvatarColorPicker(
            initial: 'A',
            selected: NbAvatarColor.blue,
            onSelected: (_) {},
            semanticLabelFor: (c) => c.id,
          ),
          const SizedBox(height: NbSpacing.lg),
          NbAvatarColorPicker(
            initial: 'A',
            selected: NbAvatarColor.coral,
            onSelected: null,
            semanticLabelFor: (c) => c.id,
          ),
        ],
      ),
    ),
  ]),
  component('NbChoiceChipGroup', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final selected = k.object.dropdown<String>(
        label: 'selected',
        options: const ['a', 'b', 'c', 'd'],
      );
      final disabled = k.boolean(label: 'disabled');
      return NbChoiceChipGroup<String>(
        options: const [
          ('a', 'Option A'),
          ('b', 'Option B'),
          ('c', 'Option C'),
          ('d', 'Option D'),
        ],
        selected: selected,
        onSelected: disabled ? null : (_) {},
      );
    }),
    useCase(
      'All states',
      (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NbChoiceChipGroup<String>(
            options: const [
              ('a', 'Option A'),
              ('b', 'Option B'),
              ('c', 'Option C'),
              ('d', 'Option D'),
            ],
            selected: 'b',
            onSelected: (_) {},
          ),
          const SizedBox(height: NbSpacing.lg),
          const NbChoiceChipGroup<String>(
            options: [('a', 'Option A'), ('b', 'Option B')],
            selected: 'a',
            onSelected: null,
          ),
        ],
      ),
    ),
  ]),
  component('NbMapBackdrop', [
    useCase(
      'With logo overlay',
      (_) => const NbMapBackdrop(
        child: Center(child: NbLogo(semanticLabel: 'Nearbae')),
      ),
    ),
  ]),
  component('NbRadarPing', [
    useCase(
      'Around logo',
      (_) => const Center(
        child: NbRadarPing(child: NbLogo(semanticLabel: 'Nearbae')),
      ),
    ),
  ]),
  component('NbUnderlineField', [
    useCase(
      'Cart value and gap',
      (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NbUnderlineField(
            hint: 'e.g. 140',
            controller: TextEditingController(text: '140'),
            prefixText: '₹',
            aside: 'In your cart',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: NbSpacing.lg),
          NbUnderlineField(
            hint: 'e.g. 59',
            controller: TextEditingController(text: '59'),
            prefixText: '₹',
            aside: 'More to add',
            keyboardType: TextInputType.number,
            size: NbUnderlineFieldSize.medium,
          ),
        ],
      ),
    ),
  ]),
];
