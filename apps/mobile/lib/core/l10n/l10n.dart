import 'package:material_ui/material_ui.dart';
import 'package:nearbae/l10n/gen/app_localizations.dart';

export 'package:nearbae/l10n/gen/app_localizations.dart';

/// Convenience accessor for [AppLocalizations] on [BuildContext].
extension L10nContext on BuildContext {
  /// Returns the localized strings for the current locale.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
