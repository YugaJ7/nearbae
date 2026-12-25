import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';

class _MockRunner extends Mock implements AndroidIntentRunner;

void main() {
  late _MockRunner runner;
  late AndroidLinkLauncher launcher;

  setUp(() {
    runner = _MockRunner();
    launcher = AndroidLinkLauncher(runner);
    when(() => runner.launchView(any())).thenAnswer((_) async => true);
  });

  test('email carries the encoded subject', () async {
    expect(await launcher.emailSupport(subject: 'Nearbae help'), isTrue);
    verify(
      () => runner.launchView(
        'mailto:nearbae.help@gmail.com?subject=Nearbae%20help',
      ),
    ).called(1);
  });

  test('the store listing falls back to the browser', () async {
    when(() => runner.launchView(any(that: startsWith('market:'))))
        .thenAnswer((_) async => false);
    expect(await launcher.openStoreListing(), isTrue);
    verifyInOrder([
      () => runner.launchView('market://details?id=com.nearbae.app'),
      () => runner.launchView(
        'https://play.google.com/store/apps/details?id=com.nearbae.app',
      ),
    ]);
  });
}
