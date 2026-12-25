import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

List<WidgetbookComponent> atomComponents() => [
  component('NbButton', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final variant = k.object.dropdown<NbButtonVariant>(
        label: 'variant',
        options: NbButtonVariant.values,
        labelBuilder: (v) => v.name,
      );
      return NbButton(
        label: k.string(label: 'label', initialValue: 'Start searching'),
        variant: variant,
        isLoading: k.boolean(label: 'loading'),
        isDestructive: k.boolean(label: 'destructive'),
        isExpanded: k.boolean(label: 'full width', initialValue: true),
        onPressed: k.boolean(label: 'disabled') ? null : noop,
      );
    }),
    useCase(
      'All variants',
      (_) => const Column(
        children: [
          NbButton(label: 'Start searching', onPressed: noop),
          SizedBox(height: NbSpacing.md),
          NbButton(
            label: 'Leave group',
            onPressed: noop,
            variant: NbButtonVariant.secondary,
          ),
          SizedBox(height: NbSpacing.md),
          NbButton(
            label: 'Ask',
            onPressed: noop,
            variant: NbButtonVariant.tonal,
            compact: true,
            isExpanded: false,
          ),
          SizedBox(height: NbSpacing.md),
          NbButton(
            label: 'Edit',
            onPressed: noop,
            variant: NbButtonVariant.text,
          ),
          SizedBox(height: NbSpacing.md),
          NbButton(
            label: 'Share invite',
            onPressed: noop,
            leadingIcon: NbIcons.share2,
          ),
          SizedBox(height: NbSpacing.md),
          NbButton(label: 'Loading', onPressed: noop, isLoading: true),
          SizedBox(height: NbSpacing.md),
          NbButton(label: 'Disabled', onPressed: null),
        ],
      ),
    ),
  ]),
  component('NbIconButton', [
    useCase(
      'Default and disabled',
      (_) => const Wrap(
        spacing: NbSpacing.sm,
        children: [
          NbIconButton(
            icon: NbIcons.arrowLeft,
            semanticLabel: 'Back',
            onPressed: noop,
          ),
          NbIconButton(
            icon: NbIcons.bell,
            semanticLabel: 'Notifications',
            onPressed: noop,
          ),
          NbIconButton(
            icon: NbIcons.bell,
            semanticLabel: 'Notifications, 1 unread',
            hasDot: true,
            onPressed: noop,
          ),
          NbIconButton(
            icon: NbIcons.send,
            semanticLabel: 'Send',
            onPressed: null,
          ),
        ],
      ),
    ),
  ]),
  component('NbChip', [useCase('Selectable', (_) => const _ChipDemo())]),
  component('NbToggle', [useCase('Interactive', (_) => const _ToggleDemo())]),
  component('NbCheckbox', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final disabled = k.boolean(label: 'disabled');
      return NbCheckbox(
        value: k.boolean(label: 'checked', initialValue: true),
        onChanged: disabled ? null : (_) {},
        semanticLabel: k.string(label: 'label', initialValue: 'Option A'),
      );
    }),
    useCase(
      'All states',
      (_) => Row(
        children: [
          NbCheckbox(
            value: false,
            onChanged: (_) {},
            semanticLabel: 'Option A',
          ),
          const SizedBox(width: NbSpacing.lg),
          NbCheckbox(value: true, onChanged: (_) {}, semanticLabel: 'Option B'),
          const SizedBox(width: NbSpacing.lg),
          const NbCheckbox(
            value: true,
            onChanged: null,
            semanticLabel: 'Disabled',
          ),
        ],
      ),
    ),
  ]),
  component('NbInput', [
    useCase(
      'States',
      (context) => Column(
        children: [
          const NbInput(hint: 'Message the group…'),
          const SizedBox(height: NbSpacing.md),
          const NbInput(hint: 'Search circles', leadingIcon: NbIcons.search),
          const SizedBox(height: NbSpacing.md),
          NbInput(
            hint: 'Email',
            errorText: context.knobs.boolean(label: 'error', initialValue: true)
                ? 'Enter a valid email'
                : null,
          ),
        ],
      ),
    ),
  ]),
  component('NbAvatar', [
    useCase(
      'Sizes and shapes',
      (_) => Wrap(
        spacing: NbSpacing.md,
        runSpacing: NbSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final shape in NbAvatarShape.values)
            for (final size in NbAvatarSize.values)
              NbAvatar(name: 'Riya', size: size, shape: shape),
          const NbAvatar(name: 'Aman', isHighlighted: false),
        ],
      ),
    ),
  ]),
  component('NbBadge', [
    useCase(
      'Tones',
      (_) => Wrap(
        spacing: NbSpacing.sm,
        runSpacing: NbSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final tone in NbBadgeTone.values)
            NbBadge(label: tone.name, tone: tone),
          const NbBadge(label: 'Host'),
          const NbBadge(label: 'Paid', tone: NbBadgeTone.success),
          const NbBadge(label: 'Unpaid', tone: NbBadgeTone.warning),
          const NbVerifiedBadge(semanticLabel: 'Verified'),
        ],
      ),
    ),
  ]),
  component('NbIcon', [
    useCase(
      'Icon set',
      (context) => Wrap(
        spacing: NbSpacing.lg,
        runSpacing: NbSpacing.lg,
        children: [
          for (final icon in NbIcons.values)
            SizedBox(
              width: 88,
              child: Column(
                children: [
                  NbIcon(icon),
                  const SizedBox(height: NbSpacing.xs),
                  Text(
                    icon.name,
                    style: context.nbText.captionSmall.copyWith(
                      color: context.nbColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  ]),
  component('NbDivider', [
    useCase(
      'Default and strong',
      (_) => const Column(
        children: [
          NbDivider(),
          SizedBox(height: NbSpacing.lg),
          NbDivider(isStrong: true),
        ],
      ),
    ),
  ]),
  component('NbSkeleton', [
    useCase(
      'List row',
      (_) => const Row(
        children: [
          NbSkeleton(height: NbSizes.avatarLg, isCircle: true),
          SizedBox(width: NbSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NbSkeleton(width: 160),
                SizedBox(height: NbSpacing.sm),
                NbSkeleton(width: 220, height: 12),
              ],
            ),
          ),
        ],
      ),
    ),
  ]),
  component('NbLogo', [
    useCase(
      'Variants',
      (context) => Wrap(
        spacing: NbSpacing.lg,
        runSpacing: NbSpacing.lg,
        children: [
          const NbLogo(semanticLabel: 'Nearbae'),
          const NbLogo(semanticLabel: 'Nearbae', variant: NbLogoVariant.black),
          ColoredBox(
            color: context.nbColors.brandBlue,
            child: const Padding(
              padding: EdgeInsets.all(NbSpacing.sm),
              child: NbLogo(
                semanticLabel: 'Nearbae',
                variant: NbLogoVariant.white,
              ),
            ),
          ),
        ],
      ),
    ),
  ]),
  component('NbCountUp', [
    useCase(
      'Count to a new figure',
      (context) => NbCountUp(
        amount: context.knobs.int.slider(
          label: 'amount',
          initialValue: 240,
          max: 1000,
        ),
        builder: (context, value) => Text(
          '₹$value',
          style: context.nbText.displayScreen.copyWith(
            color: context.nbColors.textPrimary,
          ),
        ),
      ),
    ),
  ]),
  component('NbEntrance', [
    useCase('List', (context) {
      final replay = context.knobs.int.slider(label: 'replay', max: 10);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < 6; i++)
            NbEntrance(
              key: ValueKey((replay, i)),
              id: '$replay-$i',
              index: i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: NbSpacing.sm),
                child: _Box('Item ${i + 1}'),
              ),
            ),
        ],
      );
    }),
  ]),
  component('NbFadeThrough', [
    useCase('Switch', (context) {
      final page = context.knobs.int.slider(label: 'page', max: 2);
      return NbFadeThrough(trigger: page, child: _Box('Page ${page + 1}'));
    }),
  ]),
  component('NbPressable', [
    useCase(
      'Press scale',
      (context) => NbPressable(
        onTap: noop,
        child: Container(
          padding: const EdgeInsets.all(NbSpacing.lg),
          decoration: BoxDecoration(
            color: context.nbColors.bgSurface,
            borderRadius: NbRadius.all(NbRadius.md),
            border: Border.all(color: context.nbColors.borderDefault),
          ),
          child: Text(
            'Tap and hold to see press scale',
            style: context.nbText.bodyDefault.copyWith(
              color: context.nbColors.textPrimary,
            ),
          ),
        ),
      ),
    ),
  ]),
];

class _ChipDemo extends StatefulWidget {
  const new();

  @override
  State<_ChipDemo> createState() => _ChipDemoState();
}

class _ChipDemoState extends State<_ChipDemo> {
  static const _options = ['Blinkit', 'Zepto', 'Instamart', 'Other'];
  String _selected = _options.first;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: NbSpacing.md,
      runSpacing: NbSpacing.md,
      children: [
        for (final option in _options)
          NbChip(
            label: option,
            isSelected: option == _selected,
            onSelected: () => setState(() => _selected = option),
          ),
      ],
    );
  }
}

class _ToggleDemo extends StatefulWidget {
  const new();

  @override
  State<_ToggleDemo> createState() => _ToggleDemoState();
}

class _ToggleDemoState extends State<_ToggleDemo> {
  bool _value = true;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        NbToggle(
          value: _value,
          onChanged: (v) => setState(() => _value = v),
          semanticLabel: 'Hostel C only',
        ),
        const SizedBox(width: NbSpacing.lg),
        const NbToggle(
          value: false,
          onChanged: null,
          semanticLabel: 'Disabled',
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(NbSpacing.lg),
    decoration: BoxDecoration(
      color: context.nbColors.bgSurface,
      borderRadius: NbRadius.all(NbRadius.md),
      border: Border.all(color: context.nbColors.borderDefault),
    ),
    child: Text(label),
  );
}
