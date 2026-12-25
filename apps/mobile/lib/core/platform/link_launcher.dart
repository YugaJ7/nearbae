import 'package:injectable/injectable.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';

/// Opens the app's few outside links: web pages, a support email and the
/// store listing. Every method returns `false` when nothing could open it.
abstract interface class LinkLauncher {
  /// Opens [url] in the browser (or the app that handles it).
  Future<bool> openWeb(String url);

  /// Starts an email to support with [subject].
  Future<bool> emailSupport({required String subject});

  /// Opens Nearbae's store listing.
  Future<bool> openStoreListing();
}

/// [LinkLauncher] backed by [AndroidIntentRunner].
@LazySingleton(as: LinkLauncher)
final class AndroidLinkLauncher implements LinkLauncher {
  /// Creates an [AndroidLinkLauncher].
  const new(this._runner);

  final AndroidIntentRunner _runner;

  @override
  Future<bool> openWeb(String url) => _runner.launchView(url);

  @override
  Future<bool> emailSupport({required String subject}) => _runner.launchView(
    'mailto:${AppContact.supportEmail}'
    '?subject=${Uri.encodeComponent(subject)}',
  );

  @override
  Future<bool> openStoreListing() async {
    const id = AppContact.androidAppId;
    if (await _runner.launchView('market://details?id=$id')) return true;
    return await _runner.launchView(
      'https://play.google.com/store/apps/details?id=$id',
    );
  }
}
