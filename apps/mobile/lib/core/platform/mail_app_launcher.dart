import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:flutter/foundation.dart';

/// Opens the device's default email app on its inbox.
///
/// Returns `false` when no email app can handle the request, so the caller
/// can tell the user to open their email themselves.
typedef OpenMailApp = Future<bool> Function();

/// Android `ACTION_MAIN` + `CATEGORY_APP_EMAIL`: opens the inbox, not a
/// compose screen.
Future<bool> openMailApp() async {
  if (defaultTargetPlatform != TargetPlatform.android) return false;
  const intent = AndroidIntent(
    action: 'android.intent.action.MAIN',
    category: 'android.intent.category.APP_EMAIL',
    flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
  );
  try {
    if (await intent.canResolveActivity() != true) return false;
    await intent.launch();
    return true;
  } on Object {
    return false;
  }
}
