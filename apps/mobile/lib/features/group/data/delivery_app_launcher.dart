import 'package:injectable/injectable.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';
import 'package:nearbae/features/intent/domain/intent.dart';

/// Opens a delivery platform so the host can build the cart ("Open Blinkit").
///
/// Tries the installed app first (package names are listed under `<queries>`
/// in `AndroidManifest.xml`), then the platform's web link. It uses the intent
/// runner directly: the shared app launcher falls back to the Play Store,
/// which would hide the web link.
@lazySingleton
class DeliveryAppLauncher {
  /// Creates a [DeliveryAppLauncher].
  new(this._runner);

  final AndroidIntentRunner _runner;

  /// Android package per platform.
  static const Map<DeliveryPlatform, String> packages = {
    DeliveryPlatform.blinkit: 'com.grofers.customerapp',
    DeliveryPlatform.zepto: 'com.zeptoconsumerapp',
    DeliveryPlatform.swiggyInstamart: 'in.swiggy.android',
    DeliveryPlatform.flipkartMinutes: 'com.flipkart.android',
    DeliveryPlatform.bigbasket: 'com.bigbasket.mobileapp',
    DeliveryPlatform.amazonNow: 'in.amazon.mShop.android.shopping',
  };

  /// Web entry point per platform (fallback when the app is missing).
  static const Map<DeliveryPlatform, String> links = {
    DeliveryPlatform.blinkit: 'https://blinkit.com/',
    DeliveryPlatform.zepto: 'https://www.zeptonow.com/',
    DeliveryPlatform.swiggyInstamart: 'https://www.swiggy.com/instamart',
    DeliveryPlatform.flipkartMinutes: 'https://www.flipkart.com/',
    DeliveryPlatform.bigbasket: 'https://www.bigbasket.com/',
    DeliveryPlatform.amazonNow: 'https://www.amazon.in/',
  };

  /// Opens [platform]; `false` when neither the app nor a browser opened.
  Future<bool> open(DeliveryPlatform platform) async {
    final package = packages[platform];
    if (package != null && await _runner.launchPackage(package)) return true;
    final link = links[platform];
    if (link == null) return false;
    return await _runner.launchView(link);
  }
}
