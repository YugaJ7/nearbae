/// Bundled legal documents available offline in the app.
enum LegalDocument {
  /// Terms & Conditions document.
  terms('assets/legal/terms.md'),

  /// Privacy Policy document.
  privacy('assets/legal/privacy.md');

  new(this.assetPath);

  /// Asset path in the Flutter bundle.
  final String assetPath;
}
