import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Turns `true` once the server says this build is too old
/// (`426 UPDATE_REQUIRED`). The router then shows only the update screen.
///
/// It never turns back: the same process keeps running the same old build.
@lazySingleton
class UpdateRequiredNotifier extends ValueNotifier<bool> {
  /// Creates an [UpdateRequiredNotifier].
  new() : super(false);

  /// Records that the server refused this version.
  void markRequired() => value = true;
}
