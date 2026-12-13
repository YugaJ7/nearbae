import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import 'helpers/nb_golden_comparator.dart';

/// CI runs `flutter test --dart-define=CI=true`.
const bool _isCi = bool.fromEnvironment('CI');

/// Goldens: CI goldens (text obscured, platform independent) are committed;
/// platform goldens are for local visual review and are git-ignored.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // CI goldens are made on one OS and checked on another: ignore
  // anti-aliasing noise, keep failing on visible changes.
  if (goldenFileComparator case final LocalFileComparator local) {
    goldenFileComparator = NbGoldenComparator(
      local.basedir.resolve('flutter_test_config.dart'),
    );
  }
  await _loadNbFonts();
  await AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      theme: NbTheme.light(),
      platformGoldensConfig: const PlatformGoldensConfig(
        // The analyzer sees the define's default (false); CI overrides it.
        // ignore: avoid_redundant_argument_values
        enabled: !_isCi,
      ),
    ),
    run: testMain,
  );
}

/// Registers the bundled design-system fonts under the `packages/...` family
/// names that [NbTypography] uses, so platform goldens show real text.
Future<void> _loadNbFonts() async {
  const families = {
    nbFontInter: [
      'Inter/Inter-Regular.ttf',
      'Inter/Inter-Medium.ttf',
      'Inter/Inter-SemiBold.ttf',
      'Inter/Inter-Bold.ttf',
      'Inter/Inter-ExtraBold.ttf',
    ],
    nbFontMono: ['IBMPlexMono/IBMPlexMono-Medium.ttf'],
  };
  for (final MapEntry(:key, :value) in families.entries) {
    final loader = FontLoader('packages/$nbPackage/$key');
    for (final file in value) {
      loader.addFont(
        rootBundle.load('packages/$nbPackage/assets/fonts/$file'),
      );
    }
    await loader.load();
  }
}
