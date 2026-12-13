import 'package:nearbae/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nearbae/features/onboarding/presentation/pages/splash_page.dart';

import '../helpers/golden_app.dart';

void _noop() {}

void main() {
  mobileScreenGoldenTest(
    'SplashPage',
    fileName: 'splash_page',
    hasInfiniteAnimation: true,
    scenarios: {
      'default': () => const SplashPage(
        onGetStarted: _noop,
      ),
    },
  );

  mobileScreenGoldenTest(
    'OnboardingPage',
    fileName: 'onboarding_page',
    scenarios: {
      'default': () => const OnboardingPage(
        onFinished: _noop,
      ),
    },
  );
}
