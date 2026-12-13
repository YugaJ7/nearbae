import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/widgets/onboarding_illustrations.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Three-page onboarding flow introducing pooling, nearby neighbours, and
/// safety.
class OnboardingPage extends StatelessWidget {
  /// Creates the onboarding flow calling [onFinished] when the user skips or
  /// completes the final slide.
  const new({required this.onFinished, super.key});

  /// Called when the user skips or finishes onboarding.
  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (_) => OnboardingCubit(),
      child: _OnboardingView(onFinished: onFinished),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const new({required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _syncPage(BuildContext context, int index) {
    if (!_pageController.hasClients) return;
    if (_pageController.page?.round() == index) return;

    final duration = NbMotion.durationOf(context, NbMotion.medium);
    if (duration == Duration.zero) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(
        index,
        duration: duration,
        curve: NbMotion.mediumCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return BlocConsumer<OnboardingCubit, int>(
      listener: _syncPage,
      builder: (context, index) {
        final cubit = context.read<OnboardingCubit>();
        final isLast = cubit.isLast;

        return PopScope(
          canPop: index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && index > 0) {
              cubit.previous();
            }
          },
          child: ScreenScaffold(
            isScrollable: false,
            header: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Semantics(
                  liveRegion: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.bgSelected,
                      borderRadius: NbRadius.all(NbRadius.sm),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NbSpacing.md,
                        vertical: NbSpacing.xs,
                      ),
                      child: Text(
                        l10n.onboarding_step_counter(
                          index + 1,
                          OnboardingCubit.pageCount,
                        ),
                        style: t.labelDefault.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ),
                ),
                if (!isLast)
                  _SkipButton(
                    label: l10n.onboarding_skip,
                    onPressed: widget.onFinished,
                  ),
              ],
            ),
            body: PageView(
              controller: _pageController,
              onPageChanged: cubit.goTo,
              children: [
                NbOnboardingSlide(
                  illustration: const FeeIllustration(),
                  title: l10n.onboarding_fee_title,
                  body: l10n.onboarding_fee_body,
                  hint: l10n.onboarding_fee_hint,
                ),
                NbOnboardingSlide(
                  illustration: const NeighboursIllustration(),
                  title: l10n.onboarding_neighbours_title,
                  body: l10n.onboarding_neighbours_body,
                  hint: l10n.onboarding_neighbours_hint,
                  hintIcon: NbIcon(
                    NbIcons.mapPin,
                    size: NbSizes.iconSm,
                    color: c.textWarning,
                  ),
                ),
                NbOnboardingSlide(
                  illustration: const SafetyIllustration(),
                  title: l10n.onboarding_safely_title,
                  body: l10n.onboarding_safely_body,
                  hint: l10n.onboarding_safely_hint,
                  hintIcon: NbIcon(
                    NbIcons.shieldCheck,
                    size: NbSizes.iconSm,
                    color: c.textWarning,
                  ),
                ),
              ],
            ),
            bottomActions: NbButton(
              label: isLast
                  ? l10n.onboarding_continue_to_sign_in
                  : l10n.onboarding_next,
              onPressed: isLast ? widget.onFinished : cubit.next,
            ),
          ),
        );
      },
    );
  }
}

class _SkipButton extends StatelessWidget {
  const new({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;

    return Semantics(
      button: true,
      enabled: true,
      child: NbPressable(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: NbSizes.minTapTarget,
            minWidth: NbSizes.minTapTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NbSpacing.md,
              vertical: NbSpacing.sm,
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: t.bodyStrong.copyWith(color: c.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
