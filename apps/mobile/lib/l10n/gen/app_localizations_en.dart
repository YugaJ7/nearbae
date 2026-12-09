// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_title => 'Nearbae';

  @override
  String get app_connecting_banner => 'Connecting to Nearbae…';

  @override
  String get home_placeholder_title => 'Nearbae is getting ready';

  @override
  String get home_placeholder_body =>
      'Pool quick-commerce orders with neighbours in your hostel, PG or flat.';

  @override
  String get home_placeholder_theme_label => 'Theme';

  @override
  String get settings_theme_system => 'System';

  @override
  String get settings_theme_light => 'Light';

  @override
  String get settings_theme_dark => 'Dark';
}
