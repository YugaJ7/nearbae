import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nearbae/core/network/auth_interceptor.dart';

/// [RequestCredentials] backed by Firebase Auth and App Check.
///
/// The SDKs cache tokens and refresh them before expiry, so calling them per
/// request is cheap.
class FirebaseRequestCredentials implements RequestCredentials {
  new({FirebaseAuth? auth, FirebaseAppCheck? appCheck})
    : _auth = auth ?? FirebaseAuth.instance,
      _appCheck = appCheck ?? FirebaseAppCheck.instance;

  final FirebaseAuth _auth;
  final FirebaseAppCheck _appCheck;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async =>
      await _auth.currentUser?.getIdToken(forceRefresh);

  @override
  Future<String?> appCheckToken() => _appCheck.getToken();
}
