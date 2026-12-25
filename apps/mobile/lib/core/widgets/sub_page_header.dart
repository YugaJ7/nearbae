import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Back button and title of a screen opened from Profile, with a divider.
class SubPageHeader extends StatelessWidget {
  /// Creates a [SubPageHeader]. Back pops, or goes to [fallbackRoute] when
  /// the screen was opened directly.
  const new({
    required this.title,
    required this.fallbackRoute,
    this.isEnabled = true,
    super.key,
  });

  /// Title next to the back button.
  final String title;

  /// Where Back leads without a page to pop.
  final String fallbackRoute;

  /// Whether Back can be used.
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            NbIconButton(
              icon: NbIcons.arrowLeft,
              semanticLabel: context.l10n.common_back,
              onPressed: isEnabled
                  ? () => popOrGo(context, fallbackRoute)
                  : null,
            ),
            const SizedBox(width: NbSpacing.md),
            Expanded(
              child: Text(
                title,
                style: context.nbText.headingList.copyWith(
                  color: context.nbColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: NbSpacing.md),
        const NbDivider(),
      ],
    );
  }
}

/// Pops the current screen, or goes to [route] when nothing is below it.
void popOrGo(BuildContext context, String route) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(route);
  }
}

/// Large heading with an optional line below, at the top of a sub-page.
class SubPageIntro extends StatelessWidget {
  /// Creates a [SubPageIntro].
  const new({required this.title, this.body, super.key});

  /// Heading of the page.
  final String title;

  /// Text below the heading.
  final String? body;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: t.displayScreen.copyWith(color: c.textPrimary),
          ),
        ),
        if (body case final body?) ...[
          const SizedBox(height: NbSpacing.xs),
          Text(body, style: t.bodyDefault.copyWith(color: c.textMuted)),
        ],
      ],
    );
  }
}
