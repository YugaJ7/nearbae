import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:widgetbook/widgetbook.dart';

/// A use case whose content sits on the canvas with screen padding.
WidgetbookUseCase useCase(String name, Widget Function(BuildContext) build) =>
    WidgetbookUseCase(
      name: name,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.all(NbSpacing.xl),
        child: ResponsiveBody(
          hasHorizontalPadding: false,
          child: Builder(builder: build),
        ),
      ),
    );

/// A component with its use cases.
WidgetbookComponent component(String name, List<WidgetbookUseCase> cases) =>
    WidgetbookComponent(name: name, useCases: cases);

/// Labelled sample, used on token pages.
class Labelled extends StatelessWidget {
  const new({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: NbSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.nbText.monoOverline.copyWith(
              color: context.nbColors.textMuted,
            ),
          ),
          const SizedBox(height: NbSpacing.xs),
          child,
        ],
      ),
    );
  }
}

void noop() {}
