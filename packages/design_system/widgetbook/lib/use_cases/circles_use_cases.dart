import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

List<WidgetbookComponent> circlesComponents() => [
  component('NbCircleTile', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final showBadge = k.boolean(label: 'show badge');
      return NbCircleTile(
        icon: NbIcons.users,
        title: k.string(label: 'title', initialValue: 'Hostel C'),
        subtitle: k.string(
          label: 'subtitle',
          initialValue: 'Delhi NCR · 24 verified members',
        ),
        badge: showBadge ? 'Member' : null,
        onTap: noop,
      );
    }),
    useCase(
      'All variants',
      (_) => Builder(
        builder: (context) => Column(
          children: [
            const NbCircleTile(
              icon: NbIcons.users,
              title: 'Hostel C',
              subtitle: 'Delhi NCR · 24 verified members',
              onTap: noop,
            ),
            const SizedBox(height: NbSpacing.md),
            NbCircleTile(
              icon: NbIcons.shieldCheck,
              iconColor: context.nbColors.textAccent,
              title: 'Women-only circle',
              subtitle: 'Visible to verified members only',
              badge: 'Member',
              onTap: noop,
            ),
          ],
        ),
      ),
    ),
  ]),
  component('NbMapCard', [
    useCase('Pin & Home', (context) {
      final height = context.knobs.double.slider(
        label: 'height',
        initialValue: NbMapCard.defaultHeight,
        min: 140,
        max: 260,
      );
      return Column(
        children: [
          NbMapCard(
            icon: NbIcons.pin,
            height: height,
            semanticLabel: 'Location preview map',
          ),
          const SizedBox(height: NbSpacing.lg),
          NbMapCard(
            icon: NbIcons.home,
            height: height,
            semanticLabel: 'Circle preview map',
          ),
        ],
      );
    }),
  ]),
  component('NbToggleCard', [
    useCase('Playground', (context) {
      final k = context.knobs;
      final disabled = k.boolean(label: 'disabled');
      final showFootnote = k.boolean(
        label: 'show footnote',
        initialValue: true,
      );
      return NbToggleCard(
        label: k.string(label: 'label', initialValue: 'Women-only search'),
        value: k.boolean(label: 'value', initialValue: true),
        onChanged: disabled ? null : (_) {},
        footnote: showFootnote
            ? 'Matching never shares your room or exact pin.'
            : null,
      );
    }),
    useCase(
      'On and Off',
      (_) => Column(
        children: [
          NbToggleCard(
            label: 'Women-only search',
            value: true,
            onChanged: (_) {},
            footnote: 'Matching never shares your room or exact pin.',
          ),
          const SizedBox(height: NbSpacing.md),
          NbToggleCard(
            label: 'Women-only search',
            value: false,
            onChanged: (_) {},
            footnote: 'Matching never shares your room or exact pin.',
          ),
        ],
      ),
    ),
  ]),
  component('NbIconBadge', [
    useCase(
      'Shield & Lock',
      (_) => const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          NbIconBadge(
            icon: NbIcons.shieldCheck,
            semanticLabel: 'Verified circle',
          ),
          SizedBox(width: NbSpacing.lg),
          NbIconBadge(icon: NbIcons.lock, semanticLabel: 'Private circle'),
        ],
      ),
    ),
  ]),
  component('NbPrivacyNote', [
    useCase(
      'Examples',
      (_) => const Column(
        children: [
          NbPrivacyNote(
            text: 'Your exact address stays private before a match.',
          ),
          SizedBox(height: NbSpacing.md),
          NbPrivacyNote(
            icon: NbIcons.shieldCheck,
            text: 'You’ll get a verified badge after joining.',
          ),
        ],
      ),
    ),
  ]),
];
