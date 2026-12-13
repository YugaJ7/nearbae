import 'package:app_links/app_links.dart';
import 'package:injectable/injectable.dart';

/// Deep-link SDK singleton, resolved lazily so tests can inject a fake.
@module
abstract class LinksModule {
  @lazySingleton
  AppLinks get appLinks => AppLinks();
}
