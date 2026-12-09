import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

/// Templates render as full pages (no extra padding).
WidgetbookUseCase _page(String name, Widget Function(BuildContext) build) =>
    WidgetbookUseCase(name: name, builder: build);

List<WidgetbookComponent> templateComponents() => [
  component('ScreenScaffold', [
    _page(
      'Header, body and actions',
      (_) => ScreenScaffold(
        header: Row(
          children: [
            const NbIconButton(
              icon: NbIcons.arrowLeft,
              semanticLabel: 'Back',
              onPressed: noop,
            ),
            const SizedBox(width: NbSpacing.lg),
            Expanded(
              child: Builder(
                builder: (context) => Text(
                  'Order group',
                  style: context.nbText.headingSection.copyWith(
                    color: context.nbColors.textPrimary,
                  ),
                ),
              ),
            ),
            const NbIconButton(
              icon: NbIcons.more,
              semanticLabel: 'More',
              onPressed: noop,
            ),
          ],
        ),
        body: const Column(
          children: [
            StatusStepper(
              labels: ['Host', 'Paid', 'Ordered', 'Received'],
              currentIndex: 1,
            ),
            SizedBox(height: NbSpacing.xl),
            MeetingPointCard(
              overline: 'Pickup point',
              place: 'Hostel C · Main gate',
            ),
          ],
        ),
        bottomActions: const NbButton(label: 'Mark received', onPressed: noop),
      ),
    ),
  ]),
  component('StateScreen', [
    for (final (name, icon, title, body, action) in const [
      (
        'Offline',
        NbIcons.wifiOff,
        'You’re offline',
        'Check your connection. We’ll retry automatically.',
        'Try again',
      ),
      (
        'Server waking',
        NbIcons.cloudOff,
        'Waking up Nearbae',
        'The server was asleep. This can take up to a minute.',
        'Retry now',
      ),
      (
        'Empty',
        NbIcons.search,
        'No order runs yet',
        'Create one and neighbours can add their items.',
        'Create an order run',
      ),
    ])
      _page(
        name,
        (_) => ScreenScaffold(
          isScrollable: false,
          body: StateScreen(
            icon: icon,
            title: title,
            body: body,
            primaryLabel: action,
            onPrimary: noop,
          ),
        ),
      ),
  ]),
  component('SheetScaffold', [
    _page(
      'Intent sheet shell',
      (_) => const SheetScaffold(
        title: 'What do you need?',
        closeLabel: 'Close',
        onClose: noop,
        actions: NbButton(label: 'Find neighbours', onPressed: noop),
        child: Wrap(
          spacing: NbSpacing.md,
          runSpacing: NbSpacing.md,
          children: [
            NbChip(label: 'Blinkit', isSelected: true, onSelected: noop),
            NbChip(label: 'Zepto', isSelected: false, onSelected: noop),
          ],
        ),
      ),
    ),
  ]),
  component('ResponsiveBody', [
    _page(
      '480 px cap on tablets',
      (context) => ColoredBox(
        color: context.nbColors.bgCanvas,
        child: ResponsiveBody(
          child: ColoredBox(
            color: context.nbColors.bgSelected,
            child: SizedBox(
              height: 120,
              child: Center(
                child: Text(
                  'Content is centred and capped at 480 px '
                  'on screens ≥ 600 px.',
                  textAlign: TextAlign.center,
                  style: context.nbText.bodyDefault.copyWith(
                    color: context.nbColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ]),
  component('NbTextScaleClamp', [
    useCase('Clamps 2.0× system scale to 1.3×', (context) {
      final systemScale = context.knobs.double.slider(
        label: 'system text scale',
        initialValue: 2,
        min: 0.5,
        max: 3,
      );
      return MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(systemScale)),
        child: NbTextScaleClamp(
          child: Text(
            'You need Cold coffee · ₹58',
            style: context.nbText.bodyDefault.copyWith(
              color: context.nbColors.textPrimary,
            ),
          ),
        ),
      );
    }),
  ]),
];
