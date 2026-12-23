import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';
import 'package:nearbae/features/group/data/delivery_app_launcher.dart';
import 'package:nearbae/features/intent/domain/intent.dart';

class _MockRunner extends Mock implements AndroidIntentRunner;

void main() {
  late _MockRunner runner;
  late DeliveryAppLauncher launcher;

  setUp(() {
    runner = _MockRunner();
    launcher = DeliveryAppLauncher(runner);
  });

  test('every platform has a package and a web link', () {
    for (final platform in DeliveryPlatform.values) {
      expect(DeliveryAppLauncher.packages[platform], isNotNull);
      expect(DeliveryAppLauncher.links[platform], startsWith('https://'));
    }
  });

  test('opens the installed app first', () async {
    when(() => runner.launchPackage('com.grofers.customerapp'))
        .thenAnswer((_) async => true);

    expect(await launcher.open(DeliveryPlatform.blinkit), isTrue);
    verifyNever(() => runner.launchView(any()));
  });

  test('falls back to the web link, never the Play Store', () async {
    when(() => runner.launchPackage(any())).thenAnswer((_) async => false);
    when(() => runner.launchView('https://www.zeptonow.com/'))
        .thenAnswer((_) async => true);

    expect(await launcher.open(DeliveryPlatform.zepto), isTrue);
    verifyNever(() => runner.launchView(any(that: startsWith('market://'))));
  });

  test('reports failure when neither the app nor the browser opens', () async {
    when(() => runner.launchPackage(any())).thenAnswer((_) async => false);
    when(() => runner.launchView(any())).thenAnswer((_) async => false);

    expect(await launcher.open(DeliveryPlatform.zepto), isFalse);
  });
}
