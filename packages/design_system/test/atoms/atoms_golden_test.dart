@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void _noop() {}

void main() {
  group('atoms goldens', () {
    nbGoldenTest(
      'NbButton variants',
      fileName: 'atoms_button',
      scenarios: {
        'primary': () =>
            const NbButton(label: 'Start searching', onPressed: _noop),
        'secondary': () => const NbButton(
          label: 'Leave group',
          onPressed: _noop,
          variant: NbButtonVariant.secondary,
        ),
        'tonal': () => const NbButton(
          label: 'Ask',
          onPressed: _noop,
          variant: NbButtonVariant.tonal,
          compact: true,
          isExpanded: false,
        ),
        'text': () => const NbButton(
          label: 'Edit',
          onPressed: _noop,
          variant: NbButtonVariant.text,
          isExpanded: false,
        ),
        'destructive text': () => const NbButton(
          label: 'Stop',
          onPressed: _noop,
          variant: NbButtonVariant.text,
          isDestructive: true,
          isExpanded: false,
        ),
        'leading icon': () => const NbButton(
          label: 'Share invite',
          onPressed: _noop,
          leadingIcon: NbIcons.share2,
        ),
        'disabled': () =>
            const NbButton(label: 'Find neighbours', onPressed: null),
        'long label': () => const NbButton(
          label: 'A very long button label that must ellipsize on small phones',
          onPressed: _noop,
        ),
      },
    );

    nbGoldenTest(
      'NbButton loading',
      fileName: 'atoms_button_loading',
      hasInfiniteAnimation: true,
      scenarios: {
        'loading': () => const NbButton(
          label: 'Start searching',
          onPressed: _noop,
          isLoading: true,
        ),
      },
    );

    nbGoldenTest(
      'NbIconButton, NbIcon and NbToggle',
      fileName: 'atoms_controls',
      width: 240,
      scenarios: {
        'icon buttons': () => const Wrap(
          spacing: NbSpacing.sm,
          children: [
            NbIconButton(
              icon: NbIcons.arrowLeft,
              semanticLabel: 'Back',
              onPressed: _noop,
            ),
            NbIconButton(
              icon: NbIcons.bell,
              semanticLabel: 'Notifications',
              onPressed: _noop,
            ),
            NbIconButton(
              icon: NbIcons.bell,
              semanticLabel: 'Notifications, 1 unread',
              hasDot: true,
              onPressed: _noop,
            ),
            NbIconButton(
              icon: NbIcons.send,
              semanticLabel: 'Send',
              onPressed: null,
            ),
          ],
        ),
        'icons': () => Wrap(
          spacing: NbSpacing.sm,
          runSpacing: NbSpacing.sm,
          children: [for (final icon in NbIcons.values) NbIcon(icon)],
        ),
        'toggles': () => Row(
          children: [
            NbToggle(value: true, onChanged: (_) {}, semanticLabel: 'On'),
            const SizedBox(width: NbSpacing.lg),
            NbToggle(value: false, onChanged: (_) {}, semanticLabel: 'Off'),
            const SizedBox(width: NbSpacing.lg),
            const NbToggle(
              value: true,
              onChanged: null,
              semanticLabel: 'Disabled',
            ),
          ],
        ),
      },
    );

    nbGoldenTest(
      'NbChip',
      fileName: 'atoms_chip',
      scenarios: {
        'default and selected': () => const Row(
          children: [
            Expanded(
              child: NbChip(
                label: 'Need an item',
                isSelected: true,
                onSelected: _noop,
              ),
            ),
            SizedBox(width: NbSpacing.md),
            Expanded(
              child: NbChip(
                label: 'I’m ordering',
                isSelected: false,
                onSelected: _noop,
              ),
            ),
          ],
        ),
      },
    );

    nbGoldenTest(
      'NbInput',
      fileName: 'atoms_input',
      scenarios: {
        'hint': () => const NbInput(hint: 'Message the group…'),
        'leading icon': () =>
            const NbInput(hint: 'Search circles', leadingIcon: NbIcons.search),
        'error': () =>
            const NbInput(hint: 'Email', errorText: 'Enter a valid email'),
      },
    );

    nbGoldenTest(
      'NbAvatar, NbBadge, NbDivider, NbSkeleton',
      fileName: 'atoms_identity',
      hasInfiniteAnimation: true,
      scenarios: {
        'avatars': () => const Wrap(
          spacing: NbSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            NbAvatar(name: 'Riya', size: NbAvatarSize.sm),
            NbAvatar(
              name: 'Kunal',
              size: NbAvatarSize.md,
              shape: NbAvatarShape.rounded,
            ),
            NbAvatar(name: 'Neha'),
            NbAvatar(
              name: 'Aman',
              size: NbAvatarSize.xl,
              shape: NbAvatarShape.rounded,
              isHighlighted: false,
            ),
          ],
        ),
        'badges': () => const Wrap(
          spacing: NbSpacing.sm,
          runSpacing: NbSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            NbBadge(label: 'Host'),
            NbBadge(label: 'Paid', tone: NbBadgeTone.success),
            NbBadge(label: 'Unpaid', tone: NbBadgeTone.warning),
            NbBadge(label: '2 of 4', tone: NbBadgeTone.neutral),
            NbBadge(label: 'Blocked', tone: NbBadgeTone.danger),
            NbVerifiedBadge(semanticLabel: 'Verified'),
          ],
        ),
        'dividers': () => const Column(
          children: [
            NbDivider(),
            SizedBox(height: NbSpacing.md),
            NbDivider(isStrong: true),
          ],
        ),
        'skeletons': () => const Row(
          children: [
            NbSkeleton(height: 42, isCircle: true),
            SizedBox(width: NbSpacing.md),
            Expanded(child: NbSkeleton()),
          ],
        ),
      },
    );
  });
}
