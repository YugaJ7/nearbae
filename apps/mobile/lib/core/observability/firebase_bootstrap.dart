import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase on Android from the native `google-services.json` and
/// wires Crashlytics and Analytics (disabled in debug mode).
///
/// Returns `false` without throwing on non-Android platforms or if
/// initialization fails.
Future<bool> initFirebase() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return false;
  }

  try {
    await Firebase.initializeApp();
    await activateAppCheck();
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
      return true;
    };
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(!kDebugMode);
    return true;
  } on Object catch (_) {
    return false;
  }
}

/// Activates App Check: the debug provider in debug builds only (its token
/// is registered per developer device in the Firebase console, ADR 0025),
/// Play Integrity in profile and release builds.
@visibleForTesting
Future<void> activateAppCheck({FirebaseAppCheck? appCheck}) =>
    (appCheck ?? FirebaseAppCheck.instance).activate(
      providerAndroid: appCheckProviderFor(isDebug: kDebugMode),
    );

/// The Android App Check provider for a build mode.
@visibleForTesting
AndroidAppCheckProvider appCheckProviderFor({required bool isDebug}) => isDebug
    ? const AndroidDebugProvider()
    : const AndroidPlayIntegrityProvider();
