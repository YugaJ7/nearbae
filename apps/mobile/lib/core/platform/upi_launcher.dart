import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Result of attempting to launch a UPI payment app.
enum UpiLaunchResult {
  /// A UPI app handled the `upi://pay` intent.
  launched,

  /// No UPI app was available (or platform is not Android).
  noApp,
}

/// Abstracts Android intent resolution and launch for unit testing.
abstract interface class AndroidIntentRunner {
  /// Resolves and launches an `ACTION_VIEW` intent for [dataUri].
  Future<bool> launchView(String dataUri);

  /// Resolves and launches the main launcher activity for [packageName].
  Future<bool> launchPackage(String packageName);
}

/// Production [AndroidIntentRunner] backed by `android_intent_plus`.
@LazySingleton(as: AndroidIntentRunner)
final class AndroidIntentPlusRunner implements AndroidIntentRunner {
  /// Creates an [AndroidIntentPlusRunner].
  const new();

  @override
  Future<bool> launchView(String dataUri) {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return Future<bool>.syncValue(false);
    }
    final intent = AndroidIntent(
      action: 'android.intent.action.VIEW',
      data: dataUri,
      flags: const <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
    );
    return _tryLaunch(intent);
  }

  @override
  Future<bool> launchPackage(String packageName) {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return Future<bool>.syncValue(false);
    }
    final intent = AndroidIntent(
      action: 'android.intent.action.MAIN',
      category: 'android.intent.category.LAUNCHER',
      package: packageName,
      flags: const <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
    );
    return _tryLaunch(intent);
  }

  Future<bool> _tryLaunch(AndroidIntent intent) async {
    try {
      if (await intent.canResolveActivity() != true) return false;
      await intent.launch();
      return true;
    } on Object {
      return false;
    }
  }
}

/// Launches a UPI payment intent for a host's UPI ID and share amount.
abstract interface class UpiLauncher {
  /// Launches a UPI app for [upiId], payee [name], and [amountInr].
  Future<UpiLaunchResult> launch({
    required String upiId,
    required String name,
    required int amountInr,
    required String note,
  });
}

/// [UpiLauncher] backed by [AndroidIntentRunner].
@LazySingleton(as: UpiLauncher)
final class AndroidUpiLauncher implements UpiLauncher {
  /// Creates an [AndroidUpiLauncher].
  const new(this._runner);

  final AndroidIntentRunner _runner;

  /// Builds the exact `upi://pay?...` URI for [upiId], [name], and [amountInr].
  static String buildUri({
    required String upiId,
    required String name,
    required int amountInr,
    required String note,
  }) {
    final encodedPa = Uri.encodeComponent(upiId);
    final encodedPn = Uri.encodeComponent(name);
    final encodedTn = Uri.encodeComponent(note);
    return 'upi://pay?pa=$encodedPa&pn=$encodedPn&am=$amountInr&cu=INR&tn=$encodedTn';
  }

  @override
  Future<UpiLaunchResult> launch({
    required String upiId,
    required String name,
    required int amountInr,
    required String note,
  }) async {
    final uri = buildUri(
      upiId: upiId,
      name: name,
      amountInr: amountInr,
      note: note,
    );
    final ok = await _runner.launchView(uri);
    return ok ? UpiLaunchResult.launched : UpiLaunchResult.noApp;
  }
}

/// Launches a third-party delivery platform app with Play Store fallback.
abstract interface class PlatformAppLauncher {
  /// Opens [androidPackage], falling back to `market://details?id=` and then
  /// `https://play.google.com/store/apps/details?id=`.
  Future<bool> open(String androidPackage);
}

/// [PlatformAppLauncher] backed by [AndroidIntentRunner].
@LazySingleton(as: PlatformAppLauncher)
final class AndroidPlatformAppLauncher implements PlatformAppLauncher {
  /// Creates an [AndroidPlatformAppLauncher].
  const new(this._runner);

  final AndroidIntentRunner _runner;

  @override
  Future<bool> open(String androidPackage) async {
    if (androidPackage.isEmpty) return false;
    if (await _runner.launchPackage(androidPackage)) return true;

    final encodedId = Uri.encodeComponent(androidPackage);
    if (await _runner.launchView('market://details?id=$encodedId')) {
      return true;
    }
    return await _runner.launchView(
      'https://play.google.com/store/apps/details?id=$encodedId',
    );
  }
}
