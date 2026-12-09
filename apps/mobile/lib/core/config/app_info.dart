/// Facts about the installed build, read once at startup.
class AppInfo {
  const new({required this.version});

  /// Semantic version from pubspec (`1.2.3`), sent as `X-App-Version`.
  final String version;
}
