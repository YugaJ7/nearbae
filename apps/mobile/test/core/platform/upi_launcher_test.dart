import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';

class _FakeIntentRunner implements AndroidIntentRunner {
  final List<String> viewCalls = [];
  final List<String> packageCalls = [];
  bool Function(String uri)? onLaunchView;
  bool Function(String pkg)? onLaunchPackage;

  @override
  Future<bool> launchView(String dataUri) async {
    viewCalls.add(dataUri);
    return onLaunchView?.call(dataUri) ?? false;
  }

  @override
  Future<bool> launchPackage(String packageName) async {
    packageCalls.add(packageName);
    return onLaunchPackage?.call(packageName) ?? false;
  }
}

void main() {
  group('AndroidUpiLauncher', () {
    late _FakeIntentRunner runner;
    late AndroidUpiLauncher launcher;

    setUp(() {
      runner = _FakeIntentRunner();
      launcher = AndroidUpiLauncher(runner);
    });

    test(
      'builds exact upi://pay URI with URL-encoded pa and pn (spaces and &)',
      () {
        final uri = AndroidUpiLauncher.buildUri(
          upiId: 'neha@okaxis',
          name: 'Riya & Co',
          amountInr: 150,
          note: 'Nearbae order',
        );
        expect(
          uri,
          'upi://pay?pa=neha%40okaxis&pn=Riya%20%26%20Co&am=150&cu=INR&tn=Nearbae%20order',
        );
      },
    );

    test('returns launched when intent runner succeeds', () async {
      runner.onLaunchView = (_) => true;

      final result = await launcher.launch(
        upiId: 'host@upi',
        name: 'Host Name',
        amountInr: 99,
        note: 'Nearbae order',
      );

      expect(result, UpiLaunchResult.launched);
      expect(runner.viewCalls, [
        'upi://pay?pa=host%40upi&pn=Host%20Name&am=99&cu=INR&tn=Nearbae%20order',
      ]);
    });

    test('returns noApp when no UPI app can resolve the intent', () async {
      runner.onLaunchView = (_) => false;

      final result = await launcher.launch(
        upiId: 'host@upi',
        name: 'Host Name',
        amountInr: 99,
        note: 'Nearbae order',
      );

      expect(result, UpiLaunchResult.noApp);
    });
  });

  group('AndroidPlatformAppLauncher', () {
    late _FakeIntentRunner runner;
    late AndroidPlatformAppLauncher launcher;

    setUp(() {
      runner = _FakeIntentRunner();
      launcher = AndroidPlatformAppLauncher(runner);
    });

    test('launches package directly when installed', () async {
      runner.onLaunchPackage = (_) => true;

      final opened = await launcher.open('com.grofers.customerapp');

      expect(opened, isTrue);
      expect(runner.packageCalls, ['com.grofers.customerapp']);
      expect(runner.viewCalls, isEmpty);
    });

    test('falls back to market://details?id= when app not installed', () async {
      runner
        ..onLaunchPackage = ((_) => false)
        ..onLaunchView = ((uri) => uri.startsWith('market://'));

      final opened = await launcher.open('com.grofers.customerapp');

      expect(opened, isTrue);
      expect(runner.packageCalls, ['com.grofers.customerapp']);
      expect(runner.viewCalls, ['market://details?id=com.grofers.customerapp']);
    });

    test('falls back to https Play Store URL when market:// fails', () async {
      runner
        ..onLaunchPackage = ((_) => false)
        ..onLaunchView = ((uri) => uri.startsWith('https://'));

      final opened = await launcher.open('com.grofers.customerapp');

      expect(opened, isTrue);
      expect(runner.viewCalls, [
        'market://details?id=com.grofers.customerapp',
        'https://play.google.com/store/apps/details?id=com.grofers.customerapp',
      ]);
    });

    test(
      'returns false when all launch attempts fail or package is empty',
      () async {
        expect(await launcher.open(''), isFalse);
        expect(runner.packageCalls, isEmpty);

        runner
          ..onLaunchPackage = ((_) => false)
          ..onLaunchView = ((_) => false);
        expect(await launcher.open('com.grofers.customerapp'), isFalse);
      },
    );
  });
}
